# Cowasjee · regarder et parler

[Captures Godot 4.8 en Compatibilité](comparaison.jpg). Ancien modèle au repos à gauche, même modèle en parole à droite. Première ligne de face, deuxième à 32°. Pose neutre de face inchangée au pixel près. Contrôle complémentaire sous Forward+ logiciel avec correction de la conversion en espace linéaire.

Dans Aden, appeler regarder("cowasjee","joueur") puis parler("cowasjee",true). À la sortie, parler("cowasjee",false) et regarder("cowasjee",""). La direction est prise à l’appel. Le regard tourne la tête jusqu’à 46° de chaque côté. Pour une cible derrière le personnage, conserver un pivot du corps au-delà de cette limite en attendant les pas. Éviter de tourner aussi la racine pendant le dialogue, sous peine de doubler la rotation. Le retour au repos coupe les mises à jour. Aucun changement des voix. La bouche suit une cadence simulée avec pauses, sans analyse audio.

Les deux scripts texte sont à copier en .gd hors du projet. ordres.gd lance la scène du port avec deux instances à l’échelle du jeu pour le sujet parlant. paire.gd prend les vues avec la variable DEST comme préfixe, via godot --path . -s /chemin/paire.gd. Essai de regard à 45°, retour à moins de 0,002°, ouverture nulle sur le témoin. Le test ne couvre pas les interactions du jeu complet. La marche du personnage et les gestes restent à raccorder.
