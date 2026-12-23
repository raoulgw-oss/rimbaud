# Mémoire des ports

Le Latitude n'a que 512 Mio de mémoire vidéo. Un port quitté doit donc tout rendre.

- Un script reste chargé jusqu'à la fin du jeu, et `@static_unload` n'y change rien (Godot 4.8). Ses `preload()` d'images, de modèles et de sons ne sont donc jamais libérés : dans `art/ports` et `art/bibliotheque`, on écrit `load()`. `preload()` reste permis pour les scripts et les matières.
- `python3 docs/atelier/memoire/stock.py` range dans chaque scène de port la liste de ses fichiers. Elle les charge en arrière-plan avec la scène et les libère avec elle. À relancer quand un port prend un nouveau fichier.
- `vider()` (`aden.gd`, `zeila.gd`) lâche les images et matières partagées. Le jeu l'appelle quand il quitte le port.

Mesuré le 23/12/2026 (images + maillages, comptés par Godot) : Aden 259 Mo, puis 11 Mo une fois quittée, contre 266 Mo gardés avant.

## Images et modèles rangés au plus juste (23/12/2026)

Aucun de ces gestes ne change l'image (comparée point par point sur 27 vues fixes). Au retour avec les moutons, le jeu entier passe de 309 à 255 Mo comptés par Godot ; sur la vraie carte, qui range les photos sur 4 octets par point, les images passent d'environ 181 à 122 Mo.

- `morceaux.py` et `morceaux.gd` : les six peintures de référence (façades, échoppe de Saïd, agence, Rimbaud) pesaient 48 Mo sur la carte pour 3 à 13 % montrés. Trois planches `morceaux_*.png` de 10 Mo ne gardent que les morceaux montrés. Les peintures entières sont dans `sources/`.
- `ombres_sol.py` : l'ombre du soleil au sol dit la distance au bord, quatre fois plus légère et au bord aussi net. La matière lit `clamp(jour_sol*4.-1.5,0.,1.)`.
- `reduire.gd` : reliefs sur deux couches, taches de contact à demi-taille. `dalles.webp` doublait `dalles_relief.res`.
- `pieces.gd` : les pièces du décor sont prêtes d'avance dans `pieces.res`, sans les points que plus rien ne dessine. Le port s'ouvre 0,17 s plus vite ici, davantage sur le Latitude.
- NE PAS serrer les points (`ARRAY_FLAG_COMPRESS_ATTRIBUTES`) des pièces, des passants et des tentures : les matières y reconnaissent une manche ou une voile à une valeur exacte de UV. Et toujours retirer les tangentes avant de serrer : de travers, elles faussent les normales.

