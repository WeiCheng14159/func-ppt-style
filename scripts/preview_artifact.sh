#!/usr/bin/env bash
# Render Claude slides-artifact slides to PNG with headless Chrome, for visual QA.
# Usage: preview_artifact.sh <project-dir> <blob-map.txt> <out-dir> <slide-id> [<slide-id> ...]
#   <project-dir>   folder holding deck.css and slides/<id>.html
#   <blob-map.txt>  lines of "<blob-id> <local-file-path>" so /_blob/<id> images load offline
#   <out-dir>       where <id>.html, <id>.png and sheet<N>.png are written
# All .fragment elements are shown, so click-by-click slides render in their final state.
set -euo pipefail

PROJ=${1:?project dir}; MAP=${2:?blob map}; OUT=${3:?out dir}; shift 3
[ $# -gt 0 ] || { echo "give at least one slide id" >&2; exit 1; }
CHROME=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
mkdir -p "$OUT"

FONTS='https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400..700&family=Inter:wght@400;600;700&family=JetBrains+Mono:wght@400;600&display=swap'
BASE='* { margin: 0 } body { font: 32px/1.2 sans-serif } body > section { width: 1920px !important; height: 1080px !important; overflow: hidden !important; box-sizing: border-box !important; position: relative; isolation: isolate } aside { display: none !important } p, h1, h2, h3, td, th { overflow-wrap: break-word; text-wrap: pretty } table { width: 100%; border-collapse: separate; border-spacing: 0; border: solid #0003; border-width: 2px 0 0 2px } th, td { padding: .35em .6em; text-align: left; border: solid #0003; border-width: 0 2px 2px 0 } .in, .fade { animation: none !important; } .fragment { opacity: 1 !important }'

for id in "$@"; do
  f="$OUT/$id.html"
  {
    echo "<!doctype html><html><head><meta charset=\"utf-8\"><link rel=\"stylesheet\" href=\"$FONTS\"><style>$BASE</style>"
    echo "<style>$(cat "$PROJ/deck.css")</style></head><body>"
    cat "$PROJ/slides/$id.html"
    echo "</body></html>"
  } > "$f"
  while read -r bid path; do
    [ -n "$bid" ] && sed -i '' "s#/_blob/$bid#file://$path#g" "$f"
  done < "$MAP"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --window-size=1920,1080 --virtual-time-budget=4000 --screenshot="$OUT/$id.png" "file://$f" >/dev/null 2>&1
  echo "rendered $OUT/$id.png"
done

# 2 x 2 contact sheets, when Pillow is available
python3 - "$OUT" "$@" <<'EOF' || echo "(contact sheets skipped: needs Pillow)"
import sys
from PIL import Image
out, ids = sys.argv[1], sys.argv[2:]
for k in range(0, len(ids), 4):
    grp = ids[k:k + 4]
    sheet = Image.new("RGB", (1920 * 2 + 20, 1100 * ((len(grp) + 1) // 2)), (120, 120, 120))
    for j, i in enumerate(grp):
        sheet.paste(Image.open(f"{out}/{i}.png"), ((j % 2) * 1940, (j // 2) * 1100))
    sheet.thumbnail((2400, 2400))
    sheet.save(f"{out}/sheet{k // 4}.png")
    print(f"sheet {out}/sheet{k // 4}.png")
EOF
