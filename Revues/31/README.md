# 31 · Arrondi du bout des bottines

[Avant et après](Bottines.jpg) · [Dix variantes](Profils.jpg) · [Transferts à 40 %](Transferts.mp4) · [Planche générale](Planche.jpg) · [Film général](Essai31.mp4)

Sur le 30, une marche est visible au-dessus des orteils de profil et de trois quarts. Elle se lit particulièrement bien sur la chaussure arrière du gabarit fort à 2,88 s dans le [témoin](../30/Diagonales.mp4). Pour retrouver le profil d’une bottine de cuir à bout rond, la variante 9 redistribue le bombé entre quatre rangées de sommets. La pointe reste assez haute pour loger les orteils. La largeur, la trépointe, la semelle et le talon restent identiques.

## Comparaison visuelle

| Critère | Appréciation d’atelier | Observation |
| --- | ---: | --- |
| Profil du bout | 9/10 | Le décrochement au-dessus des orteils s’atténue. Le contour conserve des segments droits au très gros plan. |
| Lecture de trois quarts | 9/10 | La ligne du cuir se prolonge en vol. De face le changement est discret. |
| Continuité des appuis | 9/10 | Les semelles restent en place sous la charge. Le pied libre change encore vite de direction au milieu du pivot. |

Les variantes 1 à 4 enlèvent presque tout le creux devant le cou-de-pied. La 5 donne un profil plus bas. Sur les 6 à 8, le creux devient plus accusé que sur le témoin. Les 9 et 10 rétablissent du volume. La 9 conserve un peu plus de hauteur sur le dessus du cuir avec un déplacement maximal de 4,47 mm.

Le [profil mesuré](profils.csv) relie les sommets les plus avancés de six rangées en projection latérale. La variation de pente des deux segments qui encadrent la rangée 60 passe de 30,06° à 17,32°. Au raccord suivant elle passe de 21,28° à 16,78°. Ces nombres décrivent le contour projeté au repos. Ils ne mesurent pas la torsion de la cheville.

## Contrôles sur les deux gabarits

- [Structure](structure.txt) et [sept niveaux de détail](niveaux.csv). 144 sommets modifiés par gabarit, de 21 à 62,4 mm de hauteur initiale. Aucune inversion de triangle relevée. Le Bas conserve 23 996 triangles de près et 1 050 au niveau le plus léger. Les indices, les poids et les attributs de surface restent identiques. La pièce compressée passe de 636 216 à 636 220 octets.
- [Appuis en diagonale](appuis.csv). À chaque transfert le banc identifie le pied porteur d’après l’ordre des pas. Il suit les sommets de sa semelle toutes les 4 ms, de bout en bout, pour ±45° et ±135°. Sur 36 transferts la dérive maximale est de 0,000847 mm. La vitesse de rotation du pied libre culmine à 251°/s sur le virage à 45° et à 301°/s sur celui à 135°. Les valeurs sont des différences finies sur poses simulées.
- Les 10 200 mesures de cheville correspondent au 30, avec une torsion maximale de 1,961° en pivot. Les [7 960 mesures cuir et tissu](../29/transferts.csv) à 120 Hz donnent les mêmes distances, minimum 0,632 mm. Les plans frontal et arrière du ralenti permettent de distinguer le recouvrement des deux chaussures en projection.
- [Appuis du parcours](appuis19.txt), [pivot](pivot19.txt), [commandes brèves](touches21.txt), [virages](virages18.txt) et [allures](allures18.txt) rejoués sans changement des résultats. Les cinq séries ne constituent pas une mesure des performances sur Latitude.
- Les 420 positions et caps du premier parcours et les 350 relevés complémentaires correspondent au 30. Pour les deux gabarits réunis, le compteur du rendu passe de 291 532 à 44 726 triangles avec le recul de la caméra. Le banc relève 10 ou 12 appels de dessin selon le plan.

Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Témoins et finalistes comparés en Compatibilité puis Forward+. Films en Compatibilité. Aucun nouvel élément externe, aucune modification du modèle source.

## Reproduction

Dans la copie [Vision15](../../Essais/Vision15), exécuter bout31.gd avec un numéro de 1 à 10 après le double tiret et un dossier DEST distinct portant ce numéro. Le 9 fournit jeu/bas31.res. Passer res://bas30.res puis les dix chemins absolus à vues31.gd et profil31.gd. planche31.py utilise les captures de vues31.gd et le dossier de revue. Les scripts structure31.gd, niveaux31.gd et appuis31.gd contrôlent la pièce active. Les captures de diagonales30.gd suivent exactement le témoin. Le montage reprend diagonales30.py avec le numéro 31 au bandeau. Le parcours général reprend film19.gd et complements25.gd avec --tout puis montage25.py avec le numéro 31.
