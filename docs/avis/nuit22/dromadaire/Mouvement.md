# Dromadaires au repos · regard et chasse-mouches

[Comparaison à temps égal](Mouvement.jpg) · [Trois instants du même geste](Fouet.jpg)

La [photo de Nuweiba par Florian Prischl](https://commons.wikimedia.org/wiki/File:Camelus_dromedarius_in_Nuweiba.jpg) sert de repère pour l’attache de la queue et l’axe du museau. [Crédits](../../../../credits/aden-dromadaire.md). Le rythme du mouvement est une interprétation. Les deux bêtes conservent le bât et les ballots validés.

Au mouvement existant du cou s’ajoute une rotation de la tête autour de la nuque. La queue pivote sous la croupe, puis la touffe suit avec un léger retard. L’ombre reçoit les mêmes rotations. Le masque précédent déplaçait aussi certains sommets de la patte arrière jusqu’à 70 mm et du pied jusqu’à 11 mm sur le modèle source. Le nouveau masque exclut les quatre pieds et les jarrets.

Contrôles géométriques isolés sur le maillage source, avant compression dans Godot

- Queue, 420 poses à intervalles de 50 ms. Aucune inversion détectée sur les 474 triangles concernés.
- Nuque, 500 phases. Aucune inversion détectée sur les 3 659 triangles de transition mesurables. Les 136 triangles de surface initiale quasi nulle sont exclus.
- Ces contrôles portent sur les rotations ajoutées et ne garantissent pas l’absence de collision à toutes les phases.

Les vues du marché isolent la première bête. Passants et seconde bête masqués pour la comparaison. Godot 4.8, Forward+ logiciel en 2560 × 1440, images réduites pour les planches. Contrôle complémentaire en Compatibilité à 1440 × 810. Aucune mesure sur le Latitude.

La colonne de gauche montre b0f8331, celle de droite la retouche. La séquence arrière couvre 0,6 seconde par pas de 0,3 seconde. Les sept contrôles automatisés, dont le trajet de 589 images simulées, se terminent sans échec.
