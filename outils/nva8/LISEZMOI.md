# Compter le travail de la carte du Latitude, sans le Latitude

Le vrai compilateur de la carte NVA8 (pilote nouveau de Mesa) tourne ici sur une carte simulée.
Il donne le nombre d'instructions de chaque matière. Ce n'est pas un temps : F10 sur le Latitude fait foi.
Les branches non exécutées sont comptées aussi, donc une baisse du nombre ne garantit pas un gain égal.

1. Sources : `mesa_25.2.8.orig.tar.xz` (archive.ubuntu.com). Il faut aussi flex, bison, meson, ninja,
   libdrm-dev, libdrm-nouveau2 et libpciaccess-dev (dépaquetés dans `racine/` si on n'est pas root).
2. Dans `mesa-25.2.8` : `meson setup b -Dgallium-drivers=nouveau -Dvulkan-drivers= -Dplatforms= -Dglx=disabled
   -Degl=enabled -Dgbm=enabled -Dgles2=enabled -Dopengl=true -Dllvm=disabled -Dtools=nouveau,glsl,drm-shim`, puis `ninja -C b`.
3. Compiler `nva8.c` (EGL et GL de Mesa) vers `$MESA/nva8`.
4. Capturer les matières du jeu : lancer Godot avec un `XDG_DATA_HOME` neuf, `MESA_SHADER_CACHE_DISABLE=true`
   et `MESA_SHADER_CAPTURE_PATH=/tmp/sh`.
5. `bash outils/nva8/compte.sh /tmp/sh` : instructions fragment, registres, instructions sommet, matière.
