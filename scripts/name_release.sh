#!/usr/bin/env bash
# Copia l'AAB / l'APK di release appena costruito con un nome che dice cos'è:
#
#   release_lemani_<versione>_<build>.aab     es. release_lemani_1.0.0_3.aab
#
#   scripts/name_release.sh [aab|apk|all]     (default: all = quelli che esistono)
#
# Il file va in build/release/ (fuori da git). Il nome usa solo lettere,
# numeri, punto e trattino basso: niente "+" (è il separatore del numero di
# build in pubspec.yaml, ma in un nome di file, in un URL o in un caricamento
# da browser può diventare uno spazio), niente spazi né accenti, quindi va
# bene per Play Console e per qualunque sistema operativo.
#
# Gli originali di Flutter (app-release.aab / app-release.apk) restano dove
# sono: la copia non li tocca.
set -euo pipefail

cd "$(dirname "$0")/.."

kind="${1:-all}"
case "$kind" in aab|apk|all) ;; *) echo "ERRORE: usa aab, apk o all." >&2; exit 1 ;; esac

full="$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml | head -n1)"
[ -n "$full" ] || { echo "ERRORE: non trovo 'version:' in pubspec.yaml." >&2; exit 1; }
name="${full%%+*}"                       # 1.0.0
build="${full#*+}"                       # 3
[ "$build" != "$full" ] || build="0"     # versione senza "+"
label="release_lemani_${name}_${build}"
if ! [[ "$label" =~ ^[A-Za-z0-9._]+$ ]]; then
  echo "ERRORE: il nome '$label' contiene caratteri non sicuri: controlla 'version:' in pubspec.yaml." >&2
  exit 1
fi

mkdir -p build/release
copied=0
copy() { # <sorgente> <estensione>
  if [ -f "$1" ]; then
    cp -f "$1" "build/release/$label.$2"
    echo "build/release/$label.$2"
    copied=1
  elif [ "$kind" = "$2" ]; then
    echo "ERRORE: non trovo $1: costruisci prima la release." >&2
    exit 1
  fi
}
{ [ "$kind" = "apk" ] || copy build/app/outputs/bundle/release/app-release.aab aab; }
{ [ "$kind" = "aab" ] || copy build/app/outputs/flutter-apk/app-release.apk apk; }

[ "$copied" -eq 1 ] || { echo "ERRORE: nessuna release da rinominare." >&2; exit 1; }
