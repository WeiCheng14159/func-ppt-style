#!/usr/bin/env bash
# Recreate the FuNCtions Lab slide template from scratch with officecli.
# Usage: new_deck.sh <out.pptx> [content_slides=1]
# Produces: slide 1 = cover, slides 2..N+1 = content slides.
# Every slide gets the Duke Engineering + FuNCtions Lab logos (bottom-left)
# and a slide number (bottom-right), matching FunctionsLab_Slides_Template.pptx.
set -euo pipefail

OUT=${1:?usage: new_deck.sh <out.pptx> [content_slides]}
N=${2:-1}
ASSETS="$(cd "$(dirname "$0")/../assets" && pwd)"
DUKE="$ASSETS/duke_engineering_logo.png"
LAB="$ASSETS/functions_lab_logo.png"
FONT="Helvetica Neue"
NAVY="001F6D"

[ -e "$OUT" ] && { echo "refusing to overwrite $OUT" >&2; exit 1; }
officecli create "$OUT" >/dev/null
officecli set "$OUT" / --prop defaultFont="$FONT" >/dev/null

# Shapes shared by every slide: logos + slide number (positions in EMU, from the template master).
chrome() { # $1 = slide index
  cat <<EOF
 {"command":"add","parent":"/slide[$1]","type":"picture","props":{"name":"DukeLogo","src":"$DUKE","x":"214744","y":"6215787","width":"972742","height":"548640","alt":"Duke Engineering"}},
 {"command":"add","parent":"/slide[$1]","type":"picture","props":{"name":"LabLogo","src":"$LAB","x":"1399308","y":"6215787","width":"858741","height":"548640","alt":"FuNCtions Lab"}},
 {"command":"add","parent":"/slide[$1]","type":"shape","props":{"name":"SlideNumber","text":"$1","x":"11497235","y":"6451257","width":"542365","height":"28.75pt","font":"$FONT","size":"16","color":"000000","align":"right","valign":"bottom","fill":"none","line":"none"}}
EOF
}

{
  echo '['
  # Cover: title + subtitle, centered (template: 40 pt bold navy title, 24 pt subtitle).
  cat <<EOF
 {"command":"add","parent":"/","type":"slide","props":{"layout":"Title Only","title":"Presentation Title"}},
 {"command":"set","path":"/slide[1]/shape[1]","props":{"x":"12pt","y":"70.5pt","width":"936pt","height":"188pt","font":"$FONT","size":"54","bold":"true","color":"$NAVY","align":"center","valign":"middle"}},
 {"command":"add","parent":"/slide[1]","type":"shape","props":{"name":"Subtitle","text":"Tagline\\nAuthors\\nVenue","x":"12pt","y":"291.8pt","width":"936pt","height":"153.6pt","font":"$FONT","size":"24","color":"000000","align":"center","valign":"middle","fill":"none","line":"none"}},
EOF
  chrome 1
  for ((i = 2; i <= N + 1; i++)); do
    echo ','
    # Content slide: title placeholder in the template's position (40 pt bold navy, left-aligned).
    cat <<EOF
 {"command":"add","parent":"/","type":"slide","props":{"layout":"Title Only","title":"Slide Title"}},
 {"command":"set","path":"/slide[$i]/shape[1]","props":{"x":"30pt","y":"131954","width":"900pt","height":"731646","font":"$FONT","size":"40","bold":"true","color":"$NAVY","align":"left","valign":"middle"}},
EOF
    chrome "$i"
  done
  echo ']'
} | officecli batch "$OUT" >/dev/null

officecli close "$OUT" >/dev/null
echo "Created $OUT (1 cover + $N content slides)"
