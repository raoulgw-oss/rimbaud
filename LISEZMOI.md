# Rimbaud : livraisons pour le PC Linux

Cette branche ne contient que le jeu prêt à jouer (pas le code).

- `version.txt` : la dernière version du jeu.
- `rimbaud.pck` : le contenu du jeu, remplacé à chaque version.
- `moteur.txt` et `moteur/rimbaud.x86_64.xz` : le moteur Godot 4.8, changé rarement.
- `lanceur.sh` : met le jeu à jour puis le lance. `installer.sh` : pose l'icône sur le bureau.

Installation, une seule fois, dans un terminal :

    wget -qO- https://raw.githubusercontent.com/raoulgw-oss/rimbaud/livraisons/installer.sh | bash
