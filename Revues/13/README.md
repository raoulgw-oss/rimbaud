# Essai 13 · Conduite au clavier

Ouvrir Essais/Vision15/jeu dans Godot 4.8, sélectionner clavier.tscn et lancer la scène avec F6. Flèches, ZQSD ou WASD pour huit directions par rapport à la caméra. Maintenir la direction pendant le pivot. Utiliser + et − pour ajuster la vitesse de croisière de 0,45 à 1,25 m/s par incréments de 0,10 m/s avec saturation. La caméra suit le déplacement au sol.

Le contrôleur prolonge la marche à chaque appui et conserve la longueur de pas de 46 cm. Il fait varier la cadence. Relâcher ou changer de cap termine le pas engagé puis rassemble les pieds avant un éventuel pivot 08. Le freinage peut donc durer jusqu’à deux temps de pas. Aucun obstacle ni collision du jeu dans cette scène.

[Planche](Clavier.jpg) à 2,5 pas, parcours programmé à gauche et clavier à droite. Deux gabarits. Les quatre paires de captures brutes ont les mêmes pixels dans chaque moteur. [Compatibilité](compatibilite.txt) et [Forward+](forward.txt), Godot 4.8 logiciel. Lancer pilotage13.gd avec -s et DEST défini vers un dossier existant pour enregistrer les captures. Les événements clavier sont injectés dans Godot. Pas de test de confort physique sur Latitude.

Sur 1 980 positions à phase égale, écart maximal de l’os de tête inférieur à 0,001 mm sur 4,60 m aux trois allures. La fréquence des oscillations varie avec la cadence. Le second contrôle couvre une rotation de 90°, l’accélération, les deux limites et l’arrêt. Les maillages, matières et animations sont inchangés. Performances matérielles non mesurées.
