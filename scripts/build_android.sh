#!/usr/bin/env bash
# Build di release Android (AAB e/o APK) per un test, già offuscata, con i
# simboli archiviati e il file finale col nome "release_lemani_<versione>_<build>".
#
#   scripts/build_android.sh [aab|apk|both] --api-url https://server  (default: aab)
#   scripts/build_android.sh [aab|apk|both] --config config/release.json
#
# Per la release pubblica con i controlli sui pagamenti usa
# scripts/build_release.sh, che dà lo stesso nome ai file. Qui non c'è nessun
# controllo sui pagamenti: va bene per il test interno con PAYWALL_MODE=free.
set -euo pipefail

cd "$(dirname "$0")/.."

what="aab"
defines=()
while [ $# -gt 0 ]; do
  case "$1" in
    aab|apk|both) what="$1" ;;
    --api-url)
      shift
      [ $# -gt 0 ] || { echo "ERRORE: --api-url richiede un indirizzo." >&2; exit 1; }
      case "$1" in https://*) ;; *) echo "ERRORE: l'indirizzo deve iniziare con https:// (la release rifiuta il resto)." >&2; exit 1 ;; esac
      defines=("--dart-define=API_BASE_URL=$1")
      ;;
    --config)
      shift
      [ $# -gt 0 ] && [ -f "$1" ] || { echo "ERRORE: --config richiede un file esistente." >&2; exit 1; }
      defines=("--dart-define-from-file=$1")
      ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "ERRORE: argomento sconosciuto: $1" >&2; exit 1 ;;
  esac
  shift
done
[ "${#defines[@]}" -gt 0 ] || { echo "ERRORE: serve --api-url https://… oppure --config <file>." >&2; exit 1; }

full="$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml | head -n1)"
[ -n "$full" ] || { echo "ERRORE: non trovo 'version:' in pubspec.yaml." >&2; exit 1; }
symbols="symbols/$full/android"
mkdir -p "$symbols"
common=(--release --obfuscate "--split-debug-info=$symbols" "${defines[@]}")

case "$what" in
  aab)  flutter build appbundle "${common[@]}" ;;
  apk)  flutter build apk "${common[@]}" ;;
  both) flutter build appbundle "${common[@]}"; flutter build apk "${common[@]}" ;;
esac

echo
if [ "$what" = "both" ]; then scripts/name_release.sh all; else scripts/name_release.sh "$what"; fi
echo "Archivia $symbols (fuori da git): serve a leggere i crash di questa versione."
