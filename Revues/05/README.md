# Marche · essai 05 · réception sur le talon

[Contact](Contact.png) · [Ralenti](Ralenti.mp4) · [Deux gabarits](Marche.mp4) · [Planche](Marche.jpg) · [Mesures](reception.csv) · [Appuis](appuis.txt)

Témoin 174cd2c. Référence qualitative pour le contact initial et la mise en charge — Perry et Burnfield, *Gait Analysis*, 2e édition, 2010. Les angles et durées sont des réglages de l’atelier.

## Ce qui change

Dans le témoin, la jambe approchait sa limite d’extension avant la pose. La semelle arrivait à plat. Dans Essais/Vision15/jeu/foulee.gd, la seconde moitié du pas oriente la botte autour du talon, à 61,323 mm derrière la cheville. La pointe redescend pendant que le talon reste fixe. La correction exclut les pivots, la canne et le dernier pas de rassemblement. Le premier réglage à 13° faisait remonter la flexion du genou droit mince de 12,6° à 15,3° puis la réduisait à 11,9°. Le réglage à 12° amorce la descente plus tôt et évite ce rebond.

## Résultats

Deux pas successifs de 540 ms sur le trajet de 1,84 m. Trois corpulences, 101 instants par pas. Premier contact relevé sous 0,001 mm de hauteur. Les valeurs sont calculées sur les os et la semelle rigide du modèle V3.

| Critère | Essai 04 | Essai 05 |
|---|---:|---:|
| Premier échantillon de contact | 97 % du pas | 90 % du pas |
| Hauteur de pointe à ce contact | < 0,001 mm | 33,24 mm |
| Flexion minimale du genou sur les derniers 20 % | 5,66° | 7,67° |

La pointe descend à chaque échantillon pendant les 54 ms qui suivent le contact. Le déplacement longitudinal du talon reste inférieur à 0,001 mm sur ces six réceptions. Le pied arrière conserve les mêmes mesures pendant la première moitié du pas. Les 903 relevés du buste, de la tête, du poignet droit et de la hauteur du bassin concordent aux précisions du script. Les six parcours du banc donnent les mêmes résultats sur trois corpulences, avec une dérive maximale du pied stable de 0,000989 mm et une pénétration maximale de 0,000232 mm.

## Reproduction et limites

Godot 4.8 stable 6b1d9928d. Suivre le journal pour importer le projet. Employer test.gd, deroule.gd et buste.gd sans affichage. Pour comparer, conserver les scripts de mesure et alterner les deux versions de foulee.gd. En mode graphique, changer DEST entre les prises. vues.gd produit 28 vues par moteur, reception.gd les détails fixes, cycle.gd le cycle de 27 images répété six fois à 25 images/s. ralenti.gd échantillonne le gabarit mince toutes les 5,4 ms, soit 40 images lues à 25 images/s et répétées quatre fois. Même pose temporelle, tenue, lumière et caméra dans chaque paire. Les coordonnées Z arrondies concordent sur neuf instants par gabarit en Compatibilité et Forward+ logiciels sous Mesa llvmpipe.

Le contact est plus lisible au ralenti. À vitesse normale, la descente dure à peine plus d’une image à 25 images/s. La semelle reste rigide. Charge dynamique, contact sur le quai, Latitude, appels de dessin et temps d’image non mesurés. GLB inchangé, 6 852 468 octets, 147 858 triangles indexés et une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés.
