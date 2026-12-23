# 36 · Construction des bottines en cuir

[Comparaison](Cuir.jpg) · [Forward+](CuirForward.jpg) · [Variantes](Variantes.jpg) · [Transferts à 40 %](Diagonales.mp4) · [Planche générale](Planche.jpg) · [Film](Essai36.mp4)

Sur le 35, le dégradé uniforme du cou-de-pied donne à la bottine l’aspect d’une pièce moulée. Le repère choisi est une bottine de cuir à bout rapporté et talon bas. Les coutures dessinent le quartier et le contrefort. Deux plis courts suivent le dessus du pied. La semelle fine du 26 et le bombé du 31 conservent leurs dimensions.

## Comparaison visuelle

- **Construction du cuir, 9/10.** De profil, le tracé du quartier donne du relief au flanc. B1 laisse le bout trop uniforme. B2 sépare la pointe avec une couture fine qui reste visible de trois quarts. B3 perd le creux du pli sur le dessus. B4 souligne trop le bord à la cheville. B2 est retenue. Les plis restent dessinés, leur profondeur ne varie pas encore avec la charge.
- **Bout et semelle, 9/10.** La couture remonte doucement en vue frontale. Le détail s’atténue avec le recul de la caméra. Au très gros plan le contour conserve des segments droits. La première série locale faisait finir la couture au-dessus de la semelle. La série B abaisse le fondu à 10–15 mm dans la pose de référence.
- **Raccord et pivot, 8,8/10.** Les deux changements de cap du ralenti conservent le contact du pied chargé. Le bord de tige accompagne le mollet. Sur les vues arrière, un mouvement latéral du genou reste perceptible lors du transfert de poids.

## Contrôles sur les deux gabarits

Le [patron](../../Essais/Vision15/patron36.gd) enregistre la profondeur et la hauteur en millimètres sur les 1 144 sommets des bottines. Les autres coordonnées UV valent zéro. Le [contrôle de structure](structure.txt) compare les sommets, les normales, les couleurs, la forme Fort, les poids et les indices aux sept niveaux. Aucun triangle ne relie le cuir au pantalon. Le Bas passe de 636 220 à 648 178 octets. Un matériau spécifique au Bas, partagé entre les deux gabarits, reprend les couleurs et la lumière du pigment initial. Sa surpiqûre s’efface avant les traits plus larges.

[Compatibilité](gl_compatibility.csv) et [Forward+](forward_plus.csv) donnent les mêmes comptes que le 35. Sept appels de dessin par gabarit et 147 942 triangles à 1,5 m, 23 369 à 12 m. Les [écarts de pixels](ecarts.csv) à 2,5 et 4 m sont localisés sur les bottines. À 7, 12 et 20 m les images du banc sont identiques au 35. Le cadrage à 1,5 m exclut les pieds. Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Pas de chronométrage sur Latitude.

Les [appuis de marche](appuis19.txt) et les [36 transferts en diagonale](appuis31.txt) donnent moins de 0,001 mm de dérive sur les sommets de semelle. Les 10 200 mesures de cheville correspondent au 35, comme les résultats des contrôles de [vitesse](allures18.txt), de [touches brèves](touches21.txt) et de [virages](virages18.txt).

## Reproduction dans Vision15

Exécuter patron36.gd dans un DEST neuf puis placer bas36.res à côté de pas.gd. structure36.gd compare la ressource au 31. Lancer vues36.gd puis distance35.gd dans des répertoires distincts, successivement en gl_compatibility et forward_plus. planche36.py lit les sous-dossiers vues36_gl_compatibility et vues36_forward_plus du premier argument et écrit dans le second. ecarts36.py prend les dossiers parents des captures de distance du 35 et du 36.

Utiliser diagonales30.gd puis diagonales36.py pour le ralenti. Pour le parcours complet, exécuter film19.gd et complements25.gd avec --tout puis film33.gd. Passer les trois dossiers produits, le dossier de revue et 36 à global33.py. parcours36.py compare les images PNG avant encodage, avec le dossier témoin puis le dossier testé.

Les 870 relevés filmés correspondent au 35. Sur les [images avant compression](zones.csv), 92 sont identiques et 778 diffèrent uniquement à partir de la ligne 458 ou plus bas dans les vues de 720 pixels. Les deux [MP4](encodage.txt) ont été décodés intégralement sans erreur.
