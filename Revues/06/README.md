# Marche · essai 06 · retour du bassin à l’arrêt

[Vidéo](Arret.mp4) · [Planche](Freinage.png) · [Positions](bassin.csv) · [Appuis](appuis.txt)

Témoin 8dd54a9. Référence qualitative pour le transfert vers le pied porteur — Perry et Burnfield, *Gait Analysis*, 2e édition, 2010. Les amplitudes et la courbe sont propres à ce modèle.

Le témoin recentrait le bassin au dernier instant avec une vitesse latérale encore élevée. Dans Essais/Vision15/jeu/foulee.gd, le dernier pas de rassemblement multiplie le déplacement latéral par (1 − u²)², où u parcourt le pas de 0 à 1. La vitesse initiale est préservée. La vitesse et l’accélération de ce déplacement s’annulent à la fin. Aucun changement de la progression avant, de la hauteur, des pivots ou du mode canne.

## Résultats

| Sur 1,84 m et 2,30 m, dernier pas de 540 ms | 05 | 06 |
|---|---:|---:|
| Écart maximal du bassin au centre | 33,0 mm | 22,6 mm |
| Instant du maximum depuis le début du pas | 270 ms | 189 ms |
| Vitesse latérale moyenne en valeur absolue sur les 5,4 dernières ms | 191,95 mm/s | 0,08 mm/s |
| Pic d’accélération latérale à l’intérieur du pas | 1,12 m/s² | 1,47 m/s² |

Le retour au repos est moins sec de face. Le bassin repart plus tôt vers le centre et l’inversion est plus marquée. L’accélération est estimée par différence seconde au pas de 5,4 ms, hors rupture finale du témoin. Le profil change peu. Sur 7 cm, l’écart maximal passe de 7,22 à 4,95 mm. Les mesures portent sur l’os du bassin, pas sur les forces de réaction du sol. Le passage direct de la marche au pivot reste à examiner visuellement.

Les deux pas de régime mesurés par deroule.gd conservent les mêmes résultats. Les flexions de genou concordent jusqu’au début du rassemblement. Le banc de six trajets et trois corpulences donne une dérive maximale de 0,000989 mm et une pénétration maximale de 0,000232 mm sur les semelles rigides. La pénétration du mince passe de 0,000169 à 0,000183 mm. Le contact réel avec le quai reste à vérifier.

## Reproduction

Suivre les commandes du journal avec Godot 4.8 stable 6b1d9928d. Alterner les deux versions de foulee.gd et conserver les mêmes scripts de mesure. Lancer freinage.gd, genou.gd, deroule.gd et test.gd sans affichage. Les 1 179 paires de positions de bassin couvrent trois distances et trois corpulences. Les axes Y et Z sont communs aux deux séries aux précisions du fichier. Le graphique représente la valeur absolue de X sur le dernier pas de 1,84 m.

Lancer arret.gd avec un dossier DEST distinct par version et moteur. Deux instances synchronisées, de face et de profil, à caméra fixe. 36 images par gabarit à 25 images/s. La vidéo répète deux fois chaque séquence en Compatibilité. 72 captures de la variante dans chacun des deux moteurs Compatibilité et Forward+ sous Mesa llvmpipe logiciel. Aucun test Latitude, temps d’image ni appel de dessin mesuré.

GLB inchangé, 6 852 468 octets, 147 858 triangles indexés, une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés.
