# Humain V3 · premier essai de transitions

[Marche et pivot](marche.jpg) sur deux corpulences. [Pigment](pigment.jpg) en Compatibilité, Forward+ initial puis corrigé. Le calcul des couleurs reste au sommet. Différence nulle sur la capture de référence Compatibilité du premier pas.

Le module art/bibliotheque/personnages/foulee.gd calcule un trajet local, sol horizontal, origine nulle et avant +Z. Le parent positionne et oriente le personnage. La distance commande le nombre de pas (46 cm maximum). Le pivot final accepte un angle signé en radians. Le jeu reste inchangé. Aucun ordre de scène branché à ce stade. Le modèle Cowasjee doit encore recevoir ses propres poids de vêtement et appuis de canne.

## Reproduire

Prendre une copie du [projet Vision15](https://github.com/raoulgw-oss/rimbaud/tree/3740eb1e1ef128bbb8858976977a3e2f6fbe3607/Relais/Vision15) hors du jeu. Depuis la racine du dépôt avec V défini comme chemin absolu de cette copie et GODOT comme chemin de Godot 4.8, exécuter sous Bash

```
D=docs/atelier/foulee
cp art/bibliotheque/personnages/foulee.gd "$V/jeu/"
for f in pas.gd humain_v3.gd pigment.gdshader; do cp "$D/$f.txt" "$V/jeu/$f"; done
for f in test.gd vues.gd; do cp "$D/$f.txt" "$V/$f"; done
"$GODOT" --headless --path "$V/jeu" --import
"$GODOT" --headless --path "$V/jeu" -s "$V/test.gd"
for m in gl_compatibility forward_plus; do
 DEST="$V/$m" "$GODOT" --path "$V/jeu" --rendering-method "$m" -s "$V/vues.gd"
done
```

Six parcours × trois corpulences, 31 instants par pas, 44 sommets par semelle. Contrôle du pied le plus stable sur chaque pas, pénétration et pose finale. Dérive maximale mesurée sous 0,001 mm sur ce banc. Les sommets suivent la transformation rigide du pied. Ce test ne couvre ni le terrain du quai ni la déformation réelle de chaque sommet, les collisions ou le rythme sur Latitude. Le shader reste indépendant de la lumière du port.

## Seconde passe · [pivot](pivot.jpg)

L’orientation du bassin accélère pendant un pas et freine sur le dernier. La tête prend de l’avance avant le buste. Le test tete.gd.txt mesure le plus grand angle entre deux orientations successives de la tête dans le repère du parcours. Sur le demi-tour de 180°, la pointe passe de 19,71° à 14,34° à 10 échantillons/s, de 6,85° à 4,94° à 30 et de 3,47° à 2,47° à 60. Cadences simulées, sans mesure du débit graphique. Tester en remplaçant test.gd par tete.gd et vues.gd par pivot.gd dans les commandes de copie et de lancement. La première planche marche.jpg documente la passe précédente.

Le transfert latéral pourrait encore être assoupli. Tester les poses du vêtement au pivot sur chaque personnage avant de raccorder le module à la scène.
