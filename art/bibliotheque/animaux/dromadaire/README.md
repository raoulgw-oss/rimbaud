# Dromadaire

Le modèle debout provient de art/ports/aden/dromadaire.glb. Hauteur mesurée dans Godot avec le bât 2,53 m, emprise 2,91 × 1,42 m. L’origine est au sol sous le corps, avec les appuis à moins de 3 mm du sol avant animation. Échelle commune de 1 m par unité.

Dromadaire.modele() partage le maillage entre les ports et les ombres d’Aden. Dromadaire.matiere(nuance) partage le shader et le tissu, avec un matériau individuel pour les gestes et la robe. Les trajets, la poussière et les ombres restent gérés par le port. La variante couchée de Zeila conserve son maillage repos.res et passe par la même fonction de matière.
