# Chèvres du jeu (Gwendal, 23/12/2026)

- **Mawri**, plaine de la Tihama : ports et villes. Blanche, taches noires sur la tête et l'avant-main, poil court, oreilles et cornes courtes, environ 0,64 m au garrot.
- **Montagne du Yémen (jabali)** : zones escarpées hors des villes. Noire, poil long, cornes en arrière, en haut et en dehors (25 cm chez le mâle), oreilles courtes à demi dressées, 0,58 à 0,60 m.

Sources (textes ; aucune photo libre des deux races trouvée, à comparer si on en trouve une) :
[Biodiversity of Domestic Livestock in the Republic of Yemen](https://www.researchgate.net/publication/10857585_Biodiversity_of_Domestic_Livestock_in_the_Republic_of_Yemen),
[Livestock Breeds in Spate Irrigation](https://floodbased.org/wp-content/uploads/2021/05/PN_24_Livestock_breeds_SF.pdf),
[Yemen Mountain Goats](https://breeds.okstate.edu/goats/yemen-mountain-goats).
Ces textes ne connaissent « Tihami » que comme mouton : la chèvre de la Tihama qu'ils décrivent est la Mawri.

Fabrication, pour `RACE=mawri` puis `RACE=montagne` (exporter aussi `MODELE=$PWD/docs/atelier/chevre/modeler.py`) :
`python3 docs/atelier/chevre/modeler.py /tmp/c.npz`, `blender-py docs/atelier/mouton/alleger.py /tmp/c.npz /tmp/c.json`,
`godot --headless -s docs/atelier/mouton/importer.gd -- /tmp/c.json res://art/bibliotheque/animaux/chevre_$RACE.res`.
Robe et mouvements : `art/bibliotheque/animaux/chevre.gdshader`. Le paramètre d'instance `bete` change taches, carrure et rythme.
