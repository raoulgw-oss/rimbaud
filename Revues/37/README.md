# 37 · Le genou suit la direction de la bottine

[Comparatif au quart de la vitesse environ](Genou.mp4) · [Planche](Axe.jpg) · [Forward+](AxeForward.jpg) · [Parcours](Essai37.mp4) · [Planche générale](Planche.jpg)

Le 36 garde la semelle au sol dans le pivot. En vue arrière, le genou se déporte encore vers l’extérieur du pied porteur, ce qui accentue l’angle entre la bottine et le mollet. Le repère visuel est un changement de direction en petits pas, genou fléchi au-dessus de l’avant-pied. Le 37 mesure le déport latéral par rapport au pied et ajuste la direction de flexion de la jambe. La correction entre et sort progressivement sur 1,15 transfert. Le bassin conserve le mouvement du 36.

## Appréciation d’atelier

- **Alignement du genou, 9/10.** À 3,17 s de face sur le mince, le pantalon tire moins vers l’extérieur au-dessus de la bottine posée. L’effet est discret sur le fort. Au ralenti de dos, le genou revient plus doucement vers l’axe du pied. La flexion maximale varie de moins de 0,05°.
- **Pivot et appuis, 9/10.** Les semelles restent stables. Un pied masque encore l’autre dans certaines projections de trois quarts. Le contrôle dans l’espace permet de distinguer ce recouvrement d’un glissement.
- **Raccord cuir et tissu, 8,8/10.** La tige garde sa forme pendant le transfert. Le dessin des plis reste fixe quand le pied se fléchit. Le bord supérieur du cuir paraît encore raide en gros plan.

## Comparaisons

Le [banc de variantes](variantes.csv) enregistre à 100 Hz les positions du genou et de la cheville dans le repère du pied, sur les deux gabarits. Le déport est leur écart latéral. L’angle d’axe est mesuré dans le plan frontal du pied. La torsion est la rotation résiduelle du tibia après redressement. Les vitesses et accélérations proviennent de différences finies sur les valeurs du déport arrondies au millième de millimètre. Ce sont des mesures sur os simulés.

| Maximum en pivot, six caps | 36 | 37 |
|---|---:|---:|
| Déport latéral | 23,01 mm | 17,59 mm |
| Inclinaison de l’axe genou-cheville | 3,26° | 2,50° |
| Vitesse latérale | 168,7 mm/s | 124,3 mm/s |
| Accélération latérale | 6 160 mm/s² | 6 160 mm/s² |
| Torsion | 1,875° | 1,854° |
| Flexion | 16,94° | 16,99° |

[Résultats par gabarit et par cap](caps.csv). Sur le mince à +45°, le pic de vitesse latérale passe de 119,5 à 89,7 mm/s. Les ouvertures fixes changent aussi la marche. La série D ne réduit pas le pic de vitesse. E laisse le genou rentrer trop loin. F augmente le pic d’accélération. G réduit la vitesse avec un léger surcroît d’accélération. H5 dépasse le seuil d’appui du banc à 0,001003 mm, écart d’ordre numérique. I5 limite le déport des deux côtés et conserve le pic d’accélération du témoin. Les 6 480 observations de marche du banc coïncident avec le 36.

## Contrôles de non-régression

- [Entrée et sortie](raccord.csv) sur quatre volumes et seize caps, depuis le repos puis après 1,84 m de marche. Les positions des 53 os aux deux extrémités du pivot correspondent au témoin. Écart de position du pied inférieur à 0,00075 mm sur les 9 104 poses.
- [Semelles](appuis31.txt) suivies toutes les 4 ms pendant 36 transferts, dérive maximale de 0,000841 mm. Le [parcours de marche](appuis19.txt) reste sous 0,001 mm. [Commandes au clavier](clavier32.txt) rejouées sur les diagonales, écart maximal de position des os de 0,000638 mm par rapport à la trajectoire directe. Les colonnes de bassin et de tête du banc de virages coïncident avec le 36.
- [Cuir et tissu](transferts.csv) à 120 Hz, 7 960 mesures, minimum de 0,632 mm. Sur 605 poses avec deux gabarits et deux côtés, les [mains](mains.csv) restent à 5,07 mm ou plus de la tunique et le [pantalon](ourlet.csv) à 2,09 mm ou plus. Les minima sont arrondis.
- [Comparaison des 420 images natives](zones.csv) du premier parcours. Les 272 images de marche et 28 de repos sont identiques au 36. Les 120 images modifiées correspondent au pivot.

Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Comparaisons en Compatibilité et Forward+, vidéos en Compatibilité. Aucun changement de maillage, de matériau ou d’indices de distance. Performance sur Latitude non mesurée.

## Reproduction dans Vision15

Exécuter variantes37.py avec le répertoire jeu du 36 (e061f1a) puis un dossier de travail neuf. Chaque sous-dossier contient la copie autonome des scripts, y compris les tests de chemin du générique. Lancer chaque cheville28.gd généré avec DEST réglé sur son sous-dossier. bilan37.py reçoit la racine des variantes et la destination. axe37.gd contrôle directement la version active. Passer le chemin absolu de p10 à raccord37.gd.

Pour les deux moteurs, donner les chemins absolus de p10 et i5 à vues37.gd. Enregistrer les captures dans images et forward. Donner les mêmes arguments à compare37.gd avec mouvement comme destination. Exécuter planche37.py avec le dossier parent et la destination. Pour global33.py reprendre film19.gd et complements25.gd avec --tout puis film33.gd et passer les trois dossiers, la destination et 37.

Pour les distances, exécuter transferts28.gd avec les sous-dossiers 25 et 26. Dans 26, utiliser Bas.poses pour les deux fichiers de poses du banc surfaces22.cpp avec 1 990 images. Pour la tunique, exécuter stress35.gd avec contacts22.gd ou pan35.gd puis actuel et mesurer 605 images par série.

Les 870 relevés filmés correspondent au 36. Les deux gabarits réunis passent de 291 532 à 44 726 triangles au recul de la caméra dans le banc complémentaire. Les deux [films](encodage.txt) sont encodés en H.264 à 25 images par seconde.
