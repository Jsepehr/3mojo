#!/usr/bin/env bash
# Materiali grafici per le schede degli store (Play Console / App Store Connect).
#
#   scripts/store_assets.sh icon                    icona 512x512 (PNG)
#   scripts/store_assets.sh feature                 immagine in primo piano 1024x500 (PNG)
#   scripts/store_assets.sh crop <cartella>         ritaglia gli screenshot del telefono
#
# Dove finiscono: ~/Downloads (cambia con la variabile LEMANI_OUT).
#
# - icon:    ridimensiona l'icona iOS da 1024 px. Play vuole 512x512, quadrata,
#            senza angoli arrotondati (li applica Google).
# - feature: apre docs/store_assets/feature_graphic.html in Chrome senza
#            interfaccia e salva uno screenshot 1024x500. Per cambiare testo o
#            colori, modifica quel file HTML.
# - crop:    prende tutti i PNG della cartella (screenshot del telefono,
#            1080x2400), li ordina per nome e li ritaglia a 1080x2160: Play non
#            accetta immagini con un lato più del doppio dell'altro. Toglie 160 px
#            in alto (barra di stato e fascetta DEBUG) e 80 in basso.
#            Escono lemani_screenshot_1.png, _2.png... in <LEMANI_OUT>/lemani_screenshot/.
set -euo pipefail
cd "$(dirname "$0")/.."

out="${LEMANI_OUT:-$HOME/Downloads}"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
icon_src="ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"

case "${1:-}" in
  icon)
    sips -z 512 512 "$icon_src" --out "$out/lemani_icona_512.png" >/dev/null
    echo "$out/lemani_icona_512.png"
    ;;
  feature)
    [ -x "$chrome" ] || { echo "ERRORE: serve Google Chrome in /Applications." >&2; exit 1; }
    "$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
      --window-size=1024,500 \
      --screenshot="$out/lemani_immagine_primo_piano_1024x500.png" \
      "file://$PWD/docs/store_assets/feature_graphic.html" >/dev/null 2>&1
    echo "$out/lemani_immagine_primo_piano_1024x500.png"
    ;;
  crop)
    dir="${2:-}"
    [ -d "$dir" ] || { echo "ERRORE: indica la cartella con gli screenshot: scripts/store_assets.sh crop <cartella>" >&2; exit 1; }
    mkdir -p "$out/lemani_screenshot"
    i=1
    for f in $(ls "$dir"/*.png | sort); do
      w="$(sips -g pixelWidth "$f" | awk '/pixelWidth/{print $2}')"
      h="$(sips -g pixelHeight "$f" | awk '/pixelHeight/{print $2}')"
      if [ "$w" != "1080" ] || [ "$h" != "2400" ]; then
        echo "ATTENZIONE: $f è ${w}x${h}, non 1080x2400: lo salto." >&2
        continue
      fi
      sips --cropToHeightWidth 2160 1080 --cropOffset 160 0 "$f" \
        --out "$out/lemani_screenshot/lemani_screenshot_$i.png" >/dev/null
      echo "$out/lemani_screenshot/lemani_screenshot_$i.png"
      i=$((i + 1))
    done
    ;;
  *)
    sed -n '2,20p' "$0"; exit 1 ;;
esac
