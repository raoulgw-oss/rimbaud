# 25 · S’arrêter sur le pied qui vient de se poser

[Film du générique](Essai25.mp4) · [Planche du parcours](Planche.jpg) · [Freinage avant et après](Direction.jpg)

Auparavant, relâcher la touche juste après le contact du talon engageait un pas de 46 cm de plus. Sur la planche avant et après, le personnage reçoit la même commande à 0,45 m/s, 8 % du pas après le troisième contact. À une seconde, il peut maintenant commencer à se tourner. Le témoin avance encore. La caméra, les deux corpulences, la tenue et les instants sont identiques.

## Décision

Tant que la pointe arrière est encore en appui, le pied arrière peut rejoindre le pied avant. Le raccord conserve la position et la vitesse initiales, puis ralentit jusqu’à l’arrêt. La pose de rassemblement prend progressivement le relais. Après 12 % du pas, le pied lancé termine son pas comme auparavant. Cette limite reste perceptible si deux commandes très proches tombent de part et d’autre du seuil. Le pivot 08 est inchangé.

| Fin du raccord | Vitesse verticale maximale de tête | Variation maximale sur 5 ms |
| --- | ---: | ---: |
| Témoin 24 | 296,4 mm/s | 32,2 mm/s |
| 26 % | 220,3 mm/s | 54,9 mm/s |
| **34 % retenus** | **229,1 mm/s** | **31,7 mm/s** |
| 44 % | 243,2 mm/s | 31,8 mm/s |
| 55 % | 256,2 mm/s | 32,0 mm/s |

À 26 %, la tête change de vitesse trop brusquement. Allonger le raccord au-delà de 34 % augmente le pic de vitesse sans améliorer la régularité. Ces maxima portent sur les 72 arrêts concernés parmi 120 essais par réglage. Les vitesses sont celles de l’os de tête, mesurées toutes les 5 ms. [Variantes](variantes.csv) · [Témoin](avant.csv) · [Retenu](apres.csv)

## Vérifications

- **Commande** — 46 cm économisés dans les 72 cas concernés. Sur l’exemple de la planche, 19,32 cm et 0,945 s jusqu’à l’arrêt contre 65,32 cm et 1,965 s. Les 48 autres cas gardent leur distance et leur délai. Les [192 arrêts à quatre fréquences](cadences25.txt) utilisent les mêmes instants de commande à 30, 60, 120 et 144 Hz.
- **Appuis** — Aucun recul détecté. Sur les 72 cas, dérive du pied d’appui inférieure à 0,001 mm, en appliquant la transformation rigide du pied aux sommets bas des semelles. Ce test ne mesure pas les déformations souples.
- **Pose et mains** — [76 320 comparaisons d’os](raccord25.txt) à l’instant de la commande sur trois corpulences. Écart de position nul à la précision enregistrée. [6 480 mesures](resultats.csv) pour le réglage final sur les surfaces des mains et de la tunique en pleine définition, sans contact détecté. Plus petit écart de 5,10 mm. Aucune modification du visage, de la tenue, des mains ou des maillages.
- **Marche et pivot** — Les 420 positions et caps du parcours 19 sont conservés. Les contrôles des huit directions, des allures, des pas courts et des changements de cap passent. Les tests utilisent des commandes simulées dans Godot 4.8 stable. Rendu logiciel sous Xvfb, sans mesure sur Latitude.

## Reproduction dans la copie de rendu

Dans Essais/Vision15, lancer frein25.gd via Godot avec DEST défini pour chaque série. Utiliser le commit 11c4459 comme témoin puis faire varier la fin de raccord dans foulee.gd. bilan25.py reçoit le CSV de sortie puis les dossiers dans l’ordre du tableau. Les tests raccord25.gd et cadences25.gd s’exécutent sans affichage. direction25.gd accepte --vues ou --contacts après le séparateur --. Pour la comparaison fixe, planche25.py reçoit le dossier témoin, le dossier retenu et le chemin JPEG.

Rendre film19.gd et complements25.gd avec -- --tout dans deux dossiers DEST distincts. Pour une vérification rapide des trois plans supplémentaires, utiliser -- --extraits. montage25.py reçoit les deux dossiers de captures, le dossier de sortie et le numéro de version. Les temps de la planche désignent le début d’affichage de chaque image. Les CSV indiquent le temps simulé en fin de trame.

## Film et niveaux de détail

Le [MP4](Essai25.mp4) de 30,80 s a été décodé intégralement après montage. Les deux gabarits suivent le parcours de référence, puis deux commandes de 100 ms à partir de 16,80 s et une approche lente à 19 s. La commande de virage arrive à 22,16 s. La caméra recule à 24,80 s et revient au portrait. [Encodage](encodage.txt) · [Parcours](parcours.csv) · [Plans supplémentaires](complements.csv)

Pour les deux gabarits réunis, la scène affiche 291 364 triangles à 2,50 m de profondeur, 43 742 à 12 m, puis 291 364 au retour à 2,50 m. Douze appels de dessin dans les trois cas. Une fois les jambes hors cadre sur le portrait, le compteur passe à dix appels. Il s’agit des primitives visibles rapportées par le moteur.

Les 39 [extraits en Compatibilité](extraits.csv) et [en Forward+](forward.csv) ont les mêmes compteurs. Sauter des images pour produire les extraits change le nombre de triangles aux images 640 et 720 par rapport à la prise continue. Pour cette raison, le plan de distance a été rejoué en entier en Forward+ en isolant le plan detail de complements25.gd avec départ à 620. Les [150 relevés continus](continu.csv) correspondent exactement aux 150 dernières lignes de complements.csv. Ce contrôle ne prouve pas que les pixels sont identiques.
