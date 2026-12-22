# Marché d’Aden · mesurer le même passage de la foule

Essais hors jeu sur la scène 3D de 7cee959, Godot 4.8, Mesa llvmpipe 1280 × 720, qualité détail. Le script du port est identique à 9a61187. Toutes les comparaisons conservent les deux dromadaires et le réglage de leurs ombres en vigueur.

## Origine de la dispersion

Le test de diagnostic fige la caméra au repère vue_marche et rejoue 20 instants espacés de 0,5 s de 9 à 18,5 secondes. La foule passe devant le joueur. Le témoin sans piétons masque uniquement les maillages des marcheurs et leurs silhouettes projetées après mise à jour. Le calcul des déplacements et des appuis continue.

| Série | Primitives min. | Moyenne | Max. | i/s |
|---|---:|---:|---:|---:|
| Complète | 431 870 | 463 753 | 490 104 | 1,43 |
| Sans piétons | 337 217 | 337 228 | 337 237 | 1,20 |
| Sans piétons | 337 217 | 337 228 | 337 237 | 1,15 |
| Complète | 431 870 | 463 753 | 490 104 | 1,31 |

Les comptes se répètent exactement, instant par instant. Le déplacement des piétons explique presque toute la variation de géométrie visible dans cette série. Il n’explique pas à lui seul la variation de cadence. Aucune raison de retirer les marcheurs. Pour comparer deux révisions, comparer le même passage et sa moyenne, en conservant aussi le test du jeu complet.

## Limites de visibilité des ombres des piétons

Chaque ombre avait six mètres de marge dans les trois axes, y compris au-dessus du toit des étals. L’essai réserve au sol la place des pas et de la charge, puis étend ce volume dans la direction de projection définie par le shader. La hauteur maximale mesurée au repos est de 2,064 m. L’enveloppe utilise 2,55 m, avec un débord latéral de 1,25 m et une tranche verticale de −4 à +6 cm. Elle est recalculée lors des changements d’orientation. Si la direction du soleil, les charges, les tailles ou les déformations changent, réexaminer ces bornes.

Le script passe de 115 777 à 116 263 octets (+486) dans la copie d’essai. Aucun nouveau maillage. Les ombres, la marche, les appuis et les niveaux de détail restent actifs.

Sur neuf vues en Compatibilité, chaque image brute de la variante est identique à ses deux témoins. Cinq instants de la foule, deux rotations, un zoom à 10° et un regard vers le sol sont couverts. Les moyennes passent de 457 431 à 446 389 primitives (−2,41 %) et de 75,7 à 72,7 appels de dessin. Au zoom, 439 717 → 411 639 primitives et 38 → 30 appels. Ces cadrages ne couvrent pas tous les bords de champ possibles.

En Forward+ les neuf paires reproduisent les mêmes nombres de primitives. Appels moyens 73,2 → 70,2. Les données brutes diffèrent même entre les deux témoins pour les neuf vues. Sur les JPEG enregistrés du marché et du zoom, les écarts maximaux entre référence et variante sont de 4 et 5 niveaux sur 255. Cela ne garantit pas une identité pixel à pixel.

## Reproduire sur une copie importée du jeu

Le correctif n’est appliqué qu’à une copie externe du script pour le chronométrage. La comparaison visuelle ajuste les volumes directement sur les nœuds de la scène témoin. Exécuter depuis la racine du jeu en renseignant le dossier des fichiers de contrôle.

```sh
set -eu
d=docs/avis/ombres-pietons
t=$(mktemp -d)
for nom in foule images chrono
do
  cp "$d/$nom.gd.txt" "$t/$nom.gd"
done
patch -o "$t/aden43.gd" art/ports/aden/aden.gd < "$d/pietons.patch"
godot --audio-driver Dummy --disable-vsync --resolution 1280x720 --rendering-method gl_compatibility -s "$t/foule.gd"
for moteur in gl_compatibility forward_plus
do
  mkdir "$t/$moteur"
  godot --audio-driver Dummy --disable-vsync --resolution 1280x720 --fixed-fps 30 --rendering-method "$moteur" -s "$t/images.gd" -- "$t/$moteur"
done
godot --audio-driver Dummy --disable-vsync --resolution 1280x720 --fixed-fps 30 --rendering-method gl_compatibility -s "$t/chrono.gd" -- "$t"
```

Le pas fixe sert à la simulation. La cadence est chronométrée sur le temps réel de rendu. La séquence complète de diagnostic mesure 20 images par bloc, sans requête d’image pendant le chronométrage.

## Décision

Sur les vingt mêmes instants avec toute la foule, ordre A-B-B-A, le témoin donne 1,63 puis 2,03 i/s, la variante 1,93 puis 1,97 i/s. Cadence cumulée sur les quarante images de chaque version 1,81 → 1,95 i/s. Une paire sur deux favorise la variante. Moyennes 463 753 → 457 233 primitives et 74,1 → 72,4 appels. Le gain de géométrie se répète, la fluidité reste incertaine. Essai hors jeu, à conserver pour contre-mesure. Aucune extrapolation au Latitude ou à l’ensemble du port.

[Marché avant](marche-avant.jpg) · [Marché après](marche-apres.jpg) · [Zoom avant](zoom-avant.jpg) · [Zoom après](zoom-apres.jpg). Captures Forward+ issues du test visuel. [Relevés bruts](mesures.txt).
