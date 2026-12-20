# Rimbaud · Interface et rencontres

![Vue directe, bulle et prix des lots](echoppe.jpg)

Correction à la maquette d’échoppe de #37. Conserver la vue directe, les marchandises accessibles et la bulle. Les prix de l’exemple correspondent à 3 thalers par sac et 17 places libres. Recalculer chaque total à partir de la quantité disponible dans le jeu.

## Boutons

Les 16 PNG transparents sans libellé se trouvent dans `art/ui/boutons/`. Pour chaque nom, ajouter le suffixe `_normal.png`, `_survol.png`, `_appui.png` ou `_inactif.png`. Utiliser le survol aussi pour le focus clavier.

| Nom | Taille | Libellé en titre.ttf | Marges de découpe gauche, haut, droite, bas |
| --- | --- | --- | --- |
| action | 264 × 56 | 23 px | 24, 12, 24, 15 |
| secondaire | 264 × 56 | 23 px | 24, 12, 24, 15 |
| retour | 191 × 52 | 22 px | 24, 12, 24, 15 |
| lot | 144 × 54 | 20 px | 12, 12, 12, 15 |

Centrer le libellé 2 px au-dessus du milieu. À l’appui, le descendre de 3 px en gardant la zone active fixe. Texte brun #302317 sur les fonds clairs au repos, crème #FFF0CC sur le bleu, gris clair #EEE7D9 si indisponible. Ombre de 1 px vers le bas. Espacer les lots de 12 px et réserver 28 px pour le total. Pour les dialogues, texte.ttf en 22 px sur 34 px, notes en 18 px sur 24 px.

## Rencontres

Les portraits de Zeila dans `art/portraits/` mesurent 240 × 300. Abou Bakr est une interprétation illustrée. L’abban est un personnage de la quête. Dans `art/rimbaud/`, righas_pont.png mesure 30 × 70, pieds en bas, à afficher à 34 px de haut sur le pont comme dans passagers.gd.
