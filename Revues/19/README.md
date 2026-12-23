# Essai 19 · Retrouver le pivot sobre au clavier

[Parcours filmé](Essai19.mp4) · [Planche](Planche.jpg) · [Premier appui comparé](Amorce.png)

Les deux gabarits reçoivent les mêmes entrées clavier dans Godot. À gauche le mince, à droite le fort. Ils marchent de face, tournent, accélèrent de profil, tournent dans l’autre sens, ralentissent, font demi-tour et s’arrêtent. La caméra suit le déplacement au sol. Les vitesses affichées sont des cibles de croisière.

## Deux défauts de raccord

Le contrôleur créait une trajectoire pour la marche puis une autre pour la rotation. Le pivot perdait ainsi l’amorce progressive de l’essai 08. Le pilote transmet maintenant l’information de fin de marche au pivot qui suit immédiatement. Les rotations depuis le repos et l’amplitude latérale maximale de 21 mm restent inchangées.

Après 1,84 m de marche, comparaison du clavier avec la séquence programmée sur les 53 os à intervalles de 4 ms, pour les deux quarts de tour et le demi-tour sur les deux gabarits. L’écart maximal de position passe de [9,890 mm](pivot-avant.txt) à [moins de 0,001 mm](pivot-apres.txt). Le bassin se décale de 0,001 mm sur les 4 premières millisecondes au lieu de 0,824 mm. [Mesures de la première phase](amorce.csv).

Au retour de profil, l’arrondi de la rotation du personnage pouvait ajouter une subdivision de 30° à un quart de tour de 90°. Le contrôleur corrige les écarts inférieurs à 0,00001 radian autour des huit directions. Les deux quarts de tour durent maintenant 1,28 s. Le second durait 1,60 s. [Les 64 couples de directions](caps.txt) donnent le cap et le nombre de subdivisions prévus. Sur le même calendrier de touches, ce gain de temps permet de faire un pas de plus. Voir les parcours [avant correction angulaire](avant.csv) et [après](parcours.csv).

## Contrôles et limites

- [Semelles pondérées](appuis19.txt). 176 sommets du maillage Bas par gabarit sous 15 mm au repos, 31 échantillons par phase. Dérive maximale du pied en appui de 0,00073 mm. Le point le plus bas reste à moins de 0,0005 mm du plan de sol. Mesures par calcul sur la géométrie de pleine définition. Ni relief du quai ni collisions du jeu dans le banc.
- [Allures](allures18.txt), [virages](virages18.txt), [commandes](pilotage13.txt) et [raccords](continuite09.txt). Les positions à temps égal restent synchronisées à 30, 60 et 120 Hz. Le générique termine le pas engagé et rassemble les pieds avant de repartir. Cette attente est sensible à basse vitesse.
- Godot 4.8 logiciel. Film de 420 images en Compatibilité, contrôle de 28 vues en Forward+. Aucun changement du maillage, du visage, des mains ou de la tenue. Les mesures de détail du 17 concernent la perspective. Le film est en projection orthographique. Aucun chiffre de performance matérielle.

Pour reproduire le film, exécuter film19.gd avec -s dans le projet jeu importé et DEST pointant vers un répertoire existant. Ajouter -- --extraits pour une image sur quinze. montage19.py reçoit le répertoire de captures puis le dossier de sortie. Pour la courbe, exécuter pivot19.gd avec les deux versions du pilote, puis fournir à courbe19.py les deux fichiers bassin.csv et le dossier de sortie.
