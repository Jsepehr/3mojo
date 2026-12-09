#!/usr/bin/env python3
"""Salva uno screenshot dello schermo in un file fisso, così Claude può leggerlo.

Uso:
  python3 scripts/screen_snap.py                 # uno screenshot e basta
  python3 scripts/screen_snap.py --every 3       # ne rifà uno ogni 3 secondi
  python3 scripts/screen_snap.py --simulator     # simulatore iOS acceso, invece del Mac

Il file è /tmp/screen.png (sempre lo stesso: Claude lo rilegge quando glielo chiedi).
Al primo uso macOS chiede il permesso "Registrazione schermo" per il Terminale
(o VS Code): Impostazioni di Sistema > Privacy e sicurezza > Registrazione schermo.
"""
import argparse
import subprocess
import sys
import time

OUT = "/tmp/screen.png"
MAX_WIDTH = 1600  # ridimensiona: immagini più piccole = meno token


def snap(simulator: bool) -> None:
    if simulator:
        cmd = ["xcrun", "simctl", "io", "booted", "screenshot", OUT]
    else:
        cmd = ["screencapture", "-x", "-C", OUT]  # -x niente suono, -C col cursore
    subprocess.run(cmd, check=True, stderr=subprocess.DEVNULL)
    # sips è già in macOS: riduce la larghezza se serve
    subprocess.run(["sips", "--resampleWidth", str(MAX_WIDTH), OUT],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def fingerprint(simulator: bool) -> str:
    """Impronta dello schermo senza barra dei menu (orologio) né cursore."""
    import hashlib
    import os
    import tempfile

    fd, tmp = tempfile.mkstemp(suffix=".png")
    os.close(fd)
    try:
        if simulator:
            cmd = ["xcrun", "simctl", "io", "booted", "screenshot", tmp]
        else:
            cmd = ["screencapture", "-x", tmp]  # senza -C: il cursore non conta
        subprocess.run(cmd, check=True, stderr=subprocess.DEVNULL)
        # taglia 120 px in alto (barra dei menu con l'ora) e riduce
        subprocess.run(["sips", "-c", "800", "1400", "--cropOffset", "120", "0",
                        "--resampleWidth", "400", tmp],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        with open(tmp, "rb") as f:
            return hashlib.md5(f.read()).hexdigest()
    finally:
        os.remove(tmp)


def watch(simulator: bool, poll: float, settle: float) -> None:
    """Stampa 'cambiato' quando lo schermo è cambiato e poi è rimasto fermo."""
    last_sent = fingerprint(simulator)
    snap(simulator)
    print("pronto", flush=True)
    while True:
        time.sleep(poll)
        cur = fingerprint(simulator)
        if cur == last_sent:
            continue
        # aspetta che si stabilizzi (caricamenti, animazioni)
        stable_since = time.time()
        while time.time() - stable_since < settle:
            time.sleep(poll)
            nxt = fingerprint(simulator)
            if nxt != cur:
                cur, stable_since = nxt, time.time()
        last_sent = cur
        snap(simulator)
        print("cambiato", flush=True)


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--every", type=float, help="ripeti ogni N secondi")
    p.add_argument("--watch", action="store_true",
                   help="stampa 'cambiato' (e salva lo screenshot) quando lo schermo cambia")
    p.add_argument("--simulator", action="store_true", help="simulatore iOS")
    a = p.parse_args()
    try:
        if a.watch:
            watch(a.simulator, poll=2.0, settle=3.0)
            return 0
        while True:
            snap(a.simulator)
            print(f"salvato {OUT}", flush=True)
            if not a.every:
                return 0
            time.sleep(a.every)
    except subprocess.CalledProcessError:
        print("Screenshot fallito: manca il permesso Registrazione schermo "
              "(o nessun simulatore acceso).", file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        return 0


if __name__ == "__main__":
    sys.exit(main())
