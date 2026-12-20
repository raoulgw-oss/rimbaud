# Échoppes · commande 46

Références de travail après « La vérité des escales » de BASES.md et la charte de la demande 47. Les vues anciennes guident les matières et les proportions. Elles ne décrivent pas l’intérieur exact d’une boutique.

- [Bazar principal du Crater](https://commons.wikimedia.org/wiki/File:Aden_Crater_main_bazaar.jpg), Aden. Étal couvert, façade et ouvertures. Repère architectural, date distincte de la scène.
- [Zeila au XIXe siècle](https://commons.wikimedia.org/wiki/File:19_century_Zeila.jpg), et Burton, First Footsteps in East Africa (1856), chap. I–II. Rivage bas, commerce caravanier.
- [Tadjourah en 1887](https://commons.wikimedia.org/wiki/File:Tadjoura_in_1887.jpg). Rapport entre habitat et baie.
- Marchands d’après les portraits d’échoppe du jeu. Cadre 352 × 440 ancré au bas au centre (176,440). Repos, salut, offre, accord, refus et départ. Décors selon les plans et les ancrages du ticket. Les marchandises du jeu restent en place.

## Essais Godot 4.8

| Escale | Vue gauche | Milieu | Vue droite | Compteur instantané gauche / droite / milieu |
|---|---|---|---|---|
| Aden | [Proposition](aden-gauche.jpg) | [Repos](aden.jpg) | [Accord](aden-droite.jpg) | 7 / 9 / 9 i/s |
| Zeila | [Proposition](zeila-gauche.jpg) | [Repos](zeila.jpg) | [Accord](zeila-droite.jpg) | 9 / 10 / 8 i/s |
| Tadjourah | [Proposition](tadjourah-gauche.jpg) | [Repos](tadjourah.jpg) | [Accord](tadjourah-droite.jpg) | 8 / 7 / 7 i/s |

Copie de b49d006 avec les images de #47. Les trois échoppes ont chargé les cinq plans et les six poses. Déplacement réel du pointeur dans la fenêtre et sélection de la pose pour chaque capture. La mesure de session est descendue à 7 i/s sur le rendu logiciel Mesa llvmpipe 1280 × 720. Aucun résultat matériel sur Latitude. L’essai des achats essai_etal.gd utilise séparément un pas fixe. Le jeu signale des ressources à la fermeture.

## À l’intégration

- Conserver les marchandises d’origine. Pour Tadjourah, prendre le calage de cette branche qui reprend les zones de #42 en y ajoutant les plans. Le prototype suppose les ressources de #42 sur la branche de Claude.
- Trois plans 1280 × 720 et deux bandes, en plus de la marchandise et du marchand. Le fond historique est encore dessiné sous les cinq plans par etal.gd. Aux extrêmes une bande de l’ancien décor apparaît. Quand les plans existent, ignorer le fond de secours et élargir les plans bord à bord en conservant le centrage, avec une marge de 38 px par côté et un débord vertical correspondant. Garder les rectangles de clic et le marchand à leur taille actuelle. Recontrôler le coût de remplissage et les bords sur le Latitude.
- Les portraits des échoppes d’origine et des textures de gestes créées par génération d’images sont projetés sur des volumes de buste dans Blender. La tête s’incline pour le salut et le départ. Ce sont des poses fixes pour une caméra de face. Les mains sont détaillées dans les textures des poses. Ne pas employer ces modèles pour les vues de dos.
