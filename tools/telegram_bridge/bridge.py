#!/usr/bin/env python3
"""Ponte Telegram <-> Claude Code (solo libreria standard).

- Ubbidisce a un solo utente Telegram (allowed_user_id): gli altri sono ignorati.
- Il token del bot sta nel Portachiavi di macOS, mai su file.
- Ogni messaggio va a `claude -p` con gli strumenti di config.json (di partenza: sola lettura).
- La conversazione continua tra un messaggio e l'altro (--resume); /new la azzera.
"""
import glob
import json
import os
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
import uuid

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
CONFIG = json.load(open(os.path.join(HERE, "config.json")))
ALLOWED = int(CONFIG["allowed_user_id"])
TOOLS = CONFIG.get("allowed_tools", "Read,Glob,Grep")
TIMEOUT = int(CONFIG.get("timeout_seconds", 600))
SESSION_FILE = os.path.join(HERE, ".session")  # gitignored
SYSTEM_PROMPT = (
    "Stai rispondendo a messaggi Telegram dell'unico proprietario del Mac. "
    "Rispondi in italiano, breve, senza markdown pesante. In questa modalita' puoi solo "
    "leggere file: se serve altro (modificare, eseguire, pubblicare) dillo e basta."
)


def keychain_token():
    out = subprocess.run(
        ["security", "find-generic-password", "-a", os.environ.get("USER", ""),
         "-s", CONFIG["keychain_service"], "-w"],
        capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit("Token non trovato nel Portachiavi")
    return out.stdout.strip()


TOKEN = keychain_token()
API = "https://api.telegram.org/bot%s/" % TOKEN


def call(method, data=None, timeout=40):
    body = json.dumps(data or {}).encode()
    req = urllib.request.Request(API + method, body, {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.load(r)


def send(text):
    text = text.strip() or "(vuoto)"
    for i in range(0, len(text), 4000):
        try:
            call("sendMessage", {"chat_id": ALLOWED, "text": text[i:i + 4000]})
        except Exception as e:  # noqa: BLE001
            print("errore invio:", type(e).__name__, file=sys.stderr)


def send_photo(path):
    b = uuid.uuid4().hex
    img = open(path, "rb").read()
    parts = [
        ("--%s\r\nContent-Disposition: form-data; name=\"chat_id\"\r\n\r\n%d\r\n" % (b, ALLOWED)).encode(),
        ("--%s\r\nContent-Disposition: form-data; name=\"photo\"; filename=\"screen.png\"\r\n"
         "Content-Type: image/png\r\n\r\n" % b).encode(), img, ("\r\n--%s--\r\n" % b).encode(),
    ]
    req = urllib.request.Request(API + "sendPhoto", b"".join(parts),
                                 {"Content-Type": "multipart/form-data; boundary=" + b})
    urllib.request.urlopen(req, timeout=60).read()


def claude_bin():
    if os.environ.get("CLAUDE_BIN"):
        return os.environ["CLAUDE_BIN"]
    found = sorted(glob.glob(os.path.expanduser(
        "~/.vscode/extensions/anthropic.claude-code-*-darwin-arm64/resources/native-binary/claude")))
    for p in ("/opt/homebrew/bin/claude", "/usr/local/bin/claude"):
        if os.path.exists(p):
            found.append(p)
    if not found:
        sys.exit("Binario di claude non trovato (imposta CLAUDE_BIN)")
    return found[-1]


CLAUDE = claude_bin()
state = {"proc": None, "busy": False, "lock": threading.Lock()}


def load_session():
    try:
        return open(SESSION_FILE).read().strip() or None
    except OSError:
        return None


def save_session(sid):
    with open(SESSION_FILE, "w") as f:
        f.write(sid or "")
    os.chmod(SESSION_FILE, 0o600)


def typing_loop(stop):
    while not stop.is_set():
        try:
            call("sendChatAction", {"chat_id": ALLOWED, "action": "typing"}, timeout=10)
        except Exception:  # noqa: BLE001
            pass
        stop.wait(4)


def ask_claude(text):
    cmd = [CLAUDE, "-p", text, "--output-format", "json", "--allowedTools", TOOLS,
           "--append-system-prompt", SYSTEM_PROMPT]
    sid = load_session()
    if sid:
        cmd += ["--resume", sid]
    stop = threading.Event()
    threading.Thread(target=typing_loop, args=(stop,), daemon=True).start()
    try:
        proc = subprocess.Popen(cmd, cwd=REPO, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        state["proc"] = proc
        try:
            out, err = proc.communicate(timeout=TIMEOUT)
        except subprocess.TimeoutExpired:
            proc.kill()
            send("Tempo scaduto, ho interrotto.")
            return
        if proc.returncode in (-15, -9):
            send("Interrotto.")
            return
        try:
            data = json.loads(out)
        except ValueError:
            send("Errore di Claude: " + (err.strip() or out.strip())[:500])
            return
        if data.get("session_id"):
            save_session(data["session_id"])
        send(data.get("result") or "(nessuna risposta)")
    finally:
        stop.set()
        state["proc"] = None
        state["busy"] = False


def screen():
    shot = os.path.join(REPO, "scripts", "screen_snap.py")
    subprocess.run([sys.executable, shot], capture_output=True, timeout=60)
    send_photo("/tmp/screen.png")


def handle(text):
    cmd = text.split()[0].split("@")[0].lower() if text.startswith("/") else ""
    if cmd in ("/start", "/help"):
        send("Comandi: /screen (foto dello schermo), /status, /stop, /new (nuova conversazione). "
             "Il resto va a Claude, in sola lettura.")
    elif cmd == "/screen":
        try:
            screen()
        except Exception as e:  # noqa: BLE001
            send("Screenshot non riuscito: %s" % type(e).__name__)
    elif cmd == "/status":
        send("Attivo. Claude sta lavorando: %s. Conversazione: %s. Strumenti: %s." % (
            "si" if state["busy"] else "no", "in corso" if load_session() else "nuova", TOOLS))
    elif cmd == "/stop":
        p = state["proc"]
        if p:
            p.terminate()
        else:
            send("Niente da interrompere.")
    elif cmd == "/new":
        save_session("")
        send("Conversazione azzerata.")
    else:
        with state["lock"]:
            if state["busy"]:
                send("Sto ancora lavorando: aspetta o usa /stop.")
                return
            state["busy"] = True
        threading.Thread(target=ask_claude, args=(text,), daemon=True).start()


def main():
    me = call("getMe")["result"]["username"]
    print("In ascolto come @%s (utente ammesso %d), claude: %s" % (me, ALLOWED, CLAUDE), flush=True)
    offset = None
    while True:
        try:
            res = call("getUpdates", {"timeout": 30, "offset": offset}, timeout=45)
        except (urllib.error.URLError, OSError, ValueError):
            time.sleep(5)
            continue
        for u in res.get("result", []):
            offset = u["update_id"] + 1
            m = u.get("message") or {}
            if m.get("from", {}).get("id") != ALLOWED or m.get("chat", {}).get("type") != "private":
                continue
            if m.get("text"):
                handle(m["text"])


if __name__ == "__main__":
    main()
