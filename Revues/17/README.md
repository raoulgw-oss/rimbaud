# Essai 17 · Stabilité du niveau de détail

[Retour au plan rapproché](Retour.png) · [Avant](avant17.csv) · [Après](apres17.csv) · [Forward+](vk17.csv)

Les bascules de niveau de détail étaient sensibles aux très petits déplacements. Après un plan lointain, passer en caméra orthographique gardait le réglage de la vue précédente. Le générique conserve désormais la distance de référence dans une marge de 2 % plafonnée à 18 cm équivalents. Le réglage compense la petite variation de distance vue par le moteur. Un changement brusque de point de vue réinitialise le calcul.

Sur chacun des deux gabarits, à phase fixe de 0,81 s, en 1280 × 720 sous Godot 4.8 logiciel, six appels de dessin.

- Caméra alternant entre 3,44 et 3,51 m en 20 images. Le nombre de triangles alternait 19 fois entre 136 454 et 107 484. Il reste à 136 454 dans les deux moteurs. Ce contrôle porte sur le seuil testé et ne prouve pas la disparition de tout saut visuel.
- Recul de 2,5 à 7 m puis retour par pas de 15 cm. Le nombre de triangles évolue dans le bon sens à chaque mesure. À 7 m, 32 448 triangles. À 20 m, 21 295. Zoom de 45 à 15 degrés à 7 m, retour à 145 682 triangles.
- Passage de 20 m au cadrage orthographique de 2,2 m. Le modèle retrouve ses 145 682 triangles au lieu de 55 330. Les captures en perspective à 2,5 m sont identiques au pixel près entre les deux versions en Compatibilité.

Aucun changement du maillage de 6 852 468 octets, des matières ou de l’animation. Le nombre de triangles peut différer légèrement selon le sens du travelling. Le coût sur Latitude reste à mesurer. Reproduction avec travelling17.gd, variable DEST vers un dossier existant, puis planche17.py avec les trois dossiers de captures et la destination PNG.
