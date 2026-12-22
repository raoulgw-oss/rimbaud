# Marché d’Aden · visibilité et détail à distance

Le témoin est 9692c72. Sur les planches, la vue de gauche précède le réglage et celle de droite le reprend, au même instant et à la même focale. Les essais emploient Godot 4.8 et Mesa llvmpipe.

[Vue du marché, étal, rue et zoom](Souk-Un.jpg) · [Gros plans issus de captures 2560 × 1440](Souk-HD.jpg) · [Forward+](Souk-VK.jpg)

## Modèles et choix

- Les trois étals et les trois silhouettes proches gardent chacun leurs sommets, normales, tangentes, couleurs, UV et indices d’origine. Deux tables d’indices permettent à Godot de dessiner moins de triangles à distance. Le générateur vérifie les données après relecture. Les couleurs des tissus et les gestes sont propres aux instances.
- Les trois exemplaires des six claies gardent leur GLB commun. L’étal évalue la taille apparente au bord le plus proche. Le seuil dépend du zoom et de la définition. Le premier essai séparait les paniers en paires, avec 429 418 primitives au marché mais deux appels supplémentaires et 79 pixels modifiés de plus de dix niveaux au zoom. La version retenue donne zéro écart au zoom en Compatibilité.
- Le réglage des silhouettes utilise le même calcul de taille apparente que les personnages principaux. La transition de 20 à 21 m avec les silhouettes lointaines reste en place. Ces passants conservent leur animation par shader. Ils ne sont pas convertis au squelette V2.

| Fichiers du jeu | Avant, octets | Après, octets |
|---|---:|---:|
| Trois étals | 925 118 | 1 161 597 |
| Trois silhouettes proches | 1 285 964 | 1 590 037 |
| Script d’Aden | 115 200 | 115 678 |
| Claies | 1 504 732 | 1 504 732 |

Le surcoût de 541 030 octets correspond aux ressources sources et au script. Le poids de la mise à jour distribuée dépend de l’export.

## Vues fixes en Compatibilité

| 1280 × 720 | Primitives avant | Après | Appels avant et après |
|---|---:|---:|---:|
| Marché | 571 026 | 465 562 | 74 |
| Face aux paniers | 343 039 | 322 923 | 33 |
| Vue oblique | 432 681 | 369 165 | 56 |
| Rue | 544 378 | 419 944 | 79 |
| Zoom de 10° | 405 218 | 405 218 | 44 |

Sur huit vues, au plus 0,159 % des pixels changent de plus de dix niveaux sur un canal RVB. Le comptage de primitives visibles exclut les passes d’ombres et ne suffit pas pour conclure sur la fluidité.

## Reproduire

Les fichiers de contrôle portent un suffixe .txt pour rester hors du jeu. Les copier en .gd dans un répertoire de travail externe. Utiliser Godot 4.8 avec le projet ouvert via `--path` et le fichier via `-s`.

1. Sur 9692c72, lancer `compiler.gd` en mode headless avec le chemin absolu du dossier de sortie après `--`. Les six ressources obtenues réutilisent les attributs originaux sans réencodage. Les deux niveaux ne changent que les indices.
2. Avant puis après, lancer `souk.gd` avec `--fixed-fps 30 --disable-vsync` et après `--` un préfixe puis le chemin absolu du dossier de captures. Le suffixe VK sélectionne quatre vues en 720p. Au-dessus de 2000 pixels de large, deux angles proches sont sélectionnés.
3. Pour isoler le coût par groupe, lancer `groupes.gd` avec les mêmes paramètres. Un préfixe commençant par zeila sélectionne la plage. Les colonnes indiquent les primitives visibles, celles des ombres et le total. Les couches du groupe sont masquées trois images puis restaurées. Le cas de la plage seule diffère du jeu complet avec ses passagers.

## D’où vient le gain au marché ?

Le masquage par groupe confirme que les 170 486 triangles de Fibres et les 256 356 de MeshSouk (intérieur de Saïd) ne coûtent aucune primitive dans cette vue. Le réglage des fibres à 1,85 m reste en place. Ce comptage ne mesure ni la mémoire ni le temps de chargement.

| Groupe | Avant | Après | Économie |
|---|---:|---:|---:|
| Silhouettes proches | 176 520 | 101 472 | 75 048 |
| Jarres, tentures et rouleaux | 53 352 | 33 344 | 20 008 |
| Claies | 69 656 | 59 248 | 10 408 |
| Total économisé | | | 105 464 |

La prise de vue à 2560 × 1440 face aux paniers est identique pixel par pixel. Sur la vue oblique à cette résolution, 0,0115 % des pixels varient de plus de dix niveaux sur un canal.

## Diagnostic initial de Zeila

Le compteur final de `mesure_zeila.gd` est lu après `porte_gouverneur`. Il ne donne pas le nombre de primitives à l’arrivée. Dans la scène isolée au repère `arrivee_bateau`, à 1280 × 720 en mode détail, on compte 516 805 primitives visibles et 881 545 pour les ombres, soit 1 398 350 au total. La mer seule n’explique pas ce coût. Les ballots de débarquement représentent 40 586 primitives visibles et 121 758 pour les ombres, les récifs 43 232 et 86 464, l’étal 43 846 et 87 692. Aucune modification de Zeila dans ce lot.

À eux cinq, Abdi, Houmed, Indigo, la porteuse de jarre et le chamelier représentent 229 572 primitives visibles et 412 739 dans les ombres. Le premier essai à mener à Zeila consiste à simplifier la géométrie utilisée pour leurs ombres sans toucher aux visages proches. Il faut également distinguer la vue du capitaine en V de la vue de débarquement où il est masqué.

## Parcours en jeu

Copie isolée du jeu avec scripts de db44c54 et graphismes de 9692c72 avant le lot, puis mêmes fichiers avec les sept modifications. Chaque passage de `scripts/test/mesure_aden.gd` a été lancé seul, en Compatibilité, détail, 1280 × 720, sans synchronisation verticale. Un seul passage par version. Le dernier compteur, 403 733 primitives, correspond au bureau.

| Images/s sur llvmpipe | Avant | Après |
|---|---:|---:|
| Arrivée | 3,8 | 3,0 |
| Porte de Saïd | 2,0 | 1,3 |
| Marché | 1,1 | 1,3 |
| Comptoir de Saïd | 1,5 | 1,9 |
| Bureau de Bardey | 2,3 | 2,2 |

La baisse à l’arrivée et à la porte demande une contre-mesure. Ce résultat ne démontre pas une amélioration générale. La cible de 11 i/s au marché reste à vérifier sur la machine de Claude. Aucun essai sur le Latitude. Les deux exécutions signalent à la fermeture un CanvasItem et 76 instances ObjectDB non libérés. En Forward+, l’écart maximal au seuil de dix niveaux est de 0,1955 % sur quatre captures, zéro au zoom.

[Quatre positions sur le trajet vers les étals](Travelling.jpg). Le script avancer.gd compare 25 positions en 1280 × 720. Sur les vignettes ramenées à 640 × 360, au maximum 0,181 % des pixels varient de plus de dix niveaux sur un canal. Ce contrôle échantillonné ne remplace pas un essai continu.
