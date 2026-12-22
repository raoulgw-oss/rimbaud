# Humain commun V3 · étude 09

Atelier de contrôle hors jeu dans Godot 4.8 Compatibilité. Le soleil, la brume et la lumière ambiante reprennent les réglages extérieurs de art/ports/aden/aden.gd. Fond et sol neutres. Éclairage par sommet, matériau unique, aucune texture. Les deux identités sont des sculptures témoins du même maillage. Les portraits nommés du jeu demeurent intacts.

Dans Blender 4.3.2 ouvrir source/Humain-V3.blend. Corps, masqué, reste le patron complet. La peau visible et les autres éléments utilisent la clé Fort (0 à 1). La clé VisageB se règle en même temps sur Humain.001, Portrait, Cheveux et Moustache. Dans Godot, ajuster(volume), visage_b(actif) et configurer_pilosite(cheveux,moustache) pilotent chaque instance après ajout à la scène. Deux clips dans cet atelier, repos et marche.

Pour reconstruire dans une copie, se placer ici et lancer
`blender -b ../Humain53/Adulte.blend --python-exit-code 1 -P patron.py`.
Le dossier source doit exister avec son fichier .gdignore. Créer rendus avant les captures. Importer le GLB dans Godot puis ouvrir studio.tscn. Les portraits sont cadrés à 1,50 m de l'axe du personnage, angle vertical 17°. Les vues en pied utilisent une projection orthographique.

Pour la mesure, utiliser Godot en Compatibilité, sans synchronisation verticale ni cadence fixe, avec `--resolution 1280x720 -- --mesure`. Deux instances en marche, une de chaque corpulence et de chaque identité. Vingt images de chauffe puis cent intervalles entre fins de rendu. La mesure inclut la fenêtre et le sol. Elle ne permet pas de déduire la cadence du jeu.

Mesure de l’étude 09 dans cet atelier avec Godot 4.8, OpenGL Compatibilité, Mesa 25.0.7 llvmpipe LLVM 19.1.7, processeur seul, 4 cœurs alloués, MSAA 2×, aucune limite de cadence, deux personnages en marche sans moustache. Moyenne 2,49 i/s, médiane 340,2 ms, 95e centile 724,7 ms. Un passage, aucun relevé matériel Latitude ni comparaison de performance directe avec l’étude 08.
