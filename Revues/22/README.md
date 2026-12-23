# Essai 22 · Main et ourlet au départ du pivot

[Comparaison](Pivot.jpg) · [Minimum par main](resultats.csv) · [Instants des contacts](contacts.csv)

Le contrôle par sommets de l’essai 15 pouvait manquer une rencontre entre deux faces. Sur le gabarit mince, le nouveau contrôle détecte un contact de la main gauche avec la tunique à 265, 270 et 275 ms après le début de deux pivots. Les poses voisines à 25 images par seconde suffisaient à masquer ce défaut.

La manche suit désormais une ouverture supplémentaire de l’épaule, au maximum **0,65°**, du côté où le bras repart en arrière. Cette correction suit l’élan du premier appui et décroît avec la corpulence jusqu’à zéro sur le gabarit fort. Le visage, les articulations propres à la main, la coupe de la tunique et la trajectoire des hanches restent inchangés.

| Plus petit écart entre les surfaces contrôlées | Avant | Après |
|---|---:|---:|
| 420 poses du parcours 19, mince | 0,260 mm | 5,494 mm |
| 420 poses du parcours 19, fort | 17,241 mm | 17,241 mm |
| Départ des pivots, mince | 0 mm | 5,201 mm |
| Départ des pivots, fort | 17,773 mm | 17,773 mm |

L’essai à 1,1° augmentait encore le dégagement sur le parcours. Le réglage à 0,65° suffit sur les poses vérifiées et conserve mieux la proximité du bras avec le corps.

## Contrôle

Pour chaque main, 3 166 triangles dont les trois sommets reçoivent au moins la moitié de leur poids des os de la main ou des doigts. Comparaison avec les 50 552 triangles de la tunique en pleine définition. Le calcul applique les poids du squelette et la forme de corpulence, puis compare les surfaces en limitant la recherche par des boîtes englobantes. Les positions du poignet à la frontière du masque, les niveaux allégés et les instants intermédiaires ne sont pas couverts.

Le contrôle fin échantillonne les pivots de ±90° et ±180° toutes les 5 ms de 120 à 415 ms, à quatre phases de repos. Soit 960 poses par gabarit et 7 680 mesures de main après correction sur les volumes 0, 0,25, 0,5 et 1. Aucun contact détecté dans ces mesures. Captures de contrôle sous Godot 4.8 Compatibilité et Forward+ logiciels. [Appuis](appuis19.txt), [raccord au pivot](pivot19.txt), [cadences](virages18.txt) et [pas court](touches21.txt) contrôlés. Aucun ajout de triangles ou de matière au personnage. Le calcul des distances est hors jeu.

## Reproduction

Compiler surfaces22.cpp en C++17 avec optimisation -O3 et assertions actives. Exécuter film19.gd avec -- --contacts dans Godot en définissant DEST vers un dossier existant. Depuis ce dossier, lancer le binaire et enregistrer sa sortie dans mesure.csv. Pour les contrôles fins, utiliser pivot22.gd et donner 960 comme argument au binaire. Pour les deux gabarits intermédiaires, utiliser -- --intermediaires avec le script et les arguments 960 0.25 0.5 avec le binaire. synthese22.py reçoit le dossier de sortie puis les dossiers de contrôle. vues22.gd fournit les captures de la planche avec le même protocole DEST. planche22.py prend les deux dossiers de captures puis la destination JPEG.

## Reprise du parcours au clavier

[Film 22](Essai22.mp4) · [Planche](Planche.jpg) · [Comparaison des captures brutes](comparaison.csv). Le parcours 19 a été rendu à nouveau sous Godot 4.8 Compatibilité, 420 images à 25 i/s. Les positions, orientations et allures des deux passages concordent. Seules 43 images de pivot changent, sur le gabarit mince. Les 300 images de marche et de repos sont identiques. La bande des 130 premiers pixels et la moitié droite de l’image restent identiques sur tout le film. Ce contrôle précède le montage et l’encodage. Pour reproduire le montage, passer le numéro 22 comme troisième argument à montage19.py.
