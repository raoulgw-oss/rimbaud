# Marche · essai 03 · inclinaison du buste

[Planche](Buste.jpg) · [Cycle de profil](Marche.mp4) · [Mesures](buste.csv) · [Appuis](appuis.txt)

Témoin 968fb87. Même tenue, caméra orthographique, éclairage, phase et résolution de 336 × 560 par vue. Référence qualitative pour les phases de marche adulte — Perry et Burnfield, *Gait Analysis*, 2e édition, 2010. Le réglage angulaire est un choix visuel.

Le buste paraissait en retrait malgré une faible inclinaison vers l’avant. Dans Essais/Vision15/jeu/pas.gd, la colonne s’incline à partir de spine_01 selon la phase et l’intensité du pas. Le cou compense la rotation, les bras en compensent la moitié. Les pivots seuls et le repos restent hors du réglage.

## Résultats

- Buste. Angle sagittal entre la verticale et l’axe des milieux des hanches et des épaules. Moyenne de 0,85° à 3,44° en avant sur le cycle de 0,54 à 1,62 s, borne finale exclue. Les deux gabarits ont la même ossature. La posture paraît moins en retrait, mais la variation reste faible, de 3,22° à 3,67°.
- Tête. Écart maximal de tangage de 0,001° sur les valeurs arrondies. Les yeux ne sont pas mesurés.
- Bras. Opposition conservée aux contacts. À 0,54 puis 1,08 s, le poignet droit du mince se trouve à +149 puis −85 mm pour un pied droit à −230 puis +230 mm. Les bras restent raides par moments.
- Jambes. Les 1 806 lignes du contrôle de flexion et les résultats des six parcours sur trois corpulences sont identiques au témoin. Dérive maximale de 0,000989 mm sur semelles rigides. Le mouvement vertical du bassin reste perceptible. Déformation du tissu et contact réel sur le quai non vérifiés.

## Reproduction

Suivre les commandes du journal avec Godot 4.8 stable 6b1d9928d. Utiliser buste.gd et genou.gd en mode sans affichage. Pour la vidéo, remplacer vues.gd par cycle.gd avec un dossier DEST distinct pour chaque version. 27 poses à 25 images/s répétées six fois en Compatibilité. La caméra suit le personnage. Le montage montre le régime établi uniquement. Les 16 vues fixes par moteur sous Mesa llvmpipe donnent les mêmes coordonnées Z arrondies en Compatibilité et Forward+. La cadence vidéo ne mesure pas les performances du jeu.

GLB inchangé, 6 852 468 octets, 147 858 triangles indexés, une matière source selon la revue 01. Aucun actif importé. Blender et MPFB non utilisés. Latitude, temps d’image et appels de dessin non mesurés.
