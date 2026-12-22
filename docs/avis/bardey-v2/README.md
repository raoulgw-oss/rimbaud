# Bardey au comptoir · port d’Aden

Les images de gauche sont celles du commit 859433f, main V13. Celles de droite montrent le costume assis sur le squelette V2. Les images proviennent de Godot 4.8 en rendu logiciel. Les gros plans de la plume sont recadrés autour du geste.

| Mode | Bureau et visage | Main et plume |
|---|---|---|
| Compatibilité 1280 × 720 | [Bureau](Bureau-GL.jpg) | [Trois angles](Plume-GL.jpg) |
| Forward+ 1280 × 720 | [Bureau](Bureau-VK.jpg) | [Trois angles](Plume-VK.jpg) |
| Compatibilité 2560 × 1440 | [Place du joueur et détail du registre](Bureau-HD.jpg) | [Gros plan](Bureau-HD.jpg) |

## Contrôles

Les 53 noms et liens de parenté correspondent au maître V2. Le costume est lié au squelette. La tête, la main et le porte-plume restent des groupes spécialisés. La comparaison de 300 poses relève la même empreinte des coordonnées de la plume et de la tête. L’écart maximal entre le point de plume calculé à partir de l’os du coude et celui du groupe rigide reste inférieur à 0,001 mm. Ce contrôle porte sur les transformations. Le contact des doigts est vérifié visuellement.

Deux vues rapprochées de la plume sur trois donnent des PNG identiques en Compatibilité à 720p. Sur la troisième, 0,077 % des pixels changent de plus de 10 niveaux sur un canal. Le changement de niveau de détail tient compte du zoom. La première passe avait fait monter le coût du bureau de 758 280 à 763 992 primitives. Après correction il tombe à 725 132. La vue rapprochée du buste pendant la proposition passe de 932 217 à 945 607, un surcoût local de 1,4 %.

## Poids en octets

| Élément | Avant | Après |
|---|---:|---:|
| GLB de Bardey | 8 740 724 | 9 000 500 |
| Scène importée | 10 319 184 | 9 533 123 |
| Export PC Linux des deux ports isolés | 104 664 520 | 103 879 880 |

## Mesure au bureau

Compatibilité, llvmpipe, 1280 × 720, synchronisation verticale désactivée. Un passage par version avec sept images de chauffe et 22 chronométrées par position. À 2,4 m, 1,99 → 2,11 i/s. À 4,6 m, 2,21 → 2,26 i/s. Ces écarts sont indicatifs, la variance du rendu logiciel est élevée. Les performances du Latitude restent à mesurer par Claude.

Pour reproduire les contrôles, copier hors du projet les fichiers .gd.txt en retirant .txt. Les lancer en mode débogage avec -s depuis la racine du jeu. Pour poses_bardey, ajouter --fixed-fps 30 avant -s et fournir après -- un préfixe et le chemin absolu du dossier des captures. Pour appuis_bureau, choisir le moteur headless.

## Contrôle du port

Deux exécutions isolées de `scripts/test/mesure_aden.gd` dans une copie du jeu d60f2a3, en Compatibilité à 1280 × 720. Le tableau distingue le test dans le bureau de celui du port, où la caméra ne vise pas Bardey.

| Version | Arrivée | Porte de Saïd | Marché | Primitives au marché |
|---|---:|---:|---:|---:|
| Avant, 859433f | 3,9 | 2,2 | 2,0 | 639 391 |
| Après, première passe | 3,1 | 1,9 | 1,6 | 639 397 |
| Après, seconde passe | 3,9 | 2,1 | 1,6 | 639 391 |

Les deux passages après conversion sont plus lents au marché. Le nombre de primitives y est pratiquement identique. Le gain du bureau ne se retrouve donc pas sur le parcours. À vérifier sur la machine de référence avant intégration. Les avertissements de fermeture CanvasItem et ObjectDB sont aussi présents avant la conversion.
