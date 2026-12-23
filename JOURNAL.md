# Journal de l’Humain générique

## 23 décembre 2026 · ouverture

Base locale e1ebf6f, Humain V3 étude 15. La version d’intégration observée pour les personnages est c8333ea. Le travail de la nuit sur le port reste indépendant.

Premier lot — marche des deux gabarits. [Retour de Claude](https://github.com/raoulgw-oss/rimbaud/issues/85#issuecomment-7973099057) sur les premiers essais, 5,5/10. Conserver la lisibilité des départs et arrêts. Assouplir les bras et le buste, contrôler le genou arrière. [Témoin](docs/atelier/foulee/marche.jpg).

## À renseigner à chaque essai

Version de départ et référence, hypothèse, fichiers modifiés, angles et phases, résultats sur les deux gabarits, coût, défauts résiduels, décision, prochaine priorité.

## 23 décembre · essai 01 · variante à poursuivre

[Marche](Revues/01/Marche.jpg) · [Angles](Revues/01/Angles.jpg) · [Mesures](Revues/01/README.md)

Balancement en opposition rétabli sur les deux gabarits. Premier réglage rejeté car il renforçait le défaut. Les appuis calculés restent identiques. Contrôle supplémentaire sur 12 captures Forward+ avec les mêmes coordonnées de pose qu’en Compatibilité, sous llvmpipe. Aucun gain de fluidité établi. Prochaine priorité, genou au passage puis inclinaison du buste. Aucun transfert au jeu.

## Reprise indépendante depuis GitHub

Branche dédiée `codex/humain-generique`. Aucun accès au disque de l’autre conversation nécessaire. Le témoin reste sur [sources-blender](https://github.com/raoulgw-oss/rimbaud/tree/sources-blender/Relais/Vision15). La copie [Vision15](Essais/Vision15) contient le correctif 01 déjà appliqué. Ne pas réappliquer le patch. Pour reproduire avec Godot 4.8 depuis la racine de cette branche, en mode graphique pour la dernière commande

```bash
V="$PWD/Essais/Vision15"
export DEST="$PWD/Essais/controle"
mkdir -p "$DEST"
godot --headless --path "$V/jeu" --import
godot --headless --path "$V/jeu" -s "$V/test.gd"
godot --path "$V/jeu" --rendering-method gl_compatibility -s "$V/vues.gd"
```

Le répertoire Essais est ignoré pour les nouveaux fichiers. Ajouter explicitement les nouveaux scripts utiles, sans les caches Godot. Ne pas fusionner cette branche avec le jeu.

## Essai 02 · genou au passage · proposé pour revue

[Planche](Revues/02/Passage.jpg) · [Mesures et limites](Revues/02/README.md). Depuis f4bee3d, correction verticale du bassin limitée au milieu des pas de régime. Deux réglages écartés pour extension excessive au décollage ou au départ. Flexion en appui à 0,81 s ramenée à 14,3° et 15,2° chez le mince et le fort. Appuis rigides préservés sur six parcours et trois gabarits. Godot 4.8, 16 captures par moteur, Compatibilité et Forward+ logiciels, mêmes coordonnées Z contrôlées. Vérifier la montée du bassin en mouvement puis étudier séparément le buste en retrait. Aucun transfert au jeu.

## Essai 03 · buste · proposé pour revue

[Vidéo](Revues/03/Marche.mp4) · [Planche](Revues/03/Buste.jpg) · [Mesures](Revues/03/README.md). Depuis 968fb87, inclinaison de la colonne dans pas.gd avec compensation du cou et des bras. Moyenne de 0,85° à 3,44° en avant. Appuis rigides et flexions des genoux inchangés. Godot 4.8 logiciel en Compatibilité et Forward+. Conserver cette variante pour comparaison. Examiner ensuite le déroulé du pied arrière et la montée du bassin au passage, encore perceptible de profil. Aucun transfert au jeu.

## Essai 04 · déroulé du pied arrière · proposé pour revue

[Vidéo](Revues/04/Marche.mp4) · [Détail](Revues/04/Deroule.png) · [Revue](Revues/04/README.md). Depuis 2dcc0fc, bascule de la semelle sur la pointe dans foulee.gd. Le genou arrière reste fléchi à au moins 17,7° sur la première moitié des deux pas étudiés. Les appuis restent stables. Le bassin conserve la trajectoire de l’essai 03. Godot 4.8 logiciel en Compatibilité et Forward+. Conserver cette variante en atelier. Étudier ensuite la réception sur le talon avant, toujours trop à plat. Aucun transfert au jeu.

## Essai 05 · réception sur le talon · proposé pour revue

[Ralenti](Revues/05/Ralenti.mp4) · [Cycle](Revues/05/Marche.mp4) · [Revue](Revues/05/README.md). Depuis 174cd2c, modification de la réception dans foulee.gd. Premier réglage écarté pour rebond du genou. Le talon se pose avec la pointe à 33,24 mm, puis la semelle descend en 54 ms sur les deux pas de régime étudiés. Appuis rigides préservés sur six parcours et trois gabarits. Godot 4.8 logiciel en Compatibilité et Forward+. Conserver cette variante en atelier. Examiner ensuite le transfert latéral du bassin et le freinage du dernier pas. Aucun transfert au jeu.

## Essai 06 · freinage latéral · proposé pour revue

[Vidéo](Revues/06/Arret.mp4) · [Planche](Revues/06/Freinage.png) · [Mesures](Revues/06/README.md). Depuis 8dd54a9, atténuation du déplacement latéral du bassin pendant le dernier pas dans foulee.gd. Écart maximal de 33 à 22,6 mm. Retour au centre plus doux mais inversion plus précoce et plus marquée. Hauteur et avance préservées, appuis contrôlés sur six trajets et trois corpulences. Godot 4.8 logiciel en Compatibilité et Forward+. Conserver cette variante pour revue. Examiner ensuite le raccord entre freinage et pivot dans les deux sens. Aucun transfert au jeu.

## Essai 07 · du freinage au pivot · proposé pour revue

[Vidéo](Revues/07/Pivots.mp4) · [Planche](Revues/07/Premier-pas.png) · [Mesures](Revues/07/README.md). Depuis 61aa75d, amorce progressive du déplacement latéral du bassin au premier pas du pivot après marche. À ±90°, écart de 7,8 mm à 80 ms contre 23,3 mm. Orientation de la tête et cap inchangés. Contrôle du banc habituel et de huit parcours complémentaires. Godot 4.8 logiciel en Compatibilité et contrôle partiel en Forward+. Conserver pour revue. Examiner ensuite le retour du bassin en fin de pivot et le pic d’accélération interne du premier pas. Aucun transfert au jeu.

## Essai 08 · hanches moins chaloupées · proposé pour revue

[Vidéo](Revues/08/Essai08.mp4) · [Comparaison](Revues/08/Pivots.mp4) · [Revue](Revues/08/README.md). À la demande de Gwendal, réduction du balancement du bassin pendant le pivot sans canne et amortissement du dernier pas dans foulee.gd. De 66 à 42 mm entre les extrêmes à ±90°. Marche et cap préservés. Bancs sur trois corpulences, Godot 4.8 logiciel en Compatibilité et contrôle partiel en Forward+. Garder la variante pour appréciation à vitesse normale avant toute autre modification du pivot. Aucun transfert au jeu.

## Essai 09 · parcours global de marche · proposé pour revue

[Film](Revues/09/Essai09.mp4) · [Planche](Revues/09/Planche.jpg) · [Revue](Revues/09/README.md). Depuis 7bdc252, enchaînement de quatre trajets, 5,20 m, deux quarts de tour opposés, pas de 7 cm, demi-tour et arrêt. Horloge de repos commune dans pas.gd pour les trajets enchaînés. Écart maximal de position aux raccords ramené de 15,96 à moins de 0,001 mm sur 53 os et trois corpulences. Pivot 08 conservé. Godot 4.8 logiciel en Compatibilité et 27 contrôles Forward+. Les bras restent un peu raides pendant les rotations. Examiner le relâchement des épaules et des mains en mouvement. Aucun transfert au jeu.

## Essai 10 · accompagnement des bras · retenu dans l’atelier

[Pivot comparé](Revues/10/Pivots.mp4) · [Planche](Revues/10/Bras.jpg) · [Revue](Revues/10/README.md). Depuis 97c082c, trois réglages de l’inertie des bras dans foulee.gd. Premier trop ample, deuxième trop près du tissu. Le troisième conserve les appuis, le déhanchement réduit et le cap. Godot 4.8 logiciel en Compatibilité et Forward+. Aucun transfert au jeu. Suite proposée, examiner les doigts et les poignets au repos et en mouvement. La copie de rendu locale Essais/controle/Vision15 est distincte de la source Essais/Vision15. Synchroniser les scripts avant tout contrôle.

## Essai 11 · étude des mains écartée

[Étude archivée](Revues/11/README.md). La variante filmée est désactivée. Les mains du 09 sont conservées conformément au retour de Claude relayé par Gwendal.

## Essai 12 · détail selon la distance

[Comparaison et mesures](Revues/12/README.md). Réglage automatique en perspective dans humain_v3.gd. À 2,5 m les 145 682 triangles sont conservés, images identiques au plein détail. À 7 m, 32 448 triangles contre 51 174 par défaut. Appuis et raccords contrôlés. Aucun transfert au jeu.

Suite demandée dans cet ordre par Gwendal après avis de Claude. Marche clavier à vitesse réglable avec contrôle de stabilité de tête, puis genoux moins pliés et bras plus souples en gardant le pivot sobre 08 et les progrès du 10. Ensuite identités distinctes en commençant par une copie du capitaine du joueur. Conserver visage, mains et tenue du 09 pour la base. Pour les contrôles depuis AtelierHumain, exporter HOME=$PWD/Essais/controle et DISPLAY=:77 puis source "$HOME/env". Synchroniser les scripts de Essais/Vision15 vers la copie locale $V avant contrôle.

## Essai 13 · clavier · retenu en atelier

[Scène et mesures](Revues/13/README.md). Lancer clavier.tscn avec F6. Marche à huit directions, allure de 0,45 à 1,25 m/s. La tête conserve sa trajectoire à phase égale sur les deux gabarits. Limite principale, le personnage termine son pas et rassemble ses pieds avant de changer de cap. Godot 4.8 Compatibilité et Forward+ logiciels. Aucun changement dans le jeu. Suite, réduire la flexion des genoux sans compromettre les appuis.

## Essai 14 · genoux · retenu en atelier

[Planche et mesures](Revues/14/README.md). Montée du bassin plus précoce, extension de la jambe porteuse et tête plus régulière. Appuis, clavier et pivots contrôlés. Suite, assouplir les bras en marche en surveillant le tissu, puis étudier le capitaine sur copie.

## Essai 15 · coudes en marche · retenu en atelier

[Comparaison et contrôles](Revues/15/README.md). Modulation des coudes et ouverture variable des bras dans pas.gd. Les mains dégagent mieux la tunique sur les deux gabarits. Séparation continue non garantie entre les échantillons. Pivot inchangé. Suite, adapter sur copie le capitaine du joueur et son portrait propre.

## Essai 16 · capitaine du joueur · copie en atelier

[Film](Revues/16/Essai16.mp4) · [Portraits](Revues/16/Portrait.jpg) · [Marche](Revues/16/Marche.jpg) · [Protocole](Revues/16/README.md). Le capitaine reprend son propre visage et sa tenue de la bibliothèque du jeu sur les 53 os du générique. Scène autonome capitaine.tscn avec les commandes du 13 et les corrections 14 et 15. Version complète de près et dos allégé à distance. Semelles recalées de 1,832 mm. Traversée du pantalon au départ corrigée sur la copie. Godot 4.8 logiciel, contrôles Compatibilité et Forward+. Import propre et tests des deux scènes. Aucune intégration ni modification du jeu.

Pour la reprise, Essais/controle/Vision15/jeu contient aussi une copie de référence du capitaine du jeu sous art pour portrait16.gd. Les sources modifiables sont sous Essais/Vision15/jeu, avec le capitaine dans identites. Synchroniser ces scripts vers la copie de rendu. Les captures du film témoin avant correction du pantalon sont sous Essais/controle/film16 et celles du film retenu sous Essais/controle/film16final.

Prochaine passe dans les priorités de Gwendal et Claude, éprouver les transitions de détail en travelling et la stabilité de la tête à changements de vitesse, puis examiner les appuis et le contact main droite et sacoche du capitaine, notamment en pivot. Ne pas généraliser aux autres personnages. Garder un bilan unique à midi et refaire un contrôle global filmé lors de la dernière passe.

## Essai 17 · niveaux de détail · retenu pour le générique

**Consigne de Gwendal actualisée.** Toutes les prochaines passes, revues, films et planches concernent uniquement le générique. Laisser les personnages nommés en l’état, sans les tester ni les montrer. Cette consigne remplace la suite proposée au 16.

[Comparaison](Revues/17/README.md). Godot 4.8 Compatibilité et Forward+ logiciels. Hystérésis au travelling et rétablissement du détail après un changement de projection. 19 bascules évitées sur le seuil testé par gabarit. Images proches en perspective préservées. Suite, stabilité du clavier à cadence de simulation variable.

## Essai 18 · vitesse au clavier · retenu

[Profil et mesures](Revues/18/README.md). Intégration des rampes de vitesse et du temps résiduel aux contacts. Sur le parcours à changements d’allure, l’écart maximal de position des six os entre simulations à 30 et 120 Hz passe de 68,826 mm à zéro à la précision du test. La tête reste synchronisée. Deux gabarits, Godot 4.8 Compatibilité et Forward+. Suite, contrôler la fidélité du raccord du clavier au pivot 08.

## Essai 19 · pivot au clavier · retenu pour le générique

[Film des deux gabarits](Revues/19/Essai19.mp4) · [Planche](Revues/19/Planche.jpg) · [Comparaison et limites](Revues/19/README.md). Le clavier perdait l’amorce du premier appui après la marche. Raccord rétabli, amplitude du pivot sobre 08 inchangée. Écart inférieur à 0,001 mm avec la trajectoire programmée sur les 53 os. Un arrondi ajoutait 0,32 s à un quart de tour enchaîné. Les 64 couples de directions passent le contrôle. Les semelles pondérées des deux gabarits tiennent le sol sur le banc. Film produit avec film19.gd puis montage19.py, captures sous Essais/controle/film19. Godot 4.8 logiciel.

Suite exclusivement générique. Prioriser la vérification en mouvement des niveaux de détail pendant la marche, les petits changements de direction et l’arrêt à basse vitesse, puis la proximité réelle des doigts et de la tunique en marche et en pivot. Éviter toute régression du visage, de la tenue, des mains et du déhanchement réduit. Conserver les tests 17 à 19. Pour les tests sans rendu, désactiver DEST avant pilotage13.gd. Le dernier passage avant midi doit actualiser le film et la planche uniquement sur les gabarits génériques.

## Essai 20 · détail en marche · contrôle du 17

[Comparaison et relevés](Revues/20/README.md). Deux gabarits en marche, 480 mesures Godot 4.8 Compatibilité et Forward+ logiciels. Les 16 comparaisons de près sont identiques au plein détail. Aucune alternance au seuil testé et 22 333 triangles maintenus à 12 m. Pas de changement de réglage. Suite, contrôler la distance d’arrêt après un appui bref au clavier.

## Essai 21 · impulsion brève au clavier · retenu

[Profil et mesures](Revues/21/README.md). À l’allure minimale, un appui de 100 ms fait avancer le générique de 9,11 cm au lieu de 46. Le réglage de vitesse au repos s’applique au départ. 108 cas par variante, deux gabarits. Godot 4.8 Compatibilité et Forward+. Parcours 19 inchangé. Suite, contrôler les mains contre les triangles de la tunique pendant la marche et les pivots.

## Essai 22 · dégagement de la main en pivot · retenu

[Planche et mesures](Revues/22/README.md). Le contrôle des surfaces révèle six contacts entre les doigts et la tunique sur deux départs de pivot du gabarit mince. Une ouverture supplémentaire de l’épaule de 0,65° au maximum donne au moins 5,20 mm sur le banc fin. Quatre corpulences, Godot 4.8 Compatibilité et Forward+ logiciels. L’écart concerne les surfaces de pleine définition échantillonnées. Le maillage des mains, le visage et la tenue du 09 restent intacts. Les tests de marche, appuis, clavier et pivot passent. Le film 19 existant précède cette correction. film19.gd accepte désormais -- --contacts pour les mesures, sans changement du parcours filmé.

[Parcours 22](Revues/22/Essai22.mp4) et [planche générique](Revues/22/Planche.jpg). Sur les 420 images brutes comparées au film 19, seules 43 images de pivot du mince changent. Les échantillons de marche, de repos et le gabarit fort restent identiques.

## Essai 23 · main et pas de précision · retenu

[Avant et après](Revues/23/README.md). Le fondu entre repos et marche rapprochait les doigts du pan de tunique pendant les pas de 7 et 9 cm. Quinze échantillons en contact avant correction, aucun sur les 3 456 mesures après. Le plus petit écart sur les changements de cap diagonaux passe de 0,31 à 5,56 mm. Les deux gabarits ont été vérifiés en Compatibilité et Forward+ logiciels. Le réglage disparaît pour les pas de 27 cm ou plus et ne change pas le parcours du film 22.

Suite pour le générique seul, contrôler les transitions de direction pendant le freinage et la stabilité des bras en mouvement. Conserver le pivot 08, les appuis, la tête, le visage, les mains et la tenue du socle. Ne pas ajouter de fonctionnalité. Les tests de contact s’exécutent hors jeu. Essais/controle/surfaces22b est le binaire compilé de surfaces22.cpp. Pour le dernier passage, prévoir plusieurs minutes de rendu. Après avoir exporté HOME et DISPLAY et chargé le fichier env du 10, définir P=$PWD/Essais/Vision15, charger le fichier local $HOME/render19 et appeler film19 avec un dossier inédit, gl_compatibility et --tout. Puis utiliser montage19.py avec le dossier de captures, le dossier de revue et le nouveau numéro. Prévoir aussi une vue du pas court qui ne figure pas dans le trajet principal. Aucun bilan intermédiaire.

## Essai 24 · raccord des bras · retenu

[Courbes et vues](Revues/24/README.md). L’interpolation des rotations des bras réduit la variation maximale de vitesse du poignet droit de 215,7 à 25,2 mm/s sur deux intervalles adjacents de 2 ms chez le mince. Écart maximal de position de 1,07 mm. Positions de tête et de bassin conservées, 16 656 mesures main-tunique sans contact détecté. Godot 4.8 Compatibilité et Forward+ logiciels. Suite, contrôler la distance d’arrêt juste après le contact du pied avant.

## Essai 25 · freinage à la pose du pied · retenu

[Comparaison et mesures](Revues/25/README.md) · [Film générique 30,8 s](Revues/25/Essai25.mp4) · [Planche](Revues/25/Planche.jpg). Un arrêt ou virage demandé dans les 12 premiers pour cent du pas suivant le contact évite un pas superflu de 46 cm. Le réglage à 34 % limite la brusquerie verticale de la tête et conserve les appuis. Aucun contact main-tunique sur les 6 480 mesures finales. Au-delà du seuil, le pied lancé finit encore son pas. Contrôles de cadence, pivots, touches et parcours réussis avec les gabarits génériques.

Le film inclut les raccords des bras du 24, les pas courts, le freinage, un recul à 12 m et le retour au portrait. Godot 4.8 logiciel, Compatibilité pour le film, Forward+ pour les contrôles. Les compteurs du plan de distance concordent sur 150 images consécutives. MP4 décodé en entier, planche examinée. Pour le dernier passage, vérifier l’état global de cette version et les limites visuelles sans toucher aux personnages nommés. Captures locales conservées dans Essais/controle/film25 et plus25full. Les fichiers locaux render19 et plus25 définissent les fonctions film19 et plus25 pour refaire les deux prises si besoin. Utiliser des dossiers inédits et montage25.py. Aucun changement dans le jeu.

## Essai 26 · chaussure et semelle · D retenue

[Comparaison](Revues/26/Bottines.jpg) · [Variantes et contrôles](Revues/26/README.md) · [Film](Revues/26/Essai26.mp4) · [Planche](Revues/26/Planche.jpg). Gwendal signale une forme de pavé et une semelle trop épaisse. Trépointe à 7,8–8,8 mm du sol devant au lieu de 16 mm et 14,3 mm derrière. Bout abaissé, voûte dégagée, talon distinct, dessous fermé. Le tissu rentré suit la tige sans la traverser sur les 6 976 mesures à 120 Hz, avec une marge minimale de 0,615 mm. Le 25 présentait des contacts sur tous les échantillons du banc à 30 Hz. Dérive du pied d’appui inférieure à 0,001 mm. Les 420 positions et caps concordent avec le 25. Les 150 relevés de distance en Compatibilité et Forward+ logiciels concordent sous Godot 4.8. Le nouveau Bas est partagé par les deux gabarits de pas.gd. Aucun changement de l’original atelier.glb.

Suite demandée en continu, sans bilan sauf sur demande. Priorité au générique seul. Contrôler le raccord tige-mollet en flexion extrême et à distance, la ligne du bout et le déroulé sur l’avant, sans épaissir de nouveau la semelle. Conserver les appuis, le pivot sobre et les acquis du 25. Aucune intervention sur un personnage nommé. Pour les essais utiliser Essais/controle/env puis P=$PWD/Essais/Vision15 et un dossier DEST inédit. Les sources et mesures du 26 sont dans Essais/Vision15 et Revues/26. Les rendus intermédiaires sont dans Essais/controle/tem26, test26d, film26 et plus26.

## Essai 27 · raccord du cuir à distance · G retenue pour l’allègement seul

[Contrôle agrandi](Revues/27/Bottines.jpg) · [Méthode](Revues/27/README.md) · [Film](Revues/27/Essai27.mp4) · [Planche](Revues/27/Planche.jpg). Le dernier niveau perdait la semelle et remontait le pied de 7,57 à 9,74 mm. La variante G préserve deux bandes de tissu et garde les chaussures du niveau 3 à grande distance. Aucune intersection sur les 24 836 mesures des sept niveaux. Pleine définition inchangée. À 12 m les deux gabarits passent de 43 750 à 44 726 triangles, avec douze appels. Godot 4.8 logiciel en Compatibilité et Forward+, 150 relevés concordants. MP4 décodé intégralement.

Retour prioritaire de Gwendal pendant le 27, bottines ratées en diagonale, cheville tordue aux changements d’appui. Ce problème reste ouvert. Le test de surface ne qualifie pas la rotation de la cheville. Mesurer l’orientation du tibia par rapport au pied en appui et en vol, examiner la flexion et le raccord de tige en gros plan de trois quarts. Ne pas valider la marche sur la seule absence de traversée.

## Essai 28 · cheville au changement d’appui · E retenue

[Comparaison au ralenti](Revues/28/Appuis.mp4) · [Planche des chevilles](Revues/28/Cheville.jpg) · [Contrôles](Revues/28/README.md) · [Film](Revues/28/Essai28.mp4). Le genou accompagne le cap de la chaussure et le tibia tourne autour de son axe. Le pied arrière pointe légèrement vers le sol en vol pendant le rassemblement. Le haut du cuir et le tissu fléchissent ensemble. Sur les diagonales de ±45°, la torsion résiduelle maximale passe de 14,8° à 1,9°. La flexion à 2,46 s passe de 37° à 19°. Les appuis et les 420 positions et caps du parcours sont conservés. Aucun contact entre cuir et tissu sur 7 960 mesures à 120 Hz lors de quatre changements de cap. Godot 4.8 logiciel en Compatibilité et Forward+. Le contrôle visuel porte sur les deux gabarits génériques.

Suite, regarder le mouvement au ralenti dans les deux sens et de dos. Vérifier la vitesse de pose du bout après sa descente en vol et le raccord du mollet au pantalon, sans toucher à la semelle fine ni au pivot du bassin. Tenir compte du fait que les chevilles se recouvrent parfois en projection de trois quarts. Les témoins pas27.gd, foulee27.gd et temoin28.gd se trouvent uniquement dans la copie locale de rendu. Les scripts et le maillage actif sont dans Essais/Vision15. Conserver le travail continu, générique seul, sans bilan spontané.

## Essai 29 · pose de la pointe au rassemblement · z40 retenue

[Comparaison profil et dos](Revues/29/Pose.jpg) · [Ralenti ×10](Revues/29/Pose.mp4) · [Mesures](Revues/29/README.md) · [Film](Revues/29/Essai29.mp4). Le 28 ramenait le pied à plat avant de finir le dernier pas. La pointe se fixe maintenant à 92 % de ce pas et le talon finit la descente. Sur 1,84 m de marche du mince, vitesse de descente maximale de la pointe dans les 60 dernières ms réduite de 182 à 56 mm/s, avec un pic antérieur en vol augmenté de 12 mm/s. Torsion du pivot conservée sous 2°, appui stable et aucune traversée sur les 7 960 mesures cuir-tissu en diagonale. Les deux films ont été vérifiés. Godot 4.8 logiciel en Compatibilité et Forward+.

Suite, reprendre les vues arrière de la cheville et du mollet. Sur les gros plans le bord brun au bas du pantalon apparaît morcelé, surtout à l’arrière et en forte flexion. Identifier s’il s’agit d’une traversée ou d’un défaut de silhouette, comparer à tenue identique sans modifier le modèle source ni le dessin de la tenue. Conserver la tige souple du 28 et les appuis du 29. Les rendus complets du 29 sont dans Essais/controle/roule29/rendufilm19 et renducomplements25. Le générique seul reste autorisé, sans bilan spontané.

## Essai 30 · galons du mollet · variante 5 retenue

[Avant et après](Revues/30/Galons.jpg) · [Deux diagonales au ralenti](Revues/30/Diagonales.mp4) · [Revue et limites](Revues/30/README.md) · [Planche](Revues/30/Planche.jpg) · [Film](Revues/30/Essai30.mp4). Les galons décentrés disparaissaient en partie sous le pantalon. Recentrage, tissu rentré sous les liens et bord arrondi plus fin. Sur les deux lignes médianes, 57 points hors contour sur 864 avant, aucun après. Les liens restent visibles de dos et en flexion sur les deux gabarits en Compatibilité et Forward+ sous Godot 4.8 logiciel. Mêmes angles de cheville et distances cuir-tissu que le 29. Semelle, tige et mouvement conservés.

Suite, lisser la cassure du dessus de la bottine visible de profil et de trois quarts à 2,88 s dans Diagonales.mp4. Conserver la trépointe et la semelle. Les premiers essais isolés sont dans Essais/controle/bout31. Le générique seul reste autorisé. Les captures complètes du 30 sont dans Essais/controle/film30b et plus30b.

## Essai 31 · profil de la bottine · variante 9 retenue

[Avant et après](Revues/31/Bottines.jpg) · [Dix profils](Revues/31/Profils.jpg) · [Diagonales au ralenti](Revues/31/Transferts.mp4) · [Mesures](Revues/31/README.md) · [Planche](Revues/31/Planche.jpg) · [Film](Revues/31/Essai31.mp4). Le dessus du cuir arrondit la marche au-dessus des orteils. La rupture de pente en projection passe de 30,06° à 17,32° sur la rangée 60. La semelle, la trépointe, le talon et le raccord du mollet sont conservés. Aucun triangle retourné sur sept niveaux. Les 36 transferts en diagonale gardent le pied porteur à moins de 0,001 mm de sa position initiale. Contrôles sur deux gabarits en Compatibilité et Forward+ sous Godot 4.8 logiciel.

Suite, étudier la rotation rapide de la bottine libre au milieu des changements d’appui. À 135° le lacet atteint 301°/s, malgré une torsion du tibia inférieure à 2°. Comparer au ralenti les courbes expérimentales du dossier local Essais/controle/cap32. Conserver les caps, la durée de chaque transfert, le pivot sobre du bassin et le pied au sol. Le 31 reste le témoin. Les captures se trouvent dans Essais/controle/film31, plus31 et bout31/diagonales.

## Essai 32 · passage du pied libre en diagonale · réglage w retenu

[Ralenti ×10 et vitesse mesurée](Revues/32/Pivot.mp4) · [Planche avant et après](Revues/32/Pivot.jpg) · [Contrôles](Revues/32/README.md) · [Film](Revues/32/Essai32.mp4) · [Planche générale](Revues/32/Planche.jpg). La bottine se soulève avant de tourner et finit de tourner avant la pose. Même durée de 320 ms, même pied porteur, même bassin et mêmes caps. Sur les diagonales de ±135°, le pic de rotation passe de 301 à 275°/s. Torsion maximale de 1,875° sur les pivots du banc. Le clavier suit la trajectoire prévue à moins de 0,001 mm sur les 53 os des deux gabarits. Aucune traversée du cuir par le tissu aux instants mesurés. Godot 4.8 logiciel en Compatibilité et Forward+.

Suite, examiner le départ du pivot directement depuis le repos. Le bassin commence à 206 mm/s contre 0,28 mm/s après la marche. Les essais locaux dans Essais/controle/depart33 comparent cinq amorces. La variante a3 reprend le mouvement déjà validé après la marche. Vérifier la vitesse de tête au départ, les deux pieds, les mains et la tunique. Ne changer ni le pivot lancé après la marche ni sa durée. Les témoins du 32 sont dans Essais/controle/film32, plus32 et cap32.

## Essai 33 · pivot depuis le repos · amorce a3 retenue

[Comparaison à vitesse réduite](Revues/33/Depart.mp4) · [Planche du départ](Revues/33/Depart.jpg) · [Mesures](Revues/33/README.md) · [Film](Revues/33/Essai33.mp4) · [Planche générale](Revues/33/Planche.jpg). Même amorce progressive que pour le pivot après marche. Déport du bassin à 80 ms réduit de 14,8 à 5 mm. Les chevilles conservent leurs appuis, la torsion maximale depuis le repos passe de 1,846° à 1,860°. Aucune différence sur les 770 captures communes avec le 32. Le film inclut 100 images supplémentaires du départ en diagonale au clavier. Godot 4.8 logiciel en Compatibilité et Forward+.

Suite, régler le départ de marche droite qui lance le bassin à 192 mm/s. Les variantes dans Essais/controle/elan34 incluent a2, b24 et a3, à comparer sur les deux gabarits et aux trois allures. Les 12 phases respiratoires permettent de distinguer le mouvement de repos du défaut d’amorce. Le témoin est le 33. Pour le film général utiliser global33.py avec les trois dossiers produits par film19.gd, complements25.gd et film33.gd.

Puis corriger la traversée du bas de tunique par la cuisse en marche. La bordure dorée disparaît partiellement de face dès le premier pas. Sur le 33, 90 contacts parmi 284 mesures dans le banc local Essais/controle/pan35. Les essais v100 à v102 de pondération de la tunique ne montrent plus de contact sur ce premier banc. Refaire les mesures après la correction de marche, vérifier soigneusement le drapé, le repos, les doigts, la ceinture et les niveaux de détail. Ne modifier ni le dessin, ni les matériaux, ni la géométrie de près du vêtement. Les captures du 33 se trouvent dans Essais/controle/film33, plus33 et depart33/extension.

## Essai 34 · premier pas de marche · b24 retenue

[Comparaison au ralenti](Revues/34/Elan.mp4) · [Planche avant et après](Revues/34/Elan.jpg) · [Contrôles](Revues/34/README.md) · [Parcours au clavier](Revues/34/Essai34.mp4) · [Planche générale](Revues/34/Planche.jpg). Le bassin s’engage progressivement sur le premier pas. Sur les douze phases du repos, pic latéral de tête réduit de 214 à 109 mm/s. La position des pieds reste à moins de 0,001 mm du témoin. Après 540 ms à la cadence du clip les 53 os reprennent les poses du 33. Les deux gabarits ont été contrôlés à trois allures, avec les touches injectées dans Godot 4.8. Images en Compatibilité et Forward+ logiciels. La traversée du bord doré par le pantalon est confirmée, 90 contacts sur 284 avant comme après.

Suite prioritaire, reprendre les essais locaux dans Essais/controle/pan35. Sur le 34, le réglage de poids apres34/v105/g.gd avec argument 1 garde le bord arrondi. Il laisse au moins 2,09 mm au pantalon sur les 2 420 mesures de testv105_pan. structure35.gd vérifie les tableaux, dont les 50 552 triangles de près. Attention, cette version seule approche trop la main gauche du mince et la traverse sur trois mesures fines dans bras0. Les réglages v107 à v111 réintroduisent des contacts avec le pantalon. Le contrôle huit.gd avec v105 et une ouverture de l’épaule gauche de 0,8° au maximum sur le premier pas donne au moins 5,79 mm aux doigts et 2,24 mm au pantalon sur huit longueurs et quatre phases du repos. Reprendre cette piste uniquement pour le générique. Vérifier les morphologies intermédiaires, les niveaux lointains, les contacts de la ceinture et le drapé avant de retenir quoi que ce soit. Aucun changement de dessin, maillage ou matériau. Les rendus témoins sont dans Essais/controle/film34, plus34 et elan34/extension.

## Essai 35 · passage de la cuisse · variante 105 retenue

[Comparaison](Revues/35/Ourlet.jpg) · [Contrôles](Revues/35/README.md) · [Film général](Revues/35/Essai35.mp4) · [Planche](Revues/35/Planche.jpg). Le pan avant suit davantage la cuisse. La bordure dorée reste visible au premier pas, avec 0 contact sur 284 contre 90 au 34. Les trois couples de niveaux allégés contrôlés passent aussi. Le très léger dégagement de l’épaule gauche au départ évite que la main du mince traverse le tissu soulevé. Sur quatre volumes, marges minimales de 2,09 mm au pantalon et 5,07 mm aux mains. Maillage source, dessin et matériau inchangés. Les 870 relevés filmés et les mesures de cheville correspondent au 34. Godot 4.8, Compatibilité et Forward+ logiciels. Le pli central reste anguleux au profil. La ceinture perd sa continuité aux niveaux extrêmes imposés hors distance normale.

Suite, reprendre les bottines du 31 sur cette base. Étudier une lecture plus naturelle du cuir et du pli de marche à caméra fixe puis en diagonale. Préserver la semelle fine, le raccord au mollet, les surfaces d’appui et les niveaux allégés. La topologie de la copie est relevée dans Essais/controle/cuir36.

## Essai 36 · cuir des bottines · B2 retenue

[Comparaison](Revues/36/Cuir.jpg) · [Détail des choix](Revues/36/README.md) · [Diagonales au ralenti](Revues/36/Diagonales.mp4) · [Planche générale](Revues/36/Planche.jpg) · [Film général](Revues/36/Essai36.mp4). B2 dessine le quartier, le contrefort, le bout rapporté et deux plis discrets. Un patron UV sur les 1 144 sommets du cuir guide les traits. Le matériau du Bas reprend l’éclairage du pigment d’origine. Géométrie, poids, semelle et indices inchangés. Le détail s’efface avec la distance, sans différence de pixels à 7, 12 et 20 m sur les vues de contrôle. Les 10 200 mesures de cheville, les appuis et les 870 relevés du film sont identiques au 35. Godot 4.8 logiciel en Compatibilité et Forward+. Limite, les plis restent dessinés.

Suite, examiner en diagonale le déplacement latéral du genou par rapport à la bottine. Les essais isolés dans Essais/controle/axe37 comparent p10 (témoin), des ouvertures fixes et les séries d à i. Les ouvertures fixes changent aussi la marche et sont à écarter. La variante h5 dépasse de 0,000003 mm le seuil de dérive du banc appuis31. La piste i5 conserve la marche et réduit le pic de vitesse latérale du genou dans le repère du pied en pivot de 169 à 124 mm/s. Le banc de 2 420 distances de pantalon reste sans contact. Comparer les vues en mouvement, vérifier appuis, tissu et transitions avant toute décision. Aucune variante de genou intégrée au 36.

## Essai 37 · alignement au changement d’appui · I5 retenue

[Comparaison au ralenti](Revues/37/Genou.mp4) · [Planche](Revues/37/Axe.jpg) · [Contrôles](Revues/37/README.md) · [Film général](Revues/37/Essai37.mp4) · [Planche générale](Revues/37/Planche.jpg). La direction de flexion du genou est guidée dans le repère du pied, uniquement en pivot sur le générique. Sur six caps et deux volumes, le déport latéral maximal passe de 23,01 à 17,59 mm et le pic de vitesse de 169 à 124 mm/s. La correction est discrète de face, surtout visible de dos sur la jambe chargée. Les 272 images de marche et 28 de repos du premier parcours restent identiques. Les 9 104 poses de raccord sur quatre volumes passent. Dérive maximale de semelle en diagonale de 0,000841 mm. Aucun contact sur les bancs cuir, tunique et mains. Les 870 relevés filmés coïncident avec le 36. Godot 4.8 logiciel en Compatibilité et Forward+. La tige paraît encore raide en flexion.

Suite, étudier les plis du cuir pendant le déroulé. Dans Essais/controle/plis38, patron.gd encode le côté dans le signe de la hauteur UV. sign.gd vérifie les sept niveaux. Les essais de vues.gd dans le dossier puis b, c, d et e testent le dessin et l’intensité du pli. La première série coupe la couture du quartier. E à 0,75 suit le cou-de-pied. Le prototype pilote charge la ressource et le shader sur une copie de la marche du 37. Le calcul local de dynamique.gd correspond à la mesure globale de val.gd sur 10 200 angles à moins de 0,000001 en coefficient. Les douze rendus de pilote/revoir.gd correspondent au réglage E2. Vérifier mouvement, côté gauche et côté droit simultanés, absence d’effet à distance, maintien des appuis et des poses avant de retenir cette piste. Le banc film.gd compare axe37/i5 puis plis38/pilote avec 160 images chacun dans plis38/mouvement.

## Essai 38 · plis de flexion · E2 retenue

[Comparatif au ralenti](Revues/38/Plis.mp4) · [Planche des plis](Revues/38/Plis.jpg) · [Appuis opposés](Revues/38/Appuis.jpg) · [Contrôles](Revues/38/README.md) · [Film général](Revues/38/Essai38.mp4) · [Planche générale](Revues/38/Planche.jpg). Le dessin du cou-de-pied se creuse entre 4 et 24° de flexion et s’atténue au retour au sol. L’intensité E2 à 0,75 laisse la couture du quartier lisible. Le matériau partagé reçoit une paire de coefficients par gabarit. Les 10 200 mesures de référence et le contrôle de chaque côté en Compatibilité puis Forward+ passent. Maillage, appuis et poses inchangés. Dès 7 m, les pixels du banc de distance sont identiques au témoin. Les plis modulent le dessin sans changer le contour. Le bord supérieur du cuir reste trop droit et paraît mince de profil.

Suite, examiner les essais locaux dans Essais/controle/tige39. tester.gd et bord dessinent un retour de cuir, avec le réglage A2 à 0,36. haut.gd et testerB.gd éprouvent cinq découpes du bord. B2 baisse les côtés de 4 mm au maximum et remonte légèrement devant. Les 7 960 mesures cuir et tissu donnent au moins 1,10 mm de marge sur B2 avec les poses du 37, identiques au 38. Aucun retournement relevé par niveaux.gd. Le dossier pilote reprend B2 avec le liseré A2. Ses douze captures correspondent à testerB.gd. Le banc film.gd compare plis38/pilote à tige39/pilote dans mouvement. Vérifier les séquences en mouvement, les appuis, les contacts sur les différents niveaux et les rendus de loin avant de retenir cette piste. Aucune modification du bord dans le 38.

Pause demandée par Gwendal. La livraison à Claude porte sur le 38 validé. Les prototypes du 39 restent locaux.
