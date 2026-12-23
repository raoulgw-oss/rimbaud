# Essai 12 · Détail selon la distance

[Comparaison à taille réelle](Distance.png) · [Forward+](lod12vk.csv) · [Compatibilité](lod12b.csv)

Godot 4.8, rendu logiciel en perspective 1280 × 720, champ de 45°, pose à 0,81 s. Deux corpulences, six distances et trois réglages par moteur. À 1,5 et 2,5 m, les huit comparaisons entre plein détail et réglage retenu donnent zéro différence de pixels.

| Distance | Triangles par défaut | Triangles retenus |
|---|---:|---:|
| 1,5 m | 145 682 | 145 682 |
| 2,5 m | 136 454 | 145 682 |
| 4 m | 73 946 | 65 922 |
| 7 m | 51 174 | 32 448 |
| 12 m | 35 438 | 22 333 |
| 20 m | 27 674 | 21 295 |

Mesures Forward+ sur le premier gabarit. Six appels de dessin. Le réglage utilise les niveaux de détail générés par Godot à l’import. La réduction concerne les triangles affichés. La mémoire et la fréquence d’affichage sur matériel de jeu restent à mesurer. La caméra orthographique reste inchangée. Vérifier les transitions en travelling.
