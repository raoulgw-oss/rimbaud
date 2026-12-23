# Marche · essai 04 · décollage du pied arrière

[Vidéo](Marche.mp4) · [Planche](Marche.jpg) · [Bottes](Deroule.png) · [Série de mesures](deroule.csv) · [Appuis](appuis.txt)

Témoin 2dcc0fc. Référence qualitative pour la succession du lever du talon et du décollement des orteils — Perry et Burnfield, *Gait Analysis*, 2e édition, 2010. Les réglages de timing et d’angle sont propres au modèle.

Dans le témoin, la progression du bassin éloigne la hanche de la cheville et la jambe atteint sa limite d’extension. Le pied arrière remonte presque à plat. Dans Essais/Vision15/jeu/foulee.gd, la semelle tourne autour de son extrémité avant, mesurée à 171,637 mm devant la cheville. La pointe quitte le sol après 12 % du pas. L’angle cible atteint 13° à pleine amplitude. La trajectoire rejoint celle du témoin à mi-pas. Départ initial, pivots, canne et trajectoire du bassin restent hors du réglage.

## Comparaison

| Mesure sur le squelette et les semelles rigides | 03 | 04 |
|---|---:|---:|
| Hauteur du talon droit à 0,6048 s, mince | 5,8 mm | 29,9 mm |
| Déplacement longitudinal maximal de la pointe pendant les premiers 12 % | 7,74 mm | < 0,001 mm |
| Flexion minimale du genou arrière dans la première moitié du pas | 5,69° | 17,71° |

Les deux dernières lignes couvrent deux pas successifs sur trois corpulences. La pointe du témoin est déjà en l’air une partie de cet intervalle. Son déplacement ne constitue donc pas une mesure de glissade au sol. À compter de mi-pas, les données du pied et du genou rejoignent le témoin. Les 903 relevés du buste, de la tête, du poignet droit et de la hauteur du bassin concordent aux précisions du script buste.gd.

Sur six parcours et trois corpulences, dérive maximale du pied stable 0,000989 mm et pénétration maximale 0,000232 mm. Les 88 sommets de semelle sous 5 mm sont exclusivement liés aux os des pieds. La variation de corpulence ne les déplace pas. La botte reste rigide et la pointe sert de pivot unique. Le transfert de charge réel, les collisions et le contact sur le quai ne sont pas mesurés.

## Reproduction

Utiliser Godot 4.8 stable 6b1d9928d et les commandes du journal. Pour chaque version de foulee.gd, lancer test.gd et deroule.gd sans affichage. Ce dernier mesure 101 instants par pas. Avec un dossier DEST distinct par rendu, lancer vues.gd pour les 22 vues par moteur, pieds.gd pour les détails et cycle.gd pour les deux cycles de profil. Même cadrage, phase, tenue et lumière par paire. Vidéo en Compatibilité, 27 images par cycle à 25 images/s répétées six fois. Compatibilité et Forward+ sous Mesa llvmpipe donnent les mêmes coordonnées Z arrondies aux neuf instants par gabarit.

GLB inchangé, 6 852 468 octets, 147 858 triangles indexés et une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés. Latitude, temps d’image et appels de dessin non mesurés.
