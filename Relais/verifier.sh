#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
sha256sum -c SHA256SUMS
gd=${GODOT:-godot}
out=$(mktemp -d)
echo "Captures et journaux dans $out"
for m in Vision15 CowasjeeV2; do
 "$gd" --headless --path "$m/jeu" --import >"$out/$m-import.log" 2>&1
 script=capture; count=7
 if [ "$m" = CowasjeeV2 ]; then script=distance; count=3; fi
 DEST="$out/$m" "$gd" --path "$m/jeu" --audio-driver Dummy --rendering-method gl_compatibility -s "$PWD/$m/$script.gd" >"$out/$m.log" 2>&1
 for ((i=0;i<count;i++)); do test -s "$out/$m$i.png"; done
done
if grep -E 'ERROR:|SCRIPT ERROR' "$out"/*.log; then exit 1; fi
(cd CowasjeeV2 && python3 verifier.py)
