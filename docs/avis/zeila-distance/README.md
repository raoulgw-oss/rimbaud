# Zeila · personnages à distance

Les modèles témoins viennent de e684b0b. Les comparaisons sur Godot 4.8 emploient les mêmes cadrages et le même éclairage, à gauche avant et à droite après.

[Compatibilité](z2-comparaison.jpg) · [Forward+](z2VK-comparaison.jpg) · [Vues proches en 2560 × 1440](z2HD-comparaison.jpg)

## Choix du lot

Les habitants passent par `Personnage.figurant`. Les noms, positions, orientations, matériaux, limites de visibilité et repères restent locaux à Zeila. Cette mutualisation concerne la création des instances. Les douze personnages optimisés gardent leur pose d’origine. Le remplacement par le squelette mobile V2 constitue une étape distincte.

Les nouveaux niveaux de détail réutilisent les sommets du modèle d’origine. Le générateur contrôle après sauvegarde que toutes les données de la surface initiale restent identiques, y compris les normales et les coordonnées des portraits. Une ou deux tables d’indices plus courtes servent aux silhouettes à distance. Godot choisit la géométrie en fonction de la taille projetée, y compris pour les ombres. Aucun modèle ni texture de visage supplémentaire à charger.

Un premier essai sur dix-sept ressources, dont les récifs et le mobilier, ramenait la charge de la plage à 627 853 primitives. Il coûtait 2 358 085 octets supplémentaires. Les erreurs géométriques estimées pour certains objets dépassaient largement celles des personnages. Le lot retient seulement les douze silhouettes adultes et borne l’erreur estimée par le générateur. Les douze ressources passent de 6 094 413 à 6 838 899 octets (+744 486). Ce coût exclut les scripts et les captures de documentation.

## Contrôles reproductibles

Copier les scripts de contrôle en dehors du jeu avec l’extension .gd. Depuis une copie témoin de e684b0b, exécuter compilerZ.gd en mode headless avec le chemin absolu du répertoire de sortie préexistant après `--`. Pour explorerZ.gd utiliser `--fixed-fps 30 --disable-vsync`, puis après `--` le préfixe des vues, le dossier des captures et celui des douze ressources compilées. Le préfixe terminé par VK sélectionne les vues 0, 1, 4 et 7. Les vues 4 et 6 servent à 2560 × 1440. Caméra et temps figés, le test échange les maillages à l’intérieur de la même scène.

Le banc du jeu complet utilise le script de Claude `scripts/test/mesure_zeila.gd`. Son compteur de fin se rapporte à la porte du gouverneur. Le banc de vues fixes isole le port, hors interface du jeu, et sépare la géométrie visible des ombres. Les chiffres des deux bancs ne sont donc pas directement comparables.

## Résultats fixes

| Repère en Compatibilité à 1280 × 720 | Visibles avant → après | Ombres avant → après | Total avant → après |
|---|---:|---:|---:|
| Plage | 516 805 → 313 419 | 881 545 → 515 381 | 1 398 350 → 828 800 |
| Porte d’Abdi | 191 128 → 191 128 | 863 686 → 863 686 | 1 054 814 → 1 054 814 |
| Caravansérail | 246 418 → 215 596 | 528 650 → 467 006 | 775 068 → 682 602 |
| Porte du gouverneur | 244 252 → 122 854 | 490 656 → 338 436 | 734 908 → 461 290 |
| Comptoir d’Abdi | 145 356 → 145 356 | 696 068 → 696 068 | 841 424 → 841 424 |

Les huit cadrages donnent au maximum 0,0247 % de pixels variant de plus de dix niveaux sur un canal. Les captures au comptoir et au zoom de 10° sont identiques pixel par pixel en Compatibilité et Forward+. La plage passe de 1 400 035 à 830 485 primitives en Forward+. À 2560 × 1440 en Compatibilité, le gros plan d’Abdi est identique. La vue oblique de la porteuse de jarre varie sur 0,0041 % des pixels au même seuil.

Les bénéfices sont surtout visibles dans les compteurs des vues longues. L’entrée chez Abdi reste coûteuse, en particulier pour les ombres. Aucun gain de fluidité ne peut être déduit du seul nombre de triangles. Le contrôle des positions fixes ne valide pas à lui seul les changements de niveau pendant la marche.

## Contrôle dans le jeu

Copie isolée des scripts de Claude db44c54 avec les graphismes e684b0b, puis le lot ci-dessus. Godot 4.8, Compatibilité, 1280 × 720, Mesa llvmpipe. Une passe par état.

| Scène | Avant (i/s) | Après (i/s) |
|---|---:|---:|
| Plage de Zeila | 1,5 | 1,8 |
| Porte d’Abdi | 1,3 | 1,5 |
| Caravansérail | 1,9 | 1,6 |
| Gouverneur | 1,8 | 1,6 |
| Aden, arrivée | 3,7 | 2,9 |
| Aden, Saïd | 1,9 | 2,7 |
| Aden, marché | 1,7 | 1,1 |

Au dernier point, 880 471 → 592 579 primitives pour 224 objets et 71 appels dans les deux cas. Même variation importante à Aden où la scène reste inchangée. Le gain géométrique est mesuré, le gain global en images/s reste à vérifier avant intégration. Les deux exécutions signalent en sortie un CanvasItem, 77 instances ObjectDB et un RID de scène non libérés.
