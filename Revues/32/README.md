# 32 · Rotation de la bottine libre

[Comparaison au ralenti ×10](Pivot.mp4) · [Planche des appuis](Pivot.jpg) · [Parcours entier](Essai32.mp4) · [Planche générale](Planche.jpg)

Sur le 31, le pied libre accélère presque jusqu’au milieu du transfert. La pointe balaie rapidement la diagonale alors que la jambe change d’appui. La cheville donne alors l’impression de tourner d’un coup. Le 32 sépare la levée de la rotation horizontale. La semelle commence à monter à 12,8 ms. La rotation démarre à 17,6 ms, tient une vitesse régulière au milieu du pas, puis se termine avant la pose. Chaque transfert dure toujours 320 ms.

Le ralenti suit le deuxième transfert d’un pivot de 135° après 1,84 m de marche. Les colonnes présentent les mêmes instants et les mêmes vues. Le gabarit mince tourne dans un sens, le fort dans l’autre. La courbe représente la vitesse angulaire de la chaussure autour de la verticale, mesurée tous les 4 ms. Les deux colonnes partagent la même échelle.

## Choix de la courbe

| Maximum sur les deux gabarits | 31 | 32 |
| --- | ---: | ---: |
| Rotation du pied libre en pivot à ±45° | 251°/s | 229°/s |
| Rotation du pied libre en pivot à ±135° | 301°/s | 275°/s |
| Accélération angulaire | 4 273°/s² | 3 862°/s² |
| Hauteur libre sous la semelle | 35,83 mm | 32,60 mm |
| Vitesse verticale sur trois points de semelle | 486 mm/s | 440 mm/s |
| Accélération sur les mêmes points | 21,62 m/s² | 18,02 m/s² |
| Torsion cheville et tibia pendant le pivot | 1,961° | 1,875° |
| Dérive du pied porteur | 0,000847 mm | 0,000847 mm |

Parmi les [24 réglages](variantes.csv), a à f lient encore la levée à la rotation. Ils augmentent la vitesse verticale. Les essais suivants séparent les deux courbes. Certains laissent la pointe se déplacer davantage près du sol. Les finalistes v, w et x se distinguent surtout à la réception. Le réglage **w** donne la plus faible vitesse verticale maximale des trois dans les 36 dernières millisecondes, 105 mm/s. Les écarts de quelques millimètres par seconde entre ces trois essais ne sont pas perceptibles au visionnage.

Les mesures de vitesse et d’accélération proviennent de différences finies. Le tableau des variantes donne aussi le déplacement horizontal résiduel vers la position d’appui la plus proche dans le temps, sous 0,5 et 1 mm de hauteur. Ce déplacement du pied encore en vol est distinct de la dérive au sol. Le banc suit trois sommets sur la chaussure libre et tous les sommets bas de la chaussure porteuse. La torsion est échantillonnée séparément à 100 Hz.

## Lecture visuelle

| Critère | Appréciation d’atelier | Observation |
| --- | ---: | --- |
| Changement d’appui en diagonale | 9/10 | De face, le pied traverse le milieu du pas plus régulièrement. La différence se lit surtout au ralenti. |
| Raccord de cheville | 9/10 | De dos, la tige reste en ligne avec le mollet pendant la levée. L’autre jambe peut masquer le contour selon le point de vue. |
| Stabilité du haut du corps après la marche | 9/10 | Le bassin, les mains et la tête conservent leurs poses. Le départ directement au repos reste à examiner. |

## Contrôles

- [36 transferts](appuis.csv), [axes du pied](axes.csv) et [17 568 comparaisons de poses](axes.txt). Aucun changement mesuré sur le bassin, le thorax, la tête, les mains ni le pied porteur pendant les transferts comparés. Les deux extrémités du mouvement du pied libre sont conservées.
- [Clavier en diagonale](clavier32.txt). Les touches de direction ont été injectées dans Godot puis relâchées après le virage. Sur les 53 os des deux gabarits, l’écart maximal entre le pilote au clavier et la trajectoire prévue reste inférieur à 0,001 mm. [Autres pivots](pivot19.txt), [appuis](appuis19.txt), [touches brèves](touches21.txt), [virages](virages18.txt) et [allures](allures18.txt).
- À 120 Hz, écart minimal de 0,632 mm sur [7 960 mesures cuir et tissu](transferts.csv). Entre les bottines, minimum de 35,28 mm sur [les diagonales](espace.csv) et 29,37 mm sur [les quarts et demi-tours](espace90.csv). Ces minima concernent les poses échantillonnées.
- Les 420 positions et caps du premier parcours et les 350 relevés complémentaires correspondent au 31. Le compteur pour les deux gabarits passe de 291 532 à 44 726 triangles avec le recul de la caméra. Le banc relève 10 ou 12 appels de dessin selon le plan.
- Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Compatibilité pour le parcours et le ralenti, Forward+ pour les instants de contrôle. Aucun changement de maillage, de matériau ou de niveau de détail. Pas de mesure sur Latitude. Aucune ressource externe ajoutée.

## Reproduction dans Vision15

Le témoin est le fichier jeu/foulee.gd du commit de891aa. Conserver ce fichier sous un autre chemin pour les comparaisons. Les scripts axes32.gd et vues32.gd prennent le témoin puis res://foulee.gd après le double tiret. montage32.py lit le dossier de vues, axes.csv et le dossier de sortie. Pour le parcours complet, exécuter film19.gd et complements25.gd avec --tout puis montage25.py avec le numéro 32.

variantes32.py prend le fichier témoin, variantes.csv et un nouveau dossier. Il recrée le témoin et les 24 courbes. Pour chaque courbe, utiliser son chemin à la place de res://foulee.gd dans les bancs appuis31.gd et cheville28.gd. Conserver la sortie texte du premier sous appuis31.txt. Passer ce même chemin à pointe32.gd. Le dossier DEST de ces deux derniers relevés correspond à celui de la courbe. bilan32.py lit l’ensemble des dossiers et écrit le tableau de comparaison.

Pour espace90.csv, reprendre le banc transferts28.gd en limitant la fenêtre à la durée du pivot, à partir de debut_pivot, et les caps à 90°, −90°, 180° et −180°. Comparer les deux chaussures avec entre28.py et le banc surfaces22.cpp.
