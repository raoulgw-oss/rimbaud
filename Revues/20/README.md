# Essai 20 · Détail pendant la marche

[Planche des deux gabarits](Distances.png) · [Compatibilité](gl_compatibility.csv) · [Forward+](forward_plus.csv)

L’essai 17 utilisait une pose fixe. Ce contrôle reprend la marche du 19 à 24 phases par cycle sous Godot 4.8 logiciel, en perspective 1280 × 720, champ vertical de 45°. Les deux gabarits parcourent cinq plans, soit 480 mesures en comptant les deux moteurs.

- À 2,5 m, les 145 682 triangles restent présents à toutes les phases. Les 16 comparaisons de captures avec le plein détail, quatre phases par gabarit et par moteur, sont identiques au pixel près.
- En alternant à chaque image entre 3,44 et 3,51 m, le nombre de triangles demeure à 136 454 sur les quatre cycles. Aucun va-et-vient entre deux niveaux au seuil étudié.
- En reculant vers 12 m puis en revenant au premier plan, le nombre de triangles évolue dans le sens attendu. À 12 m il se maintient à 22 333, soit 84,7 % de moins que le plein détail. Six appels de dessin à toutes les mesures.

Le réglage du 17 est conservé. Les transitions restent discrètes par niveaux et peuvent être perceptibles à d’autres angles. Les nombres de triangles ne mesurent ni le coût en mémoire ni le temps d’image sur Latitude. Aucun changement du maillage, des matières ou de la marche.

Exécuter mouvement20.gd avec DEST vers un dossier distinct pour chaque moteur, puis controle20.py avec les deux dossiers et le répertoire de sortie.
