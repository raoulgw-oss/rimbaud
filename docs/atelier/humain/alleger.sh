#!/bin/bash
# Refait art/bibliotheque/personnages/<nom>/<nom>.scn à partir de docs/atelier/humain/sources/<nom>.glb
set -e
ICI=$(cd "$(dirname "$0")"; pwd); R=$(cd "$ICI/../../.."; pwd); P=$(mktemp -d /tmp/humain.XXXX)
printf '[application]\nconfig/name="humain"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n' > "$P/project.godot"
for n in "$@"; do cp "$ICI/sources/$n.glb" "$P/"; done
godot --headless --path "$P" --import > "$P/import.txt" 2>&1
for n in "$@"; do
 godot --headless --path "$P" -s "$ICI/alleger_humain.gd" -- "res://$n.glb" "res://$n.scn" $FORMES 2>&1 | grep -E " -> |attaches|SCRIPT" || true
 [ -d "$R/art/bibliotheque/personnages/$n" ] && cp "$P/$n.scn" "$R/art/bibliotheque/personnages/$n/$n.scn"
done
echo "$P"
