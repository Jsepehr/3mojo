#!/usr/bin/env bash
# Revisione delle segnalazioni di Lemani, senza copiare il token a mano.
#
#   scripts/moderazione.sh                 elenco delle segnalazioni aperte
#   scripts/moderazione.sh selfie <id>     scarica il selfie e lo apre (Anteprima)
#   scripts/moderazione.sh chiudi <id>     segnalazione risolta: cancella il record
#
# Il token ADMIN_TOKEN resta sul VPS (nel .env): lo script entra in SSH e fa
# la chiamata da lì, quindi sul Mac non passa mai. Il selfie viene salvato in
# una cartella temporanea e cancellato appena chiudi Anteprima / premi Invio.
#
# Variabili (con i valori attuali come predefiniti):
#   LEMANI_SSH          raen@0kopjen.cserverhost.cloud   utente e indirizzo del VPS
#   LEMANI_DEPLOY_DIR   ~/raen/server/deploy             cartella del deploy sul VPS
#
# Procedura completa (cadenza, cosa fare per i minorenni): docs/procedura_moderazione.md
set -euo pipefail

host="${LEMANI_SSH:-raen@0kopjen.cserverhost.cloud}"
dir="${LEMANI_DEPLOY_DIR:-~/raen/server/deploy}"
cmd="${1:-elenco}"
id="${2:-}"

# Un id valido sono 32 cifre esadecimali (come nel server): niente caratteri
# che la shell remota possa interpretare.
check_id() {
  [[ "$id" =~ ^[0-9a-f]{32}$ ]] || {
    echo "ERRORE: serve l'id di una segnalazione (lo vedi nell'elenco)." >&2
    exit 1
  }
}

# Esegue sul VPS: curl verso l'HTTPS pubblico col token letto dal .env.
# $1 = metodo, $2 = percorso. Il token passa da stdin a curl (non nei processi).
remote_call() {
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$host" \
    "cd $dir && \
     T=\$(grep '^ADMIN_TOKEN=' .env | cut -d= -f2-) && \
     D=\$(grep '^LEMANI_DOMAIN=' .env | cut -d= -f2-) && \
     printf 'header = \"Authorization: Bearer %s\"\n' \"\$T\" | \
       curl -sS --fail-with-body -K - -X $1 \"https://\$D$2\""
}

case "$cmd" in
  elenco|lista|list)
    raw="$(remote_call GET /admin/reports)" \
      || { echo "ERRORE: non riesco a leggere le segnalazioni. Controlla rete, VPS e ADMIN_TOKEN." >&2; exit 1; }
    python3 -I - "$raw" <<'PY'
import json, sys
from datetime import datetime, timezone

data = json.loads(sys.argv[1])
if not data.get("recordsEnabled", True):
    print("ATTENZIONE: il server non salva i record (manca MODERATION_KEY).")
reports = data.get("reports", [])
if not reports:
    print("Nessuna segnalazione aperta.")
    sys.exit(0)

def parse(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00"))

now = datetime.now(timezone.utc)
labels = {
    "fakePhoto": "foto falsa", "inappropriatePhoto": "foto inappropriata",
    "harassment": "molestie", "underage": "SEMBRA MINORENNE",
    "spam": "spam/truffa", "other": "altro",
}
# Prima i minorenni, poi i più vecchi (le 24 ore corrono da createdAt).
reports.sort(key=lambda r: ("underage" not in r["reasons"], r["createdAt"]))
print(f"{len(reports)} segnalazione/i aperta/e (le più urgenti in alto):\n")
for r in reports:
    age = now - parse(r["createdAt"])
    ore = int(age.total_seconds() // 3600)
    motivi = ", ".join(f"{labels.get(k, k)} x{v}" for k, v in r["reasons"].items())
    flag = "  <-- PRIORITÀ" if "underage" in r["reasons"] else ""
    scaduta = "  <-- OLTRE 24 ORE" if ore >= 24 else ""
    chiusa = "sessione chiusa dal server" if r["autoClosed"] else "sessione non chiusa"
    print(f"id: {r['id']}{flag}{scaduta}")
    print(f"   segnalata da {ore} ore · {r['reportCount']} segnalazione/i · {chiusa}")
    print(f"   motivi: {motivi}")
    print(f"   selfie: {'sì' if r['hasSelfie'] else 'no'} · si cancella da sola il {r['expiresAt'][:10]}\n")
PY
    ;;

  selfie)
    check_id
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    out="$tmp/segnalazione.jpg"
    remote_call GET "/admin/reports/$id/selfie" > "$out" \
      || { echo "ERRORE: selfie non trovato (id sbagliato o già cancellato)." >&2; exit 1; }
    open "$out"
    read -r -p "Guarda il selfie. Premi Invio per cancellare il file temporaneo. " _
    ;;

  chiudi|cancella|delete)
    check_id
    read -r -p "Cancellare per sempre il record $id? (s/N) " risposta
    [ "$risposta" = "s" ] || { echo "Annullato."; exit 0; }
    remote_call DELETE "/admin/reports/$id" > /dev/null \
      && echo "Record cancellato." \
      || { echo "ERRORE: non cancellato (id sbagliato o già cancellato)." >&2; exit 1; }
    ;;

  -h|--help|help) sed -n "2,16p" "$0" ;;
  *) echo "ERRORE: comando sconosciuto: $cmd (usa elenco, selfie <id>, chiudi <id>)" >&2; exit 1 ;;
esac
