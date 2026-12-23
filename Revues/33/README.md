# 33 · Premier appui du pivot depuis l’arrêt

[Ralenti ×5](Depart.mp4) · [Planche avant et après](Depart.jpg) · [Film au clavier](Essai33.mp4) · [Planche générale](Planche.jpg)

À l’arrêt, le 32 lançait le bassin à sa vitesse latérale maximale dès la première image du pivot. Après une marche, le même virage bénéficiait déjà d’une amorce progressive. Le 33 reprend cette amorce depuis l’arrêt. À 80 ms, le bassin s’est déplacé de 5 mm au lieu de 14,8 mm. La tête reste mieux centrée pendant la prise d’appui. À 320 ms, les positions suivies rejoignent celles du 32.

Dans le [film général](Essai33.mp4), le dernier plan commence à 30,80 s. Les touches bas et droite déclenchent un pivot vers 45°, suivi d’une marche en diagonale puis d’un arrêt. Les trois dernières vignettes de la planche générale reprennent cette séquence.

## Cinq amorces comparées

| Maximum sur le premier transfert | 32 | 33 |
| --- | ---: | ---: |
| Vitesse latérale initiale du bassin | 206,12 mm/s | 0,28 mm/s |
| Vitesse latérale initiale de la tête | 219,52 mm/s | 13,69 mm/s |
| Déport maximal du bassin | 20,97 mm | 17,45 mm |
| Pic d’accélération latérale du bassin pendant le pas | 2,04 m/s² | 2,84 m/s² |
| Pic d’accélération latérale de la tête pendant le pas | 4,26 m/s² | 3,08 m/s² |

[Variantes](variantes.csv) · [Positions](depart.csv) · [Concordance](controle.txt) · [Douze phases respiratoires](phases.csv)

Les vitesses initiales sont des moyennes sur les quatre premières millisecondes. Les accélérations sont calculées entre échantillons du pas. Elles excluent le saut de vitesse que faisait le 32 à la sortie du repos. La nouvelle amorce reporte une partie de l’accélération du bassin au cours du pas. Les maxima du tableau concernent les deux gabarits en ±45° et ±135° à phase respiratoire initiale commune.

La variante a2 réduit davantage le déport, mais elle atténue le transfert sur la jambe porteuse. Les réglages a4 à a6 réintroduisent progressivement le balancement. Le choix a3 conserve la courbe déjà validée après marche et la plus faible accélération latérale maximale de tête parmi ces cinq variantes. Au départ à +45° sur douze phases du repos, la variation maximale de vitesse latérale de tête entre les intervalles juste avant et juste après l’entrée passe de 216 à 10 mm/s.

## Lecture et contrôles

- **Amorce du pivot, 9/10.** De face, le buste se déplace plus progressivement au-dessus du pied d’appui. De dos, la ceinture donne un repère de mouvement plus net que la silhouette des épaules. L’écart se distingue mieux au ralenti.
- **Appuis, 9/10.** [36 transferts depuis l’arrêt](appuis.csv), dérive maximale du pied porteur de 0,000759 mm. La torsion de cheville maximale passe de 1,846° à 1,860°. L’écart reste faible et sous les 2°. Sur [2 776 mesures du cuir contre le tissu](transferts.csv) à 120 Hz, minimum de 0,635 mm.
- **Mains et tunique.** Sur [984 mesures](mains.csv) à 125 Hz, minimum de 4,55 mm contre 4,56 mm sur le témoin. Le test porte sur les doigts et la tunique. Un contrôle distinct du départ en marche droite a révélé que le pantalon traverse par endroits le bas de la tunique. Ce défaut existe sur le témoin et reste ouvert.
- **Clavier.** [Huit départs](clavier.txt) après 420 ms de repos. Écart maximal de 0,000241 mm sur les 53 os entre commande et référence. Après une marche, les résultats des bancs du 32 sont conservés, y compris les poses de la pièce Bas et les angles de cheville.
- Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Compatibilité pour les films, comparaison des mêmes instants en Forward+. Aucun ajout de ressource externe. Maillages, matériaux, niveaux de détail et allures inchangés. Le parcours commun affiche 291 532 à 44 726 triangles pour les deux gabarits et 10 ou 12 appels de dessin. Pas de mesure sur Latitude.

## Reproduction

Le témoin est jeu/foulee.gd au commit 63449fc. Le facteur latéral en début de pivot est le carré de 1 − (1 − u)ⁿ pour une progression u entre 0 et 1. Les variantes a2 à a6 utilisent les exposants 2 à 6 uniquement sur le premier transfert depuis le repos. Les scripts depart33.gd et phases33.gd reçoivent en arguments les chemins du témoin et des variantes. bilan33.py lit le premier relevé et le dossier de revue contenant depart.csv, avec les deux versions identifiées par 32 et 33.

Pour les appuis au repos, reprendre appuis31.gd, cheville28.gd et transferts28.gd avec une longueur de marche nulle. mains33.gd reçoit les chemins de contacts22.gd et de la trajectoire puis surfaces22.cpp mesure les distances. repos33.gd injecte les touches de direction. vues33.gd reçoit les deux trajectoires. montage33.py utilise le dossier des vues, depart.csv et le dossier de revue. global33.py assemble les dossiers produits par film19.gd, complements25.gd et film33.gd dans un dossier de sortie neuf.
