# Capitaine du sambouk · revue de la marche

Étude en copie isolée du jeu. Ces planches documentent le travail en cours sur #77. Le modèle reste à l’atelier. Les scènes jouables de la branche graphique ne changent pas.

## Vues en jeu

- [Compatibilité, 1280 × 720](essai13-jeu.jpg)
- [Forward+, 2560 × 1440](essai13VK-jeu.jpg)

Les planches réduites comparent la silhouette en place à gauche et l’essai 13 à droite. Pour chaque port, la première ligne correspond à la vue V. La seconde place la caméra à deux mètres devant le personnage. La silhouette historique montre aussi un dos sous cet angle. Le nouveau capitaine porte la sacoche à la hanche droite. Les visages, la futa et la bandoulière sont encore en travail. Les plans de la barre et du salut restent à faire.

## Contrôle du modèle

[Marche et visage](coupe13.jpg) · [Réductions rejetées](dos14.jpg) · [Comparaison des vêtements](mix16.jpg)

Le squelette MakeHuman V2 à 53 liaisons et la marche sont partagés. La veste, le turban, la futa et les accessoires sont construits sur les articulations du modèle. Les normales de la peau importée ont retrouvé leur orientation extérieure. La pose de tête conserve une partie du mouvement du cou. Le biseau arrière des semelles corrige une pénétration du talon de 11 mm sur sol plan.

| Variante | Triangles | Sommets | Octets du fichier |
|---|---:|---:|---:|
| Ancienne silhouette de Zeila | 2 408 | — | 50 552 |
| Essai 13, modèle détaillé avec niveau automatique | 32 126 | 18 119 | 513 956 |
| Essai 16, dos dédié à la marche | 4 180 | 2 493 | 72 689 |

Ces fichiers sont mesurés hors scripts, squelette partagé et compression du paquet. Les deux nouveaux fichiers cumulés pèsent 586 645 octets. Le modèle de dos exclut les traits du visage. Avant de l’activer, il faudra vérifier que la caméra ne le voit jamais de face, notamment pendant un demi-tour. Le mode de vue seul ne garantit pas cet angle.

La planche des vêtements présente, de haut en bas, le modèle détaillé, la réduction automatique à 4 014 triangles puis la coupe 16 avec les bandes tissées reconstruites. Sur 32 phases, la semelle la plus basse se situe entre 0 et 3 mm du sol pour la version détaillée, entre 0 et 4 mm pour la coupe 16, au millimètre près. Ce contrôle ne mesure ni le glissement horizontal ni la marche en pente.

## Mesures de la coupe 16

Godot 4.8 Compatibilité, Mesa llvmpipe à 1280 × 720, sans autre rendu simultané. Le test utilise une copie de db44c54 avec les graphismes de d54f84d. La silhouette historique continue de fournir le repère de marche et son ombre projetée à Aden. Le modèle de dos est un enfant de ce repère. La version expérimentale ne doit pas être activée telle quelle.

| scripts/test/mesure_aden.gd | Avant (i/s) | Après (i/s) |
|---|---:|---:|
| Arrivée | 3,7 | 3,2 |
| Porte de Saïd | 2,3 | 2,5 |
| Marché | 1,3 | 2,0 |
| Comptoir de Saïd | 3,1 | 3,3 |
| Bureau de Bardey | 3,5 | 3,8 |

Une passe par version. Au dernier point, 403 733 → 405 505 primitives. Les deux sorties signalent un CanvasItem et 76 instances ObjectDB non libérés. Les écarts sur cette machine ne permettent pas de conclure à un gain sur le Latitude.

### Test ciblé de la vue V

[Dernière image de chaque variante dans les deux ports](chrono16.jpg)

Caméra immobile et marche sur place, quatre images de chauffe puis huit chronométrées par série. Ordre A, B, B, A avec A pour la silhouette en place et B pour le modèle articulé. Le test alterne les affichages dans une scène commune chargée une seule fois. Il ne reproduit pas une traversée du port.

| Lieu | A, deux passages en i/s | B, deux passages en i/s | Primitives visibles A → B | Appels visibles A → B |
|---|---|---|---:|---:|
| Marché d’Aden | 2,49 et 2,67 | 1,92 et 2,52 | 388 648 → 390 420 | 80 → 80 |
| Devant Abdi | 1,61 et 1,60 | 1,80 et 1,53 | 193 536 → 195 308 | 59 → 56 |

**Décision graphique proposée** — conserver la silhouette en place pendant les essais. La tenue est plus lisible et réagit à la lumière. La tête paraît plus petite dans le cadre de jeu. Le rythme à Aden baisse sur l’ensemble des deux passages. Les mesures de Zeila sont trop variables pour promettre un gain. Le test de la coupe 16 reste limité au mode Compatibilité. Revoir d’abord le coût de la déformation du corps en vue V, les appuis à l’arrêt et les transitions de caméra.
