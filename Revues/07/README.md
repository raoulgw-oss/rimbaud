# Marche · essai 07 · du freinage au pivot

[Vidéo](Pivots.mp4) · [Planche](Premier-pas.png) · [Mesures](raccord.csv) · [Appuis habituels](appuis.txt) · [Appuis en pivot](appuis-pivots.txt)

Témoin 61aa75d. Référence qualitative pour la coordination de la tête et du corps pendant le changement de direction — Patla, Adkin et Ballard, « Online steering: coordination and control of body center of mass, head and body reorientation », 1999. Les réglages sont propres au modèle.

Le freinage ramenait le bassin au centre avec une vitesse latérale nulle. Le premier pas de pivot reprenait immédiatement la sinusoïde à sa vitesse maximale. Dans Essais/Vision15/jeu/foulee.gd, le facteur [1 − (1 − u)³]² amorce le mouvement sur ce seul pas de 320 ms. Le pivot sur place sans marche préalable et le mode canne restent hors du réglage.

## Comparaison

| Bassin, axe latéral local, après 1,84 m de marche et pivot de ±90° | 06 | 07 |
|---|---:|---:|
| Vitesse moyenne en valeur absolue sur les 4 premières ms | 323,89 mm/s | 0,45 mm/s |
| Déplacement à 80 ms | 23,3 mm | 7,8 mm |
| Écart maximal | 33,0 mm | 27,5 mm |
| Instant du maximum | 160 ms | 192 ms |
| Pic d’accélération à l’intérieur du pas | 3,18 m/s² | 4,45 m/s² |

Le démarrage est plus doux, avec un transfert plus tardif et une inversion plus vive. L’accélération est estimée par différence seconde à 4 ms, sans inclure la rupture initiale du témoin. La courbe représente la valeur absolue du déplacement latéral. La planche montre les deux sens à 80 ms.

Les 2 304 paires de mesures concordent pour la hauteur du bassin, le cap du personnage et l’orientation horizontale de la tête. Les yeux et les forces exercées au sol ne sont pas mesurés. Les deux pas de régime de deroule.gd et le banc habituel donnent des résultats identiques. Sur les huit parcours complémentaires à trois corpulences, la dérive maximale des semelles rigides reste inférieure à 0,000711 mm. La pénétration maximale reste sous 0,000235 mm. Pour le gabarit fort, elle passe de 0,000119 à 0,000216 mm. Les contacts sur le quai restent à vérifier.

## Reproduction

Godot 4.8 stable 6b1d9928d. Suivre les commandes du journal pour importer le projet. Conserver les scripts de mesure et alterner les deux versions de foulee.gd. Lancer raccord.gd, deroule.gd et test.gd sans affichage. Ajouter -- --pivots à la commande de test.gd pour les huit parcours complémentaires. Le fichier CSV couvre de −40 à +340 ms autour du pivot, avec temps négatifs ramenés à la pose initiale pour le pivot sur place.

Lancer virage.gd avec un dossier DEST distinct par version. Même caméra fixe, tenue, lumière et phases. En Compatibilité, 55 images par version à 25 images/s répétées trois fois. En Forward+, contrôle de 13 instants de la variante, indices 0, 12, 17 à 22, 25, 33, 41, 49 et 54. Rendus logiciels Mesa llvmpipe. Latitude, temps d’image et appels de dessin non mesurés.

GLB inchangé, 6 852 468 octets, 147 858 triangles indexés, une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés.
