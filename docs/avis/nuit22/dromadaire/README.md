# Dromadaire du marché · Museau et articulations

[Quatre vues du museau](Museau.jpg) et [contrôle du corps, des pieds et du bât](Profil.jpg). Version 6cea626 à gauche, reprise à droite. Captures du marché dans Godot 4.8, Forward+ logiciel à 2560 × 1440 avant réduction. Les passants sont retirés des vues de contrôle. Les vues du corps conservent le même instant du mouvement et la même focale de chaque côté.

Les [références anatomiques](../../../../credits/aden-dromadaire.md) guident la séparation des deux lobes de la lèvre supérieure et le pli oblique des naseaux. Le menton rejoint davantage la bouche. La courbe de l’articulation et le profil des tendons sont repris dans le maillage original. Le duvet et les follicules se simplifient à distance.

Les 59 651 triangles conservent leurs indices. Le déplacement maximal est de 17,1 mm. Aucun triangle retourné lors de la comparaison des normales géométriques. Aucun point situé sous 9 cm ne bouge dans le fichier. La correction de hauteur de 10 mm du matériau reste active. La pose des charges est inchangée.

Contrôle des huit angles en Compatibilité à 1440 × 810 et sept essais locaux réussis. Huit instants de mastication espacés sur un cycle sont contrôlés en Compatibilité. Le mouvement continu et la cadence sur le Latitude restent à vérifier. Les deux bêtes utilisent encore le même modèle.

## Deux robes, un même bât

[Comparatif des deux animaux et de leur équipement](Robes.jpg). À gauche 1a8c3ef, à droite la reprise. Les quatre paires sont capturées à cadrage constant dans Godot 4.8 Forward+ logiciel à 2560 × 1440. Les passants sont masqués pour cette comparaison.

La teinte précédente s’appliquait aussi aux paquets, au tapis et aux pompons. Le pelage reçoit désormais sa propre couleur. Le sable et le brun sont des interprétations des valeurs observées sur les [photographies de référence](../../../../credits/aden-dromadaire.md). Les liens ont une torsade qui s’estompe à distance. Les ombres de proximité du licol, du tapis et des cordes sont calculées dans Blender et conservées dans les couleurs des sommets.

Importer ensemble le GLB et son shader. Le canal alpha des sommets sert à identifier la robe et les attaches dans ce matériau opaque. Le contrôle après import retrouve les quatre groupes sur une seule surface. Les 59 651 triangles, les positions et les appuis sont inchangés. Une lecture de la texture de lin existante est ajoutée sur le pelage proche. Les quatre angles ont aussi été contrôlés en Compatibilité à 1440 × 810. La cadence du jeu intégré reste à mesurer.
