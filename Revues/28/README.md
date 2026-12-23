# 28 · Le tibia accompagne la bottine

[Avant et après au ralenti](Appuis.mp4) · [Planche des chevilles](Cheville.jpg) · [Film général](Essai28.mp4) · [Planche générale](Planche.jpg)

Gwendal a repéré une cheville tordue lors des changements d’appui en diagonale. Le contrôle des semelles du 27 laissait passer deux problèmes. Pendant le rassemblement, le pied restait presque horizontal alors que le genou se pliait. Pendant le pivot, la chaussure changeait de cap et le genou continuait de viser l’avant du corps. Le haut de la bottine suivait entièrement le pied, ce qui accentuait la cassure au bord du cuir.

## Comparaison

Sur la planche à 2,46 s, le pied arrière du 27 flotte à plat sous une jambe inclinée. Dans le 28, le bout descend pendant le vol et le haut du cuir suit le mollet. À 3,15 s puis à 3,37 s, le pli du genou accompagne la direction du pied. La semelle garde son épaisseur du 26. Le ralenti montre les deux versions côte à côte, filmées avec la même caméra à la moitié de la vitesse.

| Maximum sur les deux gabarits | 27 | A | 28 |
| --- | ---: | ---: | ---: |
| Flexion au rassemblement | 37,0° | 23,0° | 23,0° |
| Flexion à 2,46 s | 37,0° | 22,0° | 19,0° |
| Torsion pendant les virages de ±45° | 14,8° | 3,7° | 1,9° |
| Torsion sur tous les pivots testés | 19,4° | 4,5° | 2,0° |

[Mesures par cap](angles.csv). La flexion est la pente de l’axe vertical du tibia dans le repère du pied, après retrait des orientations de repos. La torsion est la rotation résiduelle après redressement de cet axe. Ces mesures sur os à 100 Hz servent à comparer les poses. Elles ne constituent pas une mesure clinique de la cheville.

## Choix

A fait suivre au genou 75 % du cap relatif, au tibia 80 %, et laisse le bout descendre de 15° au maximum. B applique tout le cap et porte la descente à 18° pendant le vol du dernier pas, entre 20 et 89 % du cycle. B diminue la torsion mais le cuir reste rigide. C et D font suivre le mollet à la tige avec une pondération complète puis partielle, calculée sur la hauteur du modèle d’origine. E, retenue, utilise la hauteur réelle du cuir après la mise en forme du 26. Le tissu et le cuir suivent ainsi la même courbe de déformation de 82 à 186 mm. Les sommets de semelle sont en dessous de cette bande.

Le [contrôle d’appui](appuis19.txt) garde une dérive du pied porteur inférieure à 0,001 mm sur les deux gabarits. Les essais de vitesse, pas courts, 64 couples de caps, 192 arrêts à quatre fréquences et pivot passent. [Contrôle de distance](niveaux.csv) sur les deux parcours du 27 avec la nouvelle déformation, 15 708 mesures sans contact. Les grands plans ont été contrôlés sous Godot 4.8 logiciel en Compatibilité et Forward+. La tige reste une déformation pondérée, sans simulation des plis du cuir. La limite la plus visible demeure le raccord entre le pantalon bouffant et le mollet à forte flexion.

## Reproduction

Dans la copie autonome, cuir28.gd reçoit le coefficient de pondération après -- et écrit bas28.res dans DEST. Utiliser 1 pour C, 0.67 pour D, et 1 hauteur pour E. Le script de marche charge la ressource uniquement sur le générique. Les fichiers de la révision cdc43f5 fournissent le témoin. Exécuter cheville28.gd avec un DEST distinct pour chaque variante puis bilan28.py avec le CSV de sortie et les dossiers. Pour vues28.gd, utiliser -- --avant avec les scripts témoins décrits ci-dessous puis refaire la prise sans cette option. planche28.py reçoit les deux dossiers de prises puis le chemin du JPEG.

Pour detail28.gd, placer à côté des scripts de la copie de rendu les trois scripts témoins de cdc43f5. Renommer humain_v3.gd en temoin28.gd, foulee.gd en foulee27.gd et pas.gd en pas27.gd. Dans ce dernier, adapter les trois chemins de scripts, y compris le test de chemin du générique. Lancer detail28.gd puis ralenti28.py avec le répertoire des 168 images et le nom du MP4. Pour le parcours complet, utiliser film19.gd et complements25.gd puis montage25.py avec le numéro 28.

## Transferts en diagonale

Le banc transferts28.gd rejoue 1,84 m de marche puis des changements de cap de +45°, −45°, +135° et −135°, sur les deux gabarits à 120 Hz. Le [contrôle entre le tissu et le cuir](transferts.csv) donne 7 960 mesures sans intersection, avec 0,632 mm de marge minimale. Le [contrôle entre les deux chaussures](espace.csv) donne au minimum 35,28 mm sur 3 980 mesures. Il subsiste un recouvrement visuel dans certaines projections de trois quarts. Les surfaces sont distinctes dans l’espace sur les échantillons testés.

Pour reproduire, utiliser le banc de surfaces de la revue 26 avec le script transferts28.gd puis entre28.py avec le sous-dossier 26 du banc, un dossier de sortie distinct et le chemin du binaire surfaces22 compilé.
