#!/usr/bin/env bash
# GODOT = éditeur 4.8. Avec LINUX_RUNTIME = modèle linux_release.x86_64,
# créer aussi le paquet de première installation.
set -euo pipefail
cd "$(dirname "$0")/.."
dest="$PWD/build/aden"
mkdir -p "$dest"
work=$(mktemp -d "$dest/stage.XXXXXXXX")
mkdir -p "$work/projet/art" "$work/Aden-Linux"
cp -r art/etals art/animation art/navires art/relief art/sons art/zeila "$work/projet/art/"
cp art/{ciel,eau,cote,ville,quai}.png "$work/projet/art/"
cp icon.svg "$work/projet/"
# Le jeu exclut art/animation. La copie temporaire contient uniquement la démo.
sed 's/^exclude_filter=.*/exclude_filter=""/' export_presets.cfg > "$work/projet/export_presets.cfg"
sed -e 's|^run/main_scene=.*|run/main_scene="res://art/animation/ports.tscn"|' -e 's|^config/name=.*|config/name="Rimbaud - Aden"|' project.godot > "$work/projet/project.godot"
cd "$work"
"${GODOT:-godot}" --headless --path projet --import
"${GODOT:-godot}" --headless --path projet --export-pack "PC Linux" "$work/Aden-Linux/Aden.pck"
test -s Aden-Linux/Aden.pck
zip -q -9 -j Aden-MAJ.zip Aden-Linux/Aden.pck
mv Aden-MAJ.zip "$dest/"
if [[ -n "${LINUX_RUNTIME:-}" ]]; then
    install -m 755 "$LINUX_RUNTIME" Aden-Linux/Aden
    cp "$GODOT_LICENSES"/{LICENSE,COPYRIGHT}-Godot.txt Aden-Linux/
    zip -q -9 -r Aden-Linux.zip Aden-Linux
    mv Aden-Linux.zip "$dest/"
fi
