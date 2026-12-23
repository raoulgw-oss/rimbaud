# Essai 10 · bras pendant le pivot

[Comparaison à vitesse normale](Pivots.mp4) · [Planche](Bras.jpg) · [Proximité des mains](proximite.csv)

Témoin 97c082c. La prise de vue du pivot 08 correspond au même mouvement isolé, le décalage d’horloge de l’essai 09 étant nul. La tête et le tronc entraînaient les deux bras presque sans mouvement aux coudes. Référence qualitative — Patla, Adkin et Ballard, « Online steering », 1999, pour la coordination du changement de direction. Les amplitudes des bras sont des choix d’animation.

## Itérations

1. Un retard du bras suivi d’un retour à la décélération donne une excursion excessive du poignet gauche chez le mince, 124 mm pour le virage positif.
2. En réduisant les angles, la paume s’approche trop de la tunique, à 1,21 mm entre les sommets échantillonnés.
3. Une ouverture de bras progressive limitée à 2,7° dégage les mains pendant la rotation. Le mouvement disparaît aux deux extrémités du pivot et ne concerne pas la canne. Le poignet gauche du mince se déplace de 81 mm en profondeur par rapport à son épaule dans le repère du thorax, contre 19 mm au départ. Côté droit, 73 mm contre 11 mm. Cette mesure décrit une amplitude, pas une note de qualité.

Aux deux quarts de tour, minimum de 13,12 mm entre les sommets contrôlés chez le mince et 28,75 mm chez le fort. Le calcul conserve les extrémités du maillage Humain_001 et le bas de la tunique, avec les poids des os et la forme Fort, à 33 instants par sens et gabarit. Un écart entre sommets ne suffit pas à exclure une traversée entre deux triangles. Le pouce et les doigts restent à examiner de près.

## Contrôles

Godot 4.8 stable 6b1d9928d, Mesa llvmpipe logiciel. Exécuter virage.gd pour les images, bras10.gd pour les excursions, contacts10.gd puis python3 contacts10.py avec le répertoire DEST en argument pour les distances. NumPy et SciPy requis. Les deux séries de 55 poses emploient les mêmes caméras, phases, lumières et tenues. Compatibilité pour le film à 25 images/s, Forward+ pour le second contrôle.

Les résultats [standard](standard.txt), [pivots](pivots.txt), [parcours global](global.txt) et [continuité](continuite.txt) concordent avec la revue 09. Les 7 464 lignes de raccord.gd -- --complet relatives au bassin, au cap et à la tête restent identiques. Le déroulé des pieds est inchangé. Aucun changement de GLB, 6 852 468 octets, 147 858 triangles et une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés. Latitude, performances et intégration au quai non vérifiés.
