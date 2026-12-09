#!/usr/bin/env bash
# Build di release iOS (IPA per App Store Connect / TestFlight), già offuscata,
# con i simboli archiviati e il file finale col nome "release_lemani_<versione>_<build>.ipa".
#
#   scripts/build_ios.sh --api-url https://server
#   scripts/build_ios.sh --config config/release.json
#
# Come scripts/build_android.sh: nessun controllo sui pagamenti (va bene finché
# il server è in PAYWALL_MODE=free e gli acquisti restano spenti: il paywall
# mostra "Non disponibile"). Per la release con i pagamenti veri usa
# scripts/build_release.sh ios.
#
# Serve: Xcode con l'Apple ID del programma sviluppatori (Xcode → Impostazioni →
# Accounts) e il team scelto in ios/Runner.xcworkspace → Signing & Capabilities.
# Dopo la build si carica il file con l'app Transporter (Mac App Store) o da
# Xcode → Window → Organizer: manuale operativo §15.7.
set -euo pipefail

cd "$(dirname "$0")/.."

defines=()
while [ $# -gt 0 ]; do
  case "$1" in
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
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "ERRORE: argomento sconosciuto: $1" >&2; exit 1 ;;
  esac
  shift
done
[ "${#defines[@]}" -gt 0 ] || { echo "ERRORE: serve --api-url https://… oppure --config <file>." >&2; exit 1; }

full="$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml | head -n1)"
[ -n "$full" ] || { echo "ERRORE: non trovo 'version:' in pubspec.yaml." >&2; exit 1; }
name="${full%%+*}"
build="${full#*+}"
[ "$build" != "$full" ] || build="0"
label="release_lemani_${name}_${build}"
if ! [[ "$label" =~ ^[A-Za-z0-9._]+$ ]]; then
  echo "ERRORE: il nome '$label' contiene caratteri non sicuri: controlla 'version:' in pubspec.yaml." >&2
  exit 1
fi

symbols="symbols/$full/ios"
mkdir -p "$symbols"
flutter build ipa --release --obfuscate "--split-debug-info=$symbols" "${defines[@]}"

ipa="$(ls build/ios/ipa/*.ipa 2>/dev/null | head -n1 || true)"
[ -n "$ipa" ] || { echo "ERRORE: la build non ha prodotto nessun .ipa in build/ios/ipa/." >&2; exit 1; }
# L'export di Xcode può alzare da solo il numero di build (se App Store Connect
# ha già quello di pubspec): il nome del file segue il numero che c'è davvero
# dentro l'IPA, non quello di pubspec.yaml.
tmp="$(mktemp -d)"
unzip -q -o "$ipa" 'Payload/*.app/Info.plist' -d "$tmp"
actual="$(plutil -extract CFBundleVersion raw -o - "$tmp"/Payload/*.app/Info.plist)"
rm -rf "$tmp"
if [ -n "$actual" ] && [ "$actual" != "$build" ]; then
  echo "ATTENZIONE: nell'IPA il numero di build è $actual (in pubspec.yaml: $build): Xcode l'ha alzato perché App Store Connect conosceva già $build."
  label="release_lemani_${name}_${actual}"
fi
mkdir -p build/release
cp -f "$ipa" "build/release/$label.ipa"

echo
echo "build/release/$label.ipa"
echo "Archivia $symbols (fuori da git): serve a leggere i crash di questa versione."
