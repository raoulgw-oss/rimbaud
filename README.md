# Rimbaud

Un jeu de commerce à la voile dans le golfe d'Aden, vers 1880 : on tient la barre d'un boutre sous le vent de la mousson, et l'on croise Rimbaud.

- Les bases du jeu (décisions, règles, images, feuille de route) : [BASES.md](BASES.md).
- Le tableau de coordination entre Codex et Claude : [COORDINATION.md](COORDINATION.md).

## Étape 1 : scène de test « Le bateau ivre »

Une petite scène animée pour vérifier que le moteur tourne bien sur le matériel de Gwendal :
un vieux PC Linux Mint (Dell Latitude, OpenGL 3) et un Samsung Galaxy A05s.

![Capture de la scène de test](docs/capture-scene-test.png)

Ce qu'on voit : un ciel de crépuscule avec des étoiles qui scintillent, une aurore douce,
la lune, des montagnes qui défilent, une mer avec un chemin de lune, un voilier qui tangue,
des étoiles filantes et des lucioles. En haut à gauche, le nombre d'images par seconde.

- Vert : fluide (55 images/s ou plus). Jaune : correct. Rouge : saccadé.
- « + Lucioles » et « − Lucioles » ajoutent ou retirent 500 lucioles pour charger la machine.
- « Qualité » change la finesse de l'image (Haute, Moyenne, Légère, Minimale, Économe). En Économe, le ciel et la lune sont peints une seule fois en image fixe. Le décor est dessiné plus petit puis agrandi, ce qui soulage les vieilles cartes graphiques.
- « Test » essaie les 4 qualités avec 300 puis 3000 lucioles (environ 40 secondes), affiche un tableau et garde la meilleure qualité fluide.

Touches sur PC : Espace = test, Q = qualité, V = limite d'images on/off, flèches haut/bas = lucioles, F = plein écran, Échap = quitter.

## Outil choisi

Godot 4.8 en mode « Compatibilité » (OpenGL 3), qui ne demande pas Vulkan.

## Fabriquer les fichiers (pour le fil qui code)

```
godot --headless --export-release "PC Linux" build/rimbaud-test-linux.x86_64
godot --headless --export-release "Telephone Android" build/rimbaud-test.apk
```

L'APK demande une clé de signature, fournie par les variables
`GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` et `_PASSWORD` (la clé n'est pas dans le dépôt).

Essais automatiques : `-- --autotest` lance le test et quitte ; `-- --capture=fichier.png` prend une capture.
