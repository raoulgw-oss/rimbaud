# Rimbaud · fluidité en Compatibilité · #83

Comparaison avec la V2 allégée f8b9578 sur les mêmes scènes. Seul Rimbaud change. Les autres habitants, les textures, le squelette, les mains V2, les seuils de visibilité du port et le mode Forward+ restent inchangés.

Godot sélectionne les niveaux de détail déjà inclus dans les maillages. Le réglage dépend de la profondeur dans l’axe de la caméra, du champ vertical et de la hauteur d’image. À 720p et 45°, il garde le réglage initial jusqu’à 3 m et évolue progressivement entre 3 et 5 m. Le zoom rétablit les détails selon la taille à l’écran. Le coefficient est continu, les niveaux de maillage restent discrets.

## Banc de dix Rimbaud animés

Godot 4.8, Compatibilité, llvmpipe logiciel, 1 280 × 720, sans décor. Dix images de chauffe puis trente mesurées à chaque passage. Compteur de primitives visibles à la neuvième image. Les 510 appels de dessin restent constants.

| Ordre | Version | Durée de 30 images | i/s | Primitives |
|---|---|---:|---:|---:|
| 1 | V2 allégée | 15,391 s | 1,95 | 574 420 |
| 2 | Optimisée | 11,513 s | 2,61 | 361 830 |
| 3 | Optimisée | 9,665 s | 3,10 | 361 412 |
| 4 | V2 allégée | 18,877 s | 1,59 | 574 420 |

Sur 60 images par version, 1,75 → 2,83 i/s (+61,8 %). Le résultat concerne cette charge isolée. Il ne prédit pas la fluidité du Latitude, du marché d’Aden ni de Zeila. Les objectifs de #83 restent à vérifier dans le jeu intégré.

## Contrôles

Le contrôle sur 133 poses conserve le raccord et les bornes d’appui de la V2. Le test du départ, de la tenue des balances et du passage à bord termine les 589 images sans échec.

[Quai, mains, balances, Zeila](proche.jpg) · [5 m, 6 m, zoom à 6 m](distances.jpg). Les comparaisons portent sur les PNG originaux. Les planches de présentation sont réduites.

- Sept vues rapprochées en 720p. Six images entièrement identiques. Au quai, les seuls pixels différents se trouvent dans le fond, x 1032–1064 et y 193–279. Les pixels de Rimbaud sont inchangés.
- 43 vues du personnage en marche entre 2 et 7 m, retour et zoom. À 5 m, 52 756 → 24 118 primitives. Les niveaux de détail produisent des écarts fins à distance, dont 1 256 pixels dépassant 10 niveaux RVB sur le recadrage 640 × 720 à 5 m. À 6 m, 47 316 → 20 522, puis au zoom de 18°, 89 258 dans les deux versions et PNG identiques. Le test par pas de 25 cm ne garantit pas une transition imperceptible dans tous les mouvements.
- Scripts joints à copier hors du jeu en retirant .txt. Reprendre les commandes du [pilote](../pilote-v2/README.md) en mode gl_compatibility, sans cadence fixe pour banc.gd, avec --fixed-fps 30 pour plans.gd et zoom.gd. Passer un préfixe et un répertoire existant après --.
