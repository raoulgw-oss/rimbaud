# Marché d’Aden · dromadaires et ombres

[Avant à gauche, après à droite, vue normale et zoom](Marche-zoom.jpg)

Godot 4.8, Compatibilité, Mesa llvmpipe, 1280 × 720, qualité détail, caméra `vue_marche`, témoin 29b17e2. Le couple animal et ombre suit la taille apparente. La transition entre 3 et 6,5 m équivalents à 45° préserve les gros plans. À distance, l’ombre utilise un niveau plus simple que le corps. Le modèle, les textures, le bât et le mouvement ne changent pas.

| Primitives visibles | Avant | Après |
|---|---:|---:|
| Ensemble de la vue fixe | 616 429 | 571 040 |
| Deux animaux avec leurs ombres | 208 778 | 163 389 |
| Ensemble au zoom de 10° | 458 659 | 458 659 |

Le coût d’un groupe correspond à la différence de primitives visibles en masquant uniquement ses maillages pendant deux images. Le marché garde 69 656 primitives de claies et 176 520 de passants proches. Les trieuses en intérieur ne contribuent pas à cette vue. Les totaux fixes excluent les autres passes du jeu et ne mesurent pas la fluidité. Au zoom les pixels RVB sont identiques. Dans la vue normale, 0,184 % des pixels varient de plus de 10 niveaux sur au moins un canal.

Le GLB reste à 1 800 048 octets. Les deux scripts concernés passent ensemble de 115 745 à 116 168 octets. Aucun ajout de texture ni de maillage.

## Deuxième passe · passants et ombres projetées

[Comparatif Compatibilité, témoin 72a3060 à gauche, essai à droite](Passants.jpg)

Godot 4.8, mode détail, 1280 × 720. Dans le marché, les passants emploient les niveaux de détail du même modèle. Le biais descend progressivement de 1 à 0,15 entre 3,5 et 6 m apparents. La focale et la résolution modulent ces distances. Aucune conversion de squelette dans ce lot.

Les ombres des dromadaires nécessitent une marge de projection de 6 m. Celle-ci peut maintenir le niveau maximal même quand l'animal est loin. Un profil commun suit les mêmes déformations que le corps. De près et au zoom, l'ombre reprend le maillage de l'animal. Deux seuils limitent les basculements. Le shader évite les calculs de pelage sur le sol.

| Cadrage fixe | Primitives visibles avant | Après | Appels avant et après |
|---|---:|---:|---:|
| Marché | 465 562 | 322 846 | 74 |
| Trois quarts | 404 620 | 271 962 | 48 |
| Profil proche | 343 656 | 238 466 | 40 |
| Zoom 10° sur passant et bât | 588 503 | 588 503 | 41 |
| Étal | 369 165 | 352 495 | 56 |

En masquant chaque groupe tour à tour sur la première vue, les deux ombres passent de 119 302 à 14 112 primitives. Les corps des dromadaires restent à 44 087. Les passants du marché hors ombres passent de 94 610 à 57 084. Sous Compatibilité, les JPEG du zoom sont identiques octet pour octet. Sur les vues larges, surveiller les contours des vêtements et les appuis au changement de distance.

Les trois fichiers de code passent de 124 626 à 125 015 octets. Le profil ajoute 71 914 octets, soit 196 929 octets en tout hors documentation. Le GLB reste intact.

[Comparatif Forward+ sur Vulkan logiciel](Forward.jpg)

Les trois cadrages communs aux deux séries Vulkan donnent les mêmes comptes de primitives que sous Compatibilité au marché, au zoom et à l’étal. Au zoom, le plus grand écart entre les JPEG décodés est de deux niveaux sur 255. Ce test ne mesure pas les performances sur GPU physique.

### Mesure dans le jeu complet

Copie isolée, même script `scripts/test/mesure_aden.gd` de la révision acffed8, Compatibilité, Mesa llvmpipe. Une passe par version.

| Repère | i/s avant | i/s après | Primitives avant → après |
|---|---:|---:|---:|
| Arrivée | 3,4 | 2,9 | 242 k → 242 k |
| Porte Saïd | 1,8 | 1,3 | 488 k → 494 k |
| Marché | 1,6 | 1,5 | 408 k → 303 k |
| Comptoir Saïd | 3,2 | 2,8 | 429 k → 429 k |
| Bureau Bardey | 3,7 | 1,8 | 402 k → 403 k |

Le parcours ne montre aucun gain de fluidité. La chute au bureau malgré une géométrie presque inchangée demande une contre-mesure. À la fermeture, Godot signale un CanvasItem et 76 puis 77 instances ObjectDB. La cible de 11 i/s doit être mesurée sur la machine de référence de Claude.

### Essai désactivé pour contre-mesure

Le jeu garde les réglages de 72a3060. Le [correctif expérimental](essai.patch.gz) permet de reproduire la variante dans une copie isolée de cette révision. Il contient le profil binaire et ses scripts. Depuis la racine de la copie, vérifier puis appliquer avant de relancer le même parcours.

```sh
gzip -dc docs/avis/marche-aden/essai.patch.gz | git apply --check
gzip -dc docs/avis/marche-aden/essai.patch.gz | git apply
```

Le [chronomètre complémentaire](chrono.gd.txt) se lance comme script externe Godot après copie sous extension .gd. Il rejoue les mêmes 24 instants de la foule après cinq images de chauffe.

Sur 24 instants identiques du marché, ordre A-B-B-A, témoin 0,95 et 2,19 i/s, variante 1,23 et 1,11 i/s. Primitives visibles moyennes 467372 → 352124. Deux passages par version ne suffisent pas à conclure sur le jeu complet.
