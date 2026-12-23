# 38 · Pli de flexion du cuir

[Comparatif au ralenti](Plis.mp4) · [Planche de détail](Plis.jpg) · [Variantes](Variantes.jpg) · [Appuis opposés](Appuis.jpg) · [Parcours complet](Essai38.mp4) · [Planche générale](Planche.jpg)

Sur le 37, les traits du dessus du pied restent fixes alors que la cheville fléchit. Le repère visuel est le pli qui se creuse sur le cou-de-pied d’une bottine de cuir souple lorsque le tibia s’incline vers l’avant. Le 38 module le dessin de chaque bottine selon cette inclinaison. Le changement est progressif entre 4 et 24°, indépendamment de la cadence.

## Comparaison visuelle

- **Souplesse du cuir, 9/10.** De profil à 0,52 s et de trois quarts à 0,72 s, l’ombre se creuse derrière la pointe. À 1,05 s, la cheville se déplie et le dessus retrouve le dessin du 37. Le changement se lit surtout en gros plan. Le contour du cuir reste celui du 37, le pli est un effet de surface.
- **Construction du dessus, 9/10.** Le dessin A croise la couture du quartier. B et C ajoutent deux traits presque parallèles au pli existant. D élargit la zone sombre du côté des orteils. E repousse le petit pli vers la cheville. L’intensité 0,45 est discrète en vol et 1 donne une ombre trop marquée à l’appui. E2, à 0,75, laisse le trait de couture lisible.
- **Appuis, 9/10.** Sur le plan de face, le pli apparaît sur le pied droit du mince et le gauche du fort quand ils sont en appui opposé. Les semelles gardent la position du 37. Le haut de la tige paraît encore mince et raide à la jonction du mollet.

## Contrôles

[Structure du Bas](structure.txt). Le signe de la deuxième coordonnée UV distingue les 572 sommets de chaque bottine. Aucun triangle ne mélange les côtés ou le pantalon sur les sept niveaux. Positions, indices, normales, couleurs, forme Fort et poids restent identiques. La ressource compressée passe de 648 178 à 648 273 octets. Un même matériau sert aux deux gabarits.

- [10 200 mesures](validation.csv) des deux chevilles à 100 Hz sur six caps et deux volumes. L’écart maximal entre le coefficient effectivement transmis au matériau et celui recalculé depuis les orientations globales est inférieur à 0,000001.
- [Isolation des côtés](cotes.csv). Pour chaque moteur, six paires de poses avec les deux gabarits simultanés. Les images avec la compression à zéro reproduisent le 37. La somme des deux variations isolées reproduit le résultat actif au pixel près. Aucun pixel ne reçoit les deux variations.
- [Recul de caméra](distance.csv) en [Compatibilité](gl_compatibility.csv) et [Forward+](forward_plus.csv). À 4 m, écart maximal d’un niveau sur 255. Les images sont identiques à 7, 12 et 20 m. À 1,5 m, les pieds sont hors cadre. Le témoin de distance est le 36, identique au 37 sur cette phase de marche droite. Les sept appels par gabarit et les décomptes de triangles sont inchangés.
- [Premier parcours avant compression](zones.csv). Sur 420 images de 1 440 × 720, les 293 images différentes ne changent qu’à partir de la ligne 596. Les [36 transferts diagonaux](appuis31.txt), les [appuis de marche](appuis19.txt), les [commandes](clavier32.txt), les [vitesses](allures18.txt), les [virages](virages18.txt) et les positions et angles de cheville reproduisent les mesures du 37. La dérive maximale des semelles reste inférieure à 0,001 mm.

Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Films en Compatibilité. Pas de chronométrage sur Latitude.

## Reproduction dans Vision15

Exécuter patron38.gd dans un DEST neuf puis placer bas38.res à côté de pas.gd. Passer res://bas38.res à structure38.gd. validation38.gd exporte les coefficients lus dans le moteur. Exécuter variantes38.py avec le répertoire jeu du 38 et une destination neuve. Exécuter vues38.gd en donnant successivement ce dossier puis ses sous-dossiers b à e comme DEST.

Exécuter cotes38.gd avec un DEST distinct pour chaque moteur, cotes38_gl_compatibility puis cotes38_forward_plus. Passer leur dossier parent et les noms gl_compatibility et forward_plus à ecarts38.py. duo38.py prend le parent et le dossier de revue. distance38.py lit les deux dossiers contenant les captures de distance35.gd dans les sous-dossiers distance35_gl_compatibility et distance35_forward_plus.

Pour le ralenti, reconstituer le témoin i5 via variantes37.py sur la révision e061f1a. Exécuter film38.gd avec le chemin absolu de i5 puis actuel. Donner à DEST le sous-dossier mouvement du dossier de variantes du 38. Passer ce dossier de variantes et la destination à planche38.py. Utiliser global33.py avec les trois dossiers produits par film19.gd et complements25.gd avec --tout puis film33.gd, le dossier de revue et 38.

Les 870 lignes des trois parcours filmés correspondent au 37. Le recul de caméra passe de 291 532 à 44 726 triangles pour les deux gabarits réunis. Les deux [MP4](encodage.txt) sont encodés en H.264 à 25 images par seconde.
