# Marche en Compatibilité · premier lot Zeila

Godot 4.8, OpenGL 3, llvmpipe logiciel, 1280 × 720, détail. Copie isolée du jeu, moteur témoin fc3e8ee. Les cadences dépendent fortement du processeur. Le Latitude reste à mesurer.

## Diagnostic dans le jeu

Script mesure_marche.gd de Claude (5793817), à l’arrêt puis en marche durant quatre secondes chacun, rotation durant trois secondes. Les durées plafonnées par le contrôleur font varier le chemin parcouru selon la cadence. Le test signale en quittant un CanvasItem et 76 instances non libérées, origine non établie.

| Repère | Arrêt i/s | Marche i/s | Rotation i/s | Pire image en marche | Pic en marche |
|---|---:|---:|---:|---:|---:|
| Aden, passerelle | 2,0 | 2,5 | 2,6 | 541 ms | 488 k |
| Aden, Saïd | 3,1 | 3,6 | 3,8 | 459 ms | 473 k |
| Zeila, barque | 2,5 | 3,0 | 3,3 | 469 ms | 519 k |
| Zeila, Abdi | 3,0 | 3,8 | 3,4 | 313 ms | 414 k |

## Isolement de la cause

Depuis la barque, retirer le dromadaire couché économise 56 645 primitives et celui debout 3 494. Désactiver uniquement leur projection d’ombre économise zéro à cet endroit. Une première tentative limitait aussi les boiseries. Rejetée après comparaison de la plage et de l’arrivée, elle changeait respectivement 1 378 et 2 339 pixels.

La variante retenue donne aux deux dromadaires une portée de 52 m avec 2 m de marge. Elle conserve les modèles et les ombres de près. Les boiseries restent en place. Aucun réglage global de qualité ne change.

## Comparaison contrôlée sur la plage

Le script trajet.gd.txt rejoue douze positions de caméra identiques, horloge de simulation figée, dans la scène seule. Alternance témoin, correctif, correctif, témoin. Les temps moyens par passage sont de 333,0 / 248,1 / 286,7 / 380,4 ms par image. La moyenne passe de 356,7 à 267,4 ms (−25 %), les primitives moyennes de 484 618 à 422 698 (−12,8 %). La dispersion est forte. Deux passages par état ne permettent pas d’extrapoler au jeu complet.

Au repère arrivee_bateau, 455 813 → 395 674 primitives. Les six PNG sont identiques octet pour octet. Les dix autres positions sur les deux axes de rue ont les mêmes empreintes avant et après. Les autres angles restent à contrôler sur la machine cible.

Pour reproduire, copier les deux .gd.txt en .gd à l’extérieur du projet puis exécuter depuis le jeu importé. Le premier script nécessite la version modifiée, le second s’exécute séparément sur les deux versions en changeant le préfixe.

```sh
godot --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy -s "$t/trajet.gd"
godot --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy -s "$t/cadrages.gd" -- "$t" apres
```

La cadence de simulation fixe synchronise les gestes. Le chronomètre utilise le temps réel entre rendus. Le test de Claude dans le jeu complet reste à refaire après intégration.
