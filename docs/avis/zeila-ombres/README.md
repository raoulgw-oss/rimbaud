# Zeila · ombres des habitants et du quartier

[Avant à gauche, essai à droite](Zeila-ombres.jpg)

Essai Godot 4.8, mode Compatibilité, détail, Mesa llvmpipe, 1280 × 720. Au lieu de quatre cascades jusqu’à 67 m, la lumière directionnelle emploie une seule carte orthographique sur 29 m. Les bâtiments, les barques et les personnages proches conservent une ombre dynamique. La portée plus courte peut éclaircir le lointain et la résolution change près des pieds. Contrôler en marchant devant la porte et à la limite de la portée avant de retenir ce réglage.

Les quatorze figurants fixes gardent leurs matériaux et maillages visibles. Chaque ombre utilise une instance réservée au soleil et les mêmes données de géométrie. Le choix du niveau éloigné est indépendant du zoom de la silhouette visible. Cette méthode suppose un objet opaque sans mouvement de sommets dans le shader. Les voyageurs animés restent sur leur propre système.

## Mesures isolées

| Point de vue | Primitives visibles avant et après | Ombres initiales | Une carte 21 m | Deux cartes 42 m et silhouettes | Une carte 29 m et silhouettes |
|---|---:|---:|---:|---:|---:|
| Plage | 313 419 | 515 381 | 142 394 | 315 970 | 142 394 |
| Chez Abdi, porte | 191 128 | 863 686 | 274 944 | 389 806 | 197 214 |
| Caravansérail | 215 596 | 467 006 | 216 676 | 285 586 | 171 580 |
| Gouverneur | 122 854 | 338 436 | 137 156 | 194 742 | 120 432 |
| Comptoir d’Abdi | 145 356 | 696 068 | 237 966 | 380 742 | 192 592 |

Ces captures de scène isolée comparent les réglages sur les mêmes repères. Le nombre de primitives visibles est stable, le rendu des ombres change. Les valeurs du parcours complet incluent d’autres objets. Les trois scripts totalisent 15 238 octets contre 14 468 auparavant (+770). Aucune texture ou ressource 3D supplémentaire.

## Parcours dans le jeu

Godot 4.8, Compatibilité, 1280 × 720, Mesa llvmpipe, copie isolée. Le témoin local précède le changement de script de mesure. Le relevé après utilise le parcours de Claude acffed8. Une passe dans chaque cas, à confirmer sur la même révision du jeu.

| Repère | Avant (i/s) | Après (i/s) | Primitives après |
|---|---:|---:|---:|
| Arrivée | 1,8 | 2,4 | 455 k |
| Porte d’Abdi | 1,5 | 2,5 | 394 k |
| Caravansérail | 1,6 | 2,2 | 350 k |
| Gouverneur | 1,6 | 2,0 | 323 k |

Au dernier repère, 592 579 → 323 117 primitives et 71 → 48 appels. Les mêmes alertes de libération persistent à la fermeture (CanvasItem, 77 ObjectDB et RID de scène). La cible de 9 i/s reste hors de portée sur ce rendu logiciel. Forward+ et le Latitude restent à vérifier.

## Contrôle complémentaire Forward+

[Comparatif à cadrage fixe, témoin à gauche et nouveau réglage à droite](Forward.jpg)

Godot 4.8, Vulkan logiciel llvmpipe, 1280 × 720. Sur les 14 habitants concernés, seul le maillage projeté est allégé. Le nombre de primitives visibles reste identique dans chacune des trois paires. La netteté des ombres change, notamment près des pieds.

| Vue | Visibles | Ombres avant | Ombres après |
|---|---:|---:|---:|
| Caravansérail | 229 158 | 480 742 | 178 448 |
| Arrivée | 315 104 | 515 381 | 142 394 |
| Abdi au zoom | 145 356 | 307 088 | 108 774 |

Ces captures vérifient le rendu fixe. La transition en marche et les performances sur carte physique restent à contrôler.
