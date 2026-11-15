#!/usr/bin/env bash
# Mostra in italiano quante persone usano Lemani, leggendo le metriche del
# server (nessun nome, email o IP: solo contatori).
#
#   scripts/server_stats.sh              numeri attuali e novità dall'ultima volta
#   scripts/server_stats.sh --reset      riparte da zero (ricorda questi valori)
#
# Variabili (con i valori attuali come predefiniti):
#   LEMANI_SSH   raen@0kopjen.cserverhost.cloud   utente e indirizzo del VPS
#   LEMANI_DEPLOY_DIR   ~/raen/server/deploy      cartella del deploy sul VPS
#
# I contatori sono totali dall'ultimo avvio del server: lo script salva
# l'ultima lettura in ~/.lemani_stats_last.json (fuori dal repository) e
# mostra la differenza. Dopo un riavvio del server i contatori ripartono da 0
# e lo script lo segnala.
set -euo pipefail

host="${LEMANI_SSH:-raen@0kopjen.cserverhost.cloud}"
dir="${LEMANI_DEPLOY_DIR:-~/raen/server/deploy}"
state="$HOME/.lemani_stats_last.json"

[ "${1:-}" = "--reset" ] && rm -f "$state" && echo "Ripartito da zero: la prossima lettura è il nuovo punto di partenza."

raw="$(ssh -o BatchMode=yes -o ConnectTimeout=10 "$host" \
  "cd $dir && T=\$(grep ^METRICS_TOKEN .env | cut -d= -f2) && docker compose exec -T caddy wget -qO- --header \"Authorization: Bearer \$T\" http://raen:8080/metrics")" \
  || { echo "ERRORE: non riesco a leggere il server ($host). Controlla la rete e che il VPS sia acceso." >&2; exit 1; }

python3 - "$raw" "$state" <<'PY'
import json, os, sys
now = json.loads(sys.argv[1])
state = sys.argv[2]
prev = None
if os.path.exists(state):
    try:
        prev = json.load(open(state))
    except Exception:
        prev = None

def g(d, *path, default=0):
    for p in path:
        if not isinstance(d, dict) or p not in d:
            return default
        d = d[p]
    return d

up = now.get("uptimeSeconds", 0)
restarted = bool(prev) and up < g(prev, "uptimeSeconds")
if restarted:
    prev = None

def num(v):
    # Alcuni contatori (es. moderationRecords) sono un dizionario di conteggi.
    if isinstance(v, dict):
        return sum(x for x in v.values() if isinstance(x, (int, float)))
    return v

def line(label, *path):
    v = num(g(now, *path))
    if prev is None:
        return f"  {label:<38}{v:>6}"
    d = v - num(g(prev, *path))
    extra = f"   (+{d} nuovi)" if d > 0 else ""
    return f"  {label:<38}{v:>6}{extra}"

days = up / 86400
print(f"Server attivo da {days:.1f} giorni." + ("  Il server si è riavviato: i contatori sono ripartiti da 0." if restarted else ""))
print()
print("ADESSO")
print(line("Persone online ora", "sessions", "connected"))
print()
print("DALL'AVVIO DEL SERVER" + (" (e novità dall'ultima lettura)" if prev else ""))
print(line("Sessioni avviate con Start", "messages", "hello"))
print(line("Sessioni chiuse con End", "messages", "end"))
print(line("Aggiornamenti di posizione", "messages", "presence"))
print(line("Richieste d'incontro mandate", "messages", "sendEncounterRequest"))
print(line("Risposte (sì/no) alle richieste", "messages", "respondToEncounterRequest"))
print(line("Messaggi di chat inoltrati", "messages", "chatMessage"))
print(line("Match chiusi", "messages", "endMatch"))
print(line("Blocchi", "messages", "block"))
print(line("Segnalazioni salvate", "moderationRecords"))
rej = now.get("rejected") or {}
if rej:
    print()
    print("RIFIUTI DEL SERVER (potrebbero indicare un problema):")
    for k, v in sorted(rej.items()):
        print(f"  {k}: {v}")
if prev is not None:
    new = g(now, "messages", "hello") - g(prev, "messages", "hello")
    print()
    print(f"In breve: {new} nuove sessioni dall'ultima lettura." if new > 0
          else "In breve: nessuna nuova sessione dall'ultima lettura.")
else:
    print()
    print("(Prima lettura: dalla prossima volta vedrai anche le novità.)")
json.dump(now, open(state, "w"))
PY
