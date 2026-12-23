# Essai 24 · Poignets au raccord de la marche

[Courbe et poses de profil](Poignet.jpg) · [Mesures](regularite.csv) · [Écarts main-tunique](resultats.csv)

L’animation faisait changer brusquement la vitesse du poignet droit au raccord du cycle. À 1,204 s, la composante avant-arrière passait de 333 à 546 mm/s entre deux intervalles de 2 ms. La nouvelle courbe passe de 446 à 462 mm/s au même instant.

Les quatre pistes de rotation des bras et avant-bras sont échantillonnées une fois au premier usage, lissées avec les deux points voisins puis interpolées sur un cycle fermé. Seul le calcul local de la pose change. Les ressources du modèle, les rotations propres aux doigts et le clip partagé restent intacts.

| Échantillons par cycle | Variation maximale de vitesse du poignet droit en 2 ms | Écart maximal de position |
|---|---:|---:|
| Témoin mince | 215,7 mm/s | 0 mm |
| 40 | 23,8 mm/s | 1,90 mm |
| 60 retenus | 25,2 mm/s | 1,07 mm |
| 80 | 30,8 mm/s | 0,88 mm |

Le réglage à 60 points garde la trajectoire à environ un millimètre du témoin tout en limitant la cassure. Le poignet gauche passe de 89,1 à 24,2 mm/s de variation maximale. Sur les deux gabarits les positions de tête et de bassin sont identiques à la précision enregistrée. Au pas court, sur le parcours 19 et en diagonale, aucune intersection détectée sur les 16 656 mesures main-tunique en pleine définition.

Les vitesses sont calculées dans le repère du personnage sur les os, à pas de 2 ms. La planche montre des poses distantes de 40 ms. Godot 4.8 logiciel, Compatibilité et Forward+. Les gains ne sont pas une mesure de confort sur Latitude. Aucune nouvelle matière ni géométrie.

Reproduction avec regularite24.gd, DEST défini pour chaque variante, puis regularite24.py avec le dossier de sortie, le témoin et les variantes. Pour poignet24.gd, placer dans la copie de rendu le script humain_v3.gd de 142ea71 sous le nom ancien24.gd et le script pas.gd de cette même révision sous le nom temoin24.gd en modifiant sa base en ancien24.gd. planche24.py reçoit les deux dossiers de mesures, celui des vues puis le JPEG de sortie.
