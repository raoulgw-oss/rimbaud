# Aden · spécialisation du sol

[Compatibilité](compatB.jpg) et [Forward+](vkB.jpg). Témoin à gauche, version spécialisée à droite. Les lignes correspondent au bout du quai, au marché et à la douane.

Les cinq surfaces de sol utilisaient aussi le code du tablier, des papiers, des façades et des étals. Le préprocesseur écarte ces branches pour le sol. Le style 4 central reste sous y = 0, le style 5 commence à z = 5,09 avec y ≤ 0,011 et les reliefs sont à |x| ≥ 62 ou z ≤ −35. Recontrôler ces bornes si le décor change. Deux lectures du relief des joints sont évitées hors du quai, avec une marge de filtrage. Brume, ombres, caméra, niveaux de détail et cache inchangés.

## Essai du 23 décembre

Dans une copie de test Godot 4.8, exécuter controle.gd avec DEST comme préfixe absolu de sortie et MESURE=1 pour chronométrer en Compatibilité. Le témoin reconstruit le programme sans spécialisation ni restriction des joints. La scène est figée en vue V à 1280 × 720. Chaque passage au quai et au marché mesure 12 images après 4 de chauffe. Essais logiciels Mesa llvmpipe, sans mesure sur Latitude.

| Repère | A (ms) | B (ms) | B (ms) | A (ms) | Appels |
|---|---:|---:|---:|---:|---:|
| Quai | 196,35 | 174,94 | 197,30 | 190,02 | 193 |
| Marché | 240,00 | 235,28 | 225,83 | 243,02 | 76 |

La baisse moyenne est de 3,7 % au quai et 4,5 % au marché sur cette série. Le quai reste très variable. La douane sert de contrôle visuel. En Compatibilité, 2 pixels diffèrent au marché (écart maximal de 19 sur 255), aucun ailleurs. En Forward+ sans MESURE, deux images de chauffe lors du contrôle initial, 143, 781 et 288 pixels diffèrent respectivement, de 1 sur 255 au maximum. Les deux captures successives de B sont identiques pour chaque vue dans les deux moteurs. Comparaisons sur les PNG avant réduction.
