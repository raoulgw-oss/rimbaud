# Mémoire des ports

Le Latitude n'a que 512 Mio de mémoire vidéo. Un port quitté doit donc tout rendre.

- Un script reste chargé jusqu'à la fin du jeu, et `@static_unload` n'y change rien (Godot 4.8). Ses `preload()` d'images, de modèles et de sons ne sont donc jamais libérés : dans `art/ports` et `art/bibliotheque`, on écrit `load()`. `preload()` reste permis pour les scripts et les matières.
- `python3 docs/atelier/memoire/stock.py` range dans chaque scène de port la liste de ses fichiers. Elle les charge en arrière-plan avec la scène et les libère avec elle. À relancer quand un port prend un nouveau fichier.
- `vider()` (`aden.gd`, `zeila.gd`) lâche les images et matières partagées. Le jeu l'appelle quand il quitte le port.

Mesuré le 23/12/2026 (images + maillages, comptés par Godot) : Aden 259 Mo, puis 11 Mo une fois quittée, contre 266 Mo gardés avant.
