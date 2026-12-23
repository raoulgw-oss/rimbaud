# Allures du capitaine

Au clavier, le capitaine avance à 3,65 m/s dehors à Aden, 2,85 à Zeila et 2,25 dans les échoppes. Son ancienne marche faisait 1,08 m par cycle : six pas par seconde, d'où le dandinement. Les trois allures d'ici font 2,7 à 3 pas par seconde.

Elles viennent de vraies personnes filmées : base de mouvements de l'université Carnegie Mellon (mocap.cs.cmu.edu, libre d'usage), sujets 7, 16 et 35, lue dans le fichier `cmu_2020_dfe3e9e0.h5` que dm_control distribue (storage.googleapis.com/dm_control/, 454 Mio, non copié ici). Le mannequin de référence est `humanoid_CMU_V2020.xml`, dans le paquet Python `dm_control` (Apache 2.0).

Refaire `art/bibliotheque/personnages/allures.res` :

1. `godot --headless -s docs/atelier/capitaine/allures/squelette.gd -- squelette.json` : le squelette commun.
2. `python3 allures.py cmu_2020_dfe3e9e0.h5 humanoid_CMU_V2020.xml squelette.json allures.json` : une foulée par allure, reportée sur ce squelette, pied porteur tenu au sol.
3. `godot --headless -s docs/atelier/capitaine/allures/fabriquer.gd -- allures.json`

Contrôles : `docs/atelier/capitaine/appuis.gd` (glissement des pieds), `ALLURE=course DEST=/tmp/course.png` avec `planche.gd` (huit phases de profil, de dos et de trois quarts).

La futa s'écarte devant les cuisses dans `capitaine.gdshader` (`pousser`) : le script lui donne à chaque image la place des hanches et des genoux.
