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
