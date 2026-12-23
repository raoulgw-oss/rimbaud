# Constantin Righas au quai d’Aden

Claude relevait un visage de poupée et une moustache peinte (6,5/10). Le portrait du jeu guide les proportions. Les [références de pilosité](../../../../credits/aden-righas.md) guident le sens des mèches. Le modèle conserve la pose MakeHuman assise sur la malle, les deux mains sur les genoux.

## Comparer

- [Visage de face, de trois quarts et de profil](Visage.jpg). À gauche la version précédente, à droite la reprise. Arcades, pommettes et mâchoire remodelées, fibres des sourcils, moustache en volume sous les ailes du nez. La paupière supérieure accompagne le clignement.
- [Silhouette, recul à cinq mètres et nuque](Quai.jpg). Même ordre. Le col entoure la nuque et les revers bordent maintenant l’ouverture de la chemise.
- [À bord du sambouk](Pont.jpg). Quatre vues après correction en Compatibilité, depuis le pont et le long du bastingage.
- [Quatre instants du clignement](Paupieres.jpg). De gauche à droite puis de haut en bas. Test à temps imposé dans une copie du shader en Compatibilité, recadré sur les yeux.

Les deux comparatifs viennent de la scène isolée sous Godot 4.8, Forward+ logiciel, 2560 × 1440, six caméras identiques avant et après. Planches recadrées ou réduites. Contrôle distinct en Compatibilité à 1600 × 900.

## Intégration

Importer ensemble `righas.glb` et `righas.gdshader`. Le modèle proche passe de 123 422 à 157 738 triangles sur quatre surfaces. La version intermédiaire en comptait 191 892. Le modèle lointain et les seuils de distance sont inchangés. L’écart minimal calculé entre main et genou est de 1 mm de chaque côté.

À vérifier en jeu sur le quai et sur le pont, en particulier la lisibilité du regard à distance, la transition au lointain et le coût du modèle proche. La coiffure reste assez régulière sur la nuque. Pas de mesure sur le Latitude.
