#!/bin/bash
# MESA = dossier où Mesa a été compilé (voir LISEZMOI.md)
M=${MESA:-/home/user/outils/mesa}; [ -x "$M/nva8" ] || { echo "nva8 introuvable dans $M : voir LISEZMOI.md" >&2; exit 1; }; B=$(echo $M/mesa-*/b)
export LD_LIBRARY_PATH=$B/src/egl:$B/src/gbm:$B/src/gallium/targets/dri:$M/racine/usr/lib/x86_64-linux-gnu NOUVEAU_CHIPSET=a8 MESA_SHADER_CACHE_DISABLE=true MESA_LOADER_DRIVER_OVERRIDE=nouveau LD_PRELOAD=$B/src/nouveau/drm-shim/libnouveau_noop_drm_shim.so
exec $M/nva8 "$@"
