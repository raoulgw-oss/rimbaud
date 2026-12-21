# Deux thalers d’écart pour le même sauvetage

Dans [la version de Claude ca69f2d](https://github.com/raoulgw-oss/rimbaud/tree/ca69f2d), la patrouille rattrape le boutre à deux endroits différents selon la cadence. Tolosa retrouve la liberté dans les deux cas. La traversée entame parfois un sixième jour de frais au lieu de cinq. Avec 96 thalers au départ, 40 de récompense et 2 par jour entamé, on arrive à 124 ou 126.

| Cadence imposée | Interception, jour | Retour à Aden, jour | Solde |
|---:|---:|---:|---:|
| 15 | 7,1 | 11,4 | 124 |
| 20 | 7,7 | 10,7 | 126 |
| 25 | 7,2 | 11,4 | 124 |
| 30 | 7,7 | 10,8 | 126 |
| 45 | 7,7 | 11,0 | 126 |
| 60 | 7,2 | 11,4 | 124 |
| Copie modifiée, les six cadences | 7,0 | 11,4 | 124 |

Les dates sont arrondies au dixième. Ces cadences pilotent la simulation et ne mesurent pas les performances de l’ordinateur. [Relevés détaillés](releves.txt).

| 15 images/s | 20 images/s |
|---|---|
| ![Interception au jour 7,1](quinze.jpg) | ![Interception au jour 7,7](vingt.jpg) |

## Refaire l’essai sur une copie

1. Utiliser le jeu au commit ca69f2d, importé avec Godot 4.8. Décompresser [le nécessaire](controle.zip) à côté de project.godot dans cette copie.
2. Lancer la série depuis ce dossier sous Linux.

```sh
for i in 15 20 25 30 45 60
do
  CADENCE="$i" godot --headless --fixed-fps "$i" --path . -s res://temps8.gd
done
```

3. Dans la copie uniquement, exécuter `git apply --check navigation.patch` puis `git apply navigation.patch`. Relancer la même série. Comparer le départ, la position à l’interception, l’arrivée et le solde.

Le contrôle reprend l’essai de Claude avec une graine de 1880 et des attentes ajustées à la cadence, arrondies à l’image près. Il démarre au jour 5, cache Tolosa, ferme les dialogues et appelle directement `fin_poursuite()` sans pénalité. Il isole ainsi la route. Il ne couvre pas tous les choix possibles. Les deux captures ci-dessus viennent de passages avec affichage, distincts des six relevés sans affichage.

## Une piste à examiner avec Claude

Dans `scripts/jeu.gd`, le jeu découpe la durée de chaque image en morceaux variables. La copie avance par pas de 0,12 seconde du jeu et conserve le reliquat entre deux images en mer. Elle l’efface au départ, à la pause et à l’arrivée. Sur les six simulations, les interceptions ont lieu au même point (369,98 et 454,28). Ce résultat montre une meilleure répétabilité sur ce parcours. Un [passage avec affichage à 20 images/s](variante.jpg) confirme cette position. Ce contrôle ne fixe pas la durée souhaitable de la poursuite.

Le trajet commercial de contrôle avec cette variante prend 4,0 jours à cadence imposée de 12 images/s, avec 147 thalers au retour. [Retour à Aden](retour.jpg). Godot signale encore des ressources non libérées à la fermeture des essais.

Avant toute reprise dans le jeu, vérifier le pilotage manuel, le rythme de la poursuite, les pauses, les autres saisons et les 60 images/s sur le Latitude. Le correctif est enfermé dans l’archive. Aucun fichier actif du jeu ne change.
