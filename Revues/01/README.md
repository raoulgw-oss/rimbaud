# Marche V3 · essai 01

Étude 15 dupliquée, banc docs/atelier/foulee, Godot 4.8 stable 6b1d9928d, Compatibilité Mesa llvmpipe. Les planches Marche.jpg et Angles.jpg comparent chaque instant à cadrage constant, gabarit mince en haut et fort en bas. Le témoin utilise les scripts du banc. Le fichier essai01.patch isole les changements sur humain_v3.gd. Le GLB de 6 852 468 octets et 147 858 triangles indexés reste identique, un matériau source. Aucun nouvel actif externe.

Le témoin fait avancer le poignet droit avec le pied droit. Un premier réglage de signe erroné accentuait ce défaut (rejet/). Le réglage proposé inverse le balancement, décale la flexion du coude et accompagne l’épaule avec la colonne. À 0,54 puis 1,08 s, le pied droit se trouve à −230 puis +230 mm en Z local. Le poignet droit passe de −132 puis +175 à +142 puis −92 mm chez le mince, de −123 puis +178 à +141 puis −80 mm chez le fort. Les logs poses.log donnent le gabarit et le huitième de cycle depuis 0,54 s, puis les coordonnées Z en mm du pied droit, des poignets droit et gauche et des épaules droite et gauche.

Les fichiers appuis.log sont identiques sur les six parcours et trois réglages de corpulence. Dérive maximale 0,000989 mm, pénétration maximale 0,000232 mm sur les semelles liées rigidement aux os. Ni déformation fine ni contact sur le quai vérifiés. Le genou reste fléchi au passage et le buste encore en retrait. Suite proposée, revoir la flexion en conservant ce contre-balancement. Latitude, temps d’image et appels de dessin non mesurés.

Depuis AtelierHumain, avec la copie importée, relancer la variante avec bash Essais/rendu.sh apres puis bash Essais/planches.sh. Le témoin reste dans avant/.
Contrôle complémentaire Godot 4.8 Forward+ sur llvmpipe, 12 captures de la variante, coordonnées identiques dans controle-vk.txt et apres.txt.
