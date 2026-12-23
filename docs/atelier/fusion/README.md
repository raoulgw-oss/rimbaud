# Fondre les teintes, alléger au loin

**Pourquoi.** La carte du Latitude dessinait chaque couleur à part : 47 dessins pour les étals de la façade, 23 pour la boutique de Saïd, 81 pour Rimbaud. Dans la rue d'Aden : 276 dessins par image.

**Ce qui est fait.** `fondre.gd` met la teinte dans chaque point du modèle (`COLOR.rgb`) et la nature de la matière dans `COLOR.a` (peinte, peau, or, botte…). Toutes les teintes d'un modèle se dessinent alors d'un coup. Les points, les images et les niveaux de détail ne changent pas.

| | avant | après |
|---|---|---|
| Surfaces des neuf modèles | 285 | 37 |
| Dessins, rue d'Aden (vue `z14`) | 279 | 127 |
| Triangles, même vue | 443 000 | 341 000 |
| Modèles en mémoire vidéo (Aden) | 97 Mo | 101 Mo |

Écart moyen entre les images avant et après : moins de 1,2 niveau sur 255, invisible.

- `sources/` : les modèles d'origine (hors du jeu). `bash fondre.sh [nom…]` refait `art/ports/aden/<nom>.scn`.
- `alleger.gd` : donne des niveaux de détail à un `.res` qui n'en a pas.
- `Objet.alleger_au_loin(piece, seuil, biais)` : même modèle, moins de triangles au-delà d'un seuil. Utilisé pour les intérieurs vus de la rue, la façade et les trieuses.

**Si une couleur ou un nom de matière change dans un modèle**, relire `_genre()` : c'est là que « c78a64 » devient de la peau.
