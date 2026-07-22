#!/bin/sh
# Regenerates the board images in images/ from the PCB file.
# Requires kicad-cli (KiCad 8+) and python3.
set -e
cd "$(dirname "$0")/.."
PCB=$(ls *.kicad_pcb | head -1)

# 3D renders
kicad-cli pcb render --side top --quality high --width 1600 --height 1200 \
  -o images/board-top.png "$PCB"
kicad-cli pcb render --side bottom --quality high --width 1600 --height 1200 \
  -o images/board-bottom.png "$PCB"

# PCB editor style layout view: plot each layer, then stack them into one SVG
# with per-layer opacity so both copper layers stay visible.
TMP=$(mktemp -d)
for L in B.Cu F.Cu B.Silkscreen F.Silkscreen Edge.Cuts; do
  kicad-cli pcb export svg --mode-single --page-size-mode 2 --exclude-drawing-sheet \
    -l "$L" -o "$TMP/layer-$L.svg" "$PCB" > /dev/null
done
TMPDIR_SVG="$TMP" python3 - <<'EOF'
import os, re
tmp = os.environ["TMPDIR_SVG"]
layers = [("B.Cu", 0.85), ("F.Cu", 0.85), ("B.Silkscreen", 0.9),
          ("F.Silkscreen", 1.0), ("Edge.Cuts", 1.0)]
parts, header = [], None
for name, opacity in layers:
    svg = open(f"{tmp}/layer-{name}.svg").read()
    m = re.search(r'(<svg[^>]*>)(.*)</svg>', svg, re.S)
    if header is None:
        header = m.group(1)
        # Replace the physical mm size with a large pixel size so the image
        # displays at a useful width (the viewBox keeps the aspect ratio).
        w = float(re.search(r'width="([\d.]+)mm"', header).group(1))
        h = float(re.search(r'height="([\d.]+)mm"', header).group(1))
        header = re.sub(r'width="[\d.]+mm"', 'width="1600"', header)
        header = re.sub(r'height="[\d.]+mm"', f'height="{round(1600 * h / w)}"', header)
    parts.append(f'<g opacity="{opacity}">{m.group(2)}</g>')
out = '<?xml version="1.0" encoding="UTF-8"?>\n' + header + "\n" + "\n".join(parts) + "\n</svg>\n"
open("images/board-layout.svg", "w").write(out)
EOF
rm -r "$TMP"
echo "Done: images/board-top.png images/board-bottom.png images/board-layout.svg"
