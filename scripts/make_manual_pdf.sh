#!/usr/bin/env bash
# Crea il PDF del manuale operativo (docs/manuale_operativo.md), fuori dal progetto.
#
#   scripts/make_manual_pdf.sh                   -> ~/Documents/Lemani/Manuale_operativo_Lemani.pdf
#   scripts/make_manual_pdf.sh /percorso/file.pdf
#
# Serve Google Chrome (si usa senza interfaccia per stampare in PDF) e Python 3.
# La prima volta scarica la libreria "markdown" in un ambiente separato
# (~/.cache/lemani_pdf), poi funziona anche offline.
set -euo pipefail
cd "$(dirname "$0")/.."

out="${1:-$HOME/Documents/Lemani/Manuale_operativo_Lemani.pdf}"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$chrome" ] || { echo "ERRORE: serve Google Chrome in /Applications." >&2; exit 1; }

venv="$HOME/.cache/lemani_pdf"
if [ ! -x "$venv/bin/python" ]; then
  python3 -m venv "$venv"
  "$venv/bin/pip" install -q markdown
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp assets/fonts/manrope/Manrope-Regular.ttf assets/fonts/manrope/Manrope-Bold.ttf \
   assets/fonts/manrope/Manrope-ExtraBold.ttf "$work/"

"$venv/bin/python" - "$work" <<'PY'
import markdown, re, sys
work = sys.argv[1]
src = open("docs/manuale_operativo.md", encoding="utf-8").read()
# I link ad altri file del progetto non servono nel PDF: restano come testo.
src = re.sub(r'\[([^\]]+)\]\((?!https?://|#)[^)]+\)', r'\1', src)
html = markdown.markdown(src, extensions=["tables", "fenced_code", "toc", "sane_lists"])
css = """
@font-face{font-family:M;src:url(Manrope-Regular.ttf);font-weight:400}
@font-face{font-family:M;src:url(Manrope-Bold.ttf);font-weight:700}
@font-face{font-family:M;src:url(Manrope-ExtraBold.ttf);font-weight:800}
@page{size:A4;margin:18mm 16mm 18mm 16mm}
body{font-family:M,-apple-system,Helvetica,Arial,sans-serif;font-size:10.2pt;line-height:1.5;color:#1b2333}
h1{font-size:23pt;font-weight:800;color:#0236B3;margin:0 0 6pt}
h2{font-size:14.5pt;font-weight:800;color:#0236B3;margin:20pt 0 6pt;padding-top:8pt;border-top:1.5px solid #dfe5f3;break-after:avoid}
h3{font-size:11.5pt;font-weight:700;margin:12pt 0 4pt;break-after:avoid}
p,li{orphans:3;widows:3}
code{font-family:Menlo,monospace;font-size:8.6pt;background:#eef1f8;padding:1px 4px;border-radius:3px}
pre{background:#f3f5fa;border:1px solid #dfe5f3;border-radius:5px;padding:7pt 9pt;white-space:pre-wrap;word-break:break-word;break-inside:avoid}
pre code{background:none;padding:0;font-size:8.4pt}
table{border-collapse:collapse;width:100%;margin:8pt 0;font-size:9pt}
th,td{border:1px solid #cfd7ea;padding:4pt 6pt;vertical-align:top;text-align:left}
th{background:#e7ecf8;font-weight:700}
tr{break-inside:avoid}
blockquote{margin:8pt 0;padding:6pt 10pt;border-left:3px solid #0236B3;background:#f3f5fa}
a{color:#0236B3;text-decoration:none}
ul,ol{padding-left:16pt}
hr{border:0;border-top:1px solid #dfe5f3;margin:14pt 0}
"""
open(work + "/manuale.html", "w", encoding="utf-8").write(
    "<!doctype html><html lang='it'><head><meta charset='utf-8'>"
    "<title>Manuale operativo di Lemani</title><style>" + css + "</style></head><body>"
    + html + "</body></html>")
PY

mkdir -p "$(dirname "$out")"
"$chrome" --headless=new --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$out" "file://$work/manuale.html" >/dev/null 2>&1
echo "$out"
