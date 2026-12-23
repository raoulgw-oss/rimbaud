# 26 · Bottines et semelles

[Avant et après](Bottines.jpg) · [Quatre variantes](Variantes.jpg) · [Film](Essai26.mp4) · [Parcours](Planche.jpg)

Gwendal trouvait la chaussure trop proche d’un pavé et la semelle trop épaisse. Sur le 25, le bord supérieur de la trépointe reste à 16 mm du sol sur toute la longueur. La pointe haute et la ligne horizontale continue donnent au pied un aspect massif. Le pantalon passe aussi à travers le cuir au-dessus du talon.

## Choix de forme

La référence de construction est une bottine de cuir à talon bas. Sur le 26, le bord de trépointe se trouve entre 7,8 et 8,8 mm du sol à l’avant et à 14,3 mm au talon. Il s’agit de la hauteur extérieure visible, mesurée sur les sommets du modèle au repos. Le creux sous la voûte atteint 9 mm. Le bout est plus bas et légèrement décalé côté gros orteil. La longueur d’appui est inchangée.

| Variante | Lecture de profil et en mouvement |
| --- | --- |
| A | La pointe descend presque en ligne droite depuis le cou-de-pied. |
| B | Le dessus du bout forme un palier et la cheville paraît trop fine. |
| C | Le bout est mieux arrondi. Le tissu traverse encore la tige quand le talon monte. |
| **D retenue** | La forme de C est conservée. Le tissu suit le pied dans la tige et rejoint progressivement le mouvement du mollet. Le dessous de la semelle est fermé. |

Les vues utilisent la même caméra et les mêmes instants. Les trois fichiers de variantes permettent de repartir de bottines26.gd et de reproduire les essais A, B et C sur copie avec patch. Le 25 reste disponible à la révision 3540ba1.

## Contrôles

- **Géométrie** — [Mesures](controle26.txt). Aucun sommet déplacé au-dessus de 201 mm dans la pose de référence. Les faces de départ sont conservées. 42 triangles supplémentaires par pied ferment le dessous en suivant la voûte. Aucune inversion détectée sur les triangles contrôlés. Le fichier bas26.res occupe 627 826 octets. L’original atelier.glb reste intact. Le script de marche charge la pièce de remplacement uniquement sur le générique.
- **Contact au sol** — [Semelles pondérées](appuis19.txt). Sur les deux gabarits, 264 sommets bas contrôlés pendant la marche, les pas courts et les pivots. Écart au sol du point le plus bas et dérive du pied porteur inférieurs à 0,001 mm sur ces échantillons. Les repères de talon et de pointe du 25 sont conservés.
- **Tige** — Le [test elliptique](tige26.txt) est une approximation. Le résultat dépasse encore très légèrement le rayon de référence, qui ne suit pas la forme réelle du cuir. La comparaison des triangles pondérés à 30 Hz donne [1 752 contacts sur 1 752 mesures avant](cuir25.csv) et [aucun après](cuir26.csv), avec un minimum de 0,616 mm entre les surfaces. Ce contrôle concerne le bas du pantalon et les bottines à pleine définition.
- **Commande** — Les 420 poses du [parcours](parcours.csv) ont les mêmes positions et caps que le 25. Tests de vitesse, virages, pas courts, 64 couples de caps, pivot et 192 arrêts à quatre fréquences réussis. Les entrées sont simulées dans Godot 4.8 stable sous Xvfb. Aucune mesure de performance sur Latitude.

## Reproduction

Dans la copie de rendu Godot, lancer bottines26.gd avec DEST pointant vers un dossier vide et l’argument utilisateur 1 après --. Copier bas26.res dans la copie autonome à côté de pas.gd. Lancer vues26.gd avec un DEST distinct pour chaque version. planche26.py prend les dossiers avant et après puis le chemin JPEG. Le 25 se rend avec le script pas.gd témoin.

Pour les surfaces, préparer deux sous-dossiers 25 et 26 dans DEST, puis exécuter cuir26.gd. Dans chacun, copier Bas.poses sous les deux noms attendus par surfaces22.cpp, Tunique.poses et Humain_001.poses. Ici les deux noms de fichiers du banc correspondent au cuir et au tissu. Lancer le binaire avec le nombre de poses par gabarit imprimé par le script. Pour le film, reprendre les commandes de la revue 25 avec le numéro 26.

## Contrôle fin

Le même test à 120 Hz sur la variante D donne [6 976 mesures sans intersection](fin.csv). La distance minimale de 0,615 mm reste faible. Pour reproduire ce banc, remplacer les deux occurrences de 30 Hz dans une copie de cuir26.gd par 120 Hz. Le binaire reçoit alors 1 744 poses. Le test ne couvre ni les mouvements hors parcours ni les maillages simplifiés.

Sur le [plan continu Forward+](forward.csv), les deux gabarits réunis représentent 291 532 triangles à 2,50 m, 43 750 à 12 m et 291 532 au retour. Le coût ajouté à 12 m est de huit triangles pour les deux corps par rapport au 25. Le compteur reste à douze appels de dessin. Les gros plans excluent les jambes du champ.
