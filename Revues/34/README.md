# 34 · Départ de marche

[Premier pas au ralenti ×4](Elan.mp4) · [Comparaison à 0, 120 et 300 ms](Elan.jpg) · [Film au clavier](Essai34.mp4) · [Planche générale](Planche.jpg)

Sur le 33, le bassin partait de côté à près de 192 mm/s dès le premier intervalle. De face, la tête suivait le bassin puis revenait en sens inverse. La variante b24 fait monter progressivement le transfert de poids pendant le premier pas. Sur le gabarit mince à 120 ms, la tête se trouve à +2,1 mm de sa position initiale contre −14,8 mm auparavant. Le signe correspond à l’axe horizontal du personnage au départ, identique pour les vues de face et de dos.

## Choix de la courbe

[Quinze variantes et témoin](variantes.csv) · [Premier pas](elan.csv) · [Douze phases respiratoires](phases.csv)

Le facteur appliqué au déplacement latéral du bassin est le carré de 1 − (1 − u)ⁿ, avec u entre 0 et 1. Le réglage b24 utilise n = 2,4. Le 33 appliquait directement le déplacement sinusoïdal. La comparaison porte sur les deux gabarits au départ d’une marche de 1,84 m à la cadence du clip.

| Mesure | 33 | 34 |
| --- | ---: | ---: |
| Vitesse latérale du bassin sur les 4 premières ms | 191,97 mm/s | 0,06 mm/s |
| Déport maximal du bassin | 33,00 mm | 24,97 mm |
| Pic d’accélération latérale du bassin dans le pas | 1,12 m/s² | 1,52 m/s² |
| Pic d’accélération latérale de tête dans le pas | 3,57 m/s² | 1,97 m/s² |
| Vitesse latérale maximale de tête sur douze phases du repos | 214 mm/s | 109 mm/s |
| Flexion maximale du genou sur le premier pas | 49,95° | 50,02° |

Les accélérations sont calculées pendant le pas, sans inclure le saut initial de vitesse du témoin. La charge se déplace plus tard dans le 34. La variante a2 limite encore davantage la vitesse de tête, mais le bassin se déporte peu au moment où le pied est en l’air. Avec a3, le retour de tête devient plus marqué. B24 conserve un déplacement visible de la ceinture vers la jambe porteuse. La courbe du ralenti est interpolée entre les mesures à 4 ms.

## Commandes et appuis

[Événements clavier](clavier.csv) · [108 impulsions](impulsions.csv) · [Positions et orientations](raccord.txt)

| Allure à 120 Hz | Pic latéral de tête du 33 | Pic latéral de tête du 34 |
| --- | ---: | ---: |
| 0,45 m/s | 90,7 mm/s | 28,3 mm/s |
| 0,85 m/s | 171,1 mm/s | 53,7 mm/s |
| 1,25 m/s | 250,1 mm/s | 77,2 mm/s |

Le banc injecte les touches de vitesse et la flèche bas dans Godot après 400 ms de repos. La référence du 33 avance à la même cadence. Sur les deux gabarits à 30, 60 et 120 Hz, l’écart de position des pieds reste inférieur à 0,001 mm. Sur trois distances, les poses de tous les os rejoignent celles du 33 dès 540 ms à la cadence du clip. Le pivot du 33 est conservé.

## Appréciation et limites

- **Stabilité de tête, 9/10.** De face, le regard reste proche de sa position de départ pendant la prise d’appui. Le mouvement de respiration reste visible.
- **Transfert et appuis, 9/10.** De dos, la ceinture se décale progressivement. La dérive du [pied porteur](appuis19.txt) reste sous 0,001 mm. Sur [7 960 mesures cuir et tissu](transferts.csv), le minimum est de 0,632 mm.
- **Tenue, 7/10.** Les [doigts](mains.csv) restent à 5,64 mm ou plus du tissu au premier pas sur les trois distances. Au banc complémentaire de 3 456 mesures sur pas courts, le minimum est de 5,08 mm. La cuisse traverse encore le bord doré de la tunique, visible à 300 ms. Le banc de 284 mesures relève 90 contacts comme sur le 33. Cette traversée reste à corriger.

Les 420 positions et caps, les 350 relevés complémentaires et les 100 relevés en diagonale correspondent au 33. Pour deux gabarits, le rendu passe de 291 532 à 44 726 triangles avec le recul de la caméra. Le banc relève 10 ou 12 appels de dessin.

Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Films en Compatibilité, mêmes instants de contrôle en Forward+. Aucun nouveau matériau ou modèle. Géométrie et niveaux de détail conservés. Pas de mesure sur Latitude.

## Reproduction

Utiliser variantes34.py avec jeu/foulee.gd au commit bd54afc et un dossier neuf. Exécuter elan34.gd et phases34.gd avec les chemins des trajectoires en arguments, témoin puis variantes a2 à a7 et b21 à b29. bilan34.py lit le dossier DEST et écrit dans le dossier de revue. Les scripts clavier34.gd et raccord34.gd prennent le témoin en premier argument et le second prend aussi la version active. mains34.gd reçoit contacts22.gd et la trajectoire puis surfaces22.cpp mesure les distances.

vues34.gd compare le témoin et la version active. montage34.py prend le dossier de captures, elan.csv et la destination. Pour le film général utiliser global33.py avec les trois dossiers produits par film19.gd, complements25.gd et film33.gd, la destination et le numéro 34.
