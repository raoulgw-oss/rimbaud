# Modèle de construction des vues 3D

Décision de Gwendal (22/12/2026, 21 h 24) : prendre le meilleur d'Aden et de Zeila pour en tirer **un seul modèle**, appliqué à toutes les vues 3D. Si la méthode change, on la change **une fois**, et tous les ports suivent.

Mesures : F10 sur le Latitude de Gwendal (NVA8, OpenGL 3, mode compatible), version 0.14.7.

## Ce qui coûte aujourd'hui

| | Aden (quai, 103 ms) | Zeila (rue, 142 ms) |
|---|---|---|
| Ombres du soleil | **coupées**, peintes dans les matières : 0 ms | **calculées à chaque image** : **69 ms** (190 000 triangles redessinés) |
| Matières | **très chargées** : matières unies = **−49 ms** | simples : −10 ms |
| Brume | −14 ms | ≈ 0 |
| Eau, ciel, lampes | ≈ 0 à 5 ms | ≈ 0 à 10 ms |
| Personnages, scripts, animations | ≈ 0 | ≈ 0 |
| Résolution réduite | exclue : Gwendal juge l'image dégradée dès 3/4 | exclue |

Vérifié dans le code : à Aden, `soleil.shadow_enabled=false`, et les ombres sont peintes dans les shaders. À Zeila, ombre orthogonale sur 29 m, carte de 4096 pixels, filtre moyen, et les grands maillages fusionnés (rue, maisons, remparts) projettent tous une ombre.

## Le modèle

1. **Ombres.** Carte d'ombre du soleil : **2048** dans toutes les vues 3D (DÉCIDÉ par Gwendal le 22/12 à 22 h 21 après F12 à Zeila : 144 → 108 ms, rendu gardé), filtre moyen ; le jeu la pose à l'ouverture de chaque port (`port3d.gd`, `CARTE_OMBRE`), ne pas la remonter. Celles du décor fixe sont préparées d'avance : peintes dans les matières, comme à Aden, ou cuites dans une image. Les ombres calculées en direct sont réservées aux personnages et aux objets qui bougent, sur une courte distance, et seulement avec des silhouettes d'ombre légères (`ombres.gd`). Les grands maillages fixes ne projettent pas d'ombre en direct.
2. **Matières.** Une seule famille de shaders partagés. Ce qui ne bouge pas est préparé d'avance dans des images : bruit, usure, ombres peintes, triplanaire. Un calcul fait par point peut souvent l'être par sommet. Les détails fins s'arrêtent à distance.
3. **Brume.** Elle est calculée par sommet ou par une couleur au loin dans les matières de fond, et non par point partout.
4. **Transparences.** On les limite. Claies, fibres et voiles sont dessinés en opaque avec découpe partout où c'est possible.
5. **Regroupement.** On regroupe les petits objets, mais pas au point d'empêcher d'écarter ce qui est hors de l'écran ou hors de l'ombre.
6. **Distances.** Chaque catégorie (personnage, objet, façade) a une portée commune.
7. **Bords de la zone visitable.** Des limites naturelles et composées, jamais un amas de rochers ou de débris : ruelle fermée par un mur, porte close, chargement empilé, pente crédible. Pas de vide sombre sous les murets (retour de Gwendal sur la 0.14.8, photo 5 : « trop abruptes avant, en désordre à présent »).
8. **Sons.** Ce qu'on entend existe et se trouve là où on l'entend : chaque bruit d'animal, de voix ou d'outil vient d'une source visible, en son 3D qui baisse avec la distance. Les nappes d'ambiance ne contiennent que ce qui est partout (vent, ressac lointain).
9. **Caméra V.** Quand un mur est derrière le capitaine, la caméra glisse ou se décale : le capitaine reste toujours visible (pas de bascule en vue subjective).
10. **Repères et paquets.** Repères nommés pour le jeu, un paquet par port, la bibliothèque commune dans le paquet 3D.

## Un seul endroit dans le code

Ce que les ports partagent vit dans `art/bibliotheque/` : un script commun, par exemple `vue3d.gd`, qui pose le soleil, les ombres, la brume, les familles de matières et les portées. Chaque port ne garde que ses réglages propres : lieu, couleurs, repères et objets.

## Budget, mesuré par F10

- Plein détail : **≥ 12 images/s** sur le Latitude, soit **≤ 83 ms**, au même endroit de chaque port. Pour Aden, c'est le quai au pied de la passerelle. Pour Zeila, c'est la rue devant la porte d'Abdi.
- Le rendu de près doit rester identique, avec des captures avant/après pour chaque changement.

## Ordre

1. Corriger Aden (matières, brume) et Zeila (ombres) avec ce modèle.
2. Vérifier le gain avec F10 sur le Latitude.
3. Ensuite seulement, construire Tadjourah (#79) et Berbera (#80) avec ce modèle.

Ce travail revient à l'agent artistique. **Partage du travail** (Gwendal, 23/12/2026) : Codex fait seulement l'humain générique (corps commun, marches, gestes, versions allégées) ; l'agent artistique de Claude fait tout le reste de l'image, personnages nommés compris ; le fil du jeu de Claude fait le jeu, l'intégration, les essais et la publication.
