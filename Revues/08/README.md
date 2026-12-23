# Pivot · essai 08 · balancement des hanches

[Essai seul](Essai08.mp4) · [Comparaison](Pivots.mp4) · [Planche](Hanches.png) · [Mesures](bassin.csv)

Gwendal a signalé un déhanchement excessif dans le pivot de l’essai 07, témoin cfb393e. La translation latérale reprenait les 33 mm de la marche à chaque pas de rotation. Dans foulee.gd, le pivot sans canne utilise désormais 21 mm par côté. Le dernier pas ramène le bassin au centre avec un facteur (1 − u³)², symétrique de l’amorce du premier pas après marche. Les amplitudes sont un choix visuel.

| Après 1,84 m de marche, pivot de ±90° | 07 | 08 |
|---|---:|---:|
| Déplacement latéral total entre les deux extrêmes | 66 mm | 42 mm |
| Écart maximal au dernier pas | 33 mm | 17,5 mm |
| Pic d’accélération latérale interne au premier pas | 4,45 m/s² | 2,83 m/s² |
| Vitesse latérale absolue sur les 4 dernières ms | 323,89 mm/s | 0,28 mm/s |

Le bassin reste davantage centré et se stabilise plus tôt. Les changements d’appui restent visibles. La cadence des pas et la rotation du tronc restent celles du témoin. Le graphique suit l’axe local du bassin pendant un pivot de +90°. Les valeurs concernent le squelette et les semelles rigides, sans mesure des forces ni du contact réel sur le quai.

Sous Godot 4.8 stable 6b1d9928d, alterner les deux versions de foulee.gd avec les scripts de l’essai 08. Exécuter raccord.gd en mode sans affichage avec -- --complet. Les 7 464 paires de mesures à 4 ms concordent pour la hauteur du bassin, le cap et l’orientation horizontale de la tête. Les mesures de deroule.gd en marche sont identiques. Les tests de test.gd [habituels](appuis.txt) et [avec -- --pivots](appuis-pivots.txt) sur trois corpulences conservent une dérive maximale sous 0,001 mm et une pénétration maximale sous 0,00024 mm.

Le script virage.gd produit les deux gabarits dans les deux sens, à caméra, éclairage, phase et résolution identiques. Vidéos en Compatibilité, 55 images à 25 images/s répétées trois fois. Contrôle Forward+ sur 13 instants de la variante, indices 0, 12, 17 à 22, 25, 33, 41, 49 et 54. Mesa llvmpipe logiciel. Latitude, débit et appels de dessin non mesurés. GLB inchangé, 6 852 468 octets, 147 858 triangles et une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés.
