#!/bin/bash
# Refait art/ports/aden/<nom>.scn à partir des modèles de docs/atelier/fusion/sources.
set -e
ICI=$(cd "$(dirname "$0")"; pwd); R=$(cd "$ICI/../../.."; pwd); P=$(mktemp -d /tmp/fusion.XXXX)
NOMS=${@:-$(cd "$ICI/sources"; ls *.glb | sed 's/\.glb//')}
mkdir -p "$P/art/ports/aden" "$P/sortie"
printf '[application]\nconfig/name="fusion"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n' > "$P/project.godot"
for n in $NOMS; do cp "$ICI/sources/$n.glb" "$P/art/ports/aden/"; done
godot --headless --path "$P" --import > "$P/import.txt" 2>&1
godot --headless --path "$P" -s "$ICI/fondre.gd" -- $NOMS 2>&1 | grep -E " surfaces -> |attribut" || true
for n in $NOMS; do cp "$P/sortie/$n.scn" "$R/art/ports/aden/$n.scn"; done
echo "$P"
