# Capitaine du sambouk · vue V à Aden

Le capitaine réutilise le squelette MakeHuman à 53 os déjà présent dans humain_v2.glb. Ses 53 matrices de liaison sont identiques à celles du maître Humain V3, étude 15. Les deux clips communs sont échantillonnés dans Godot à partir de cette étude, avec ses corrections de mains et d’appuis. La marche boucle en 48 poses sur 1,08 m. Le repos est une pose fixe. Les crédits du corps et de la capture de marche figurent dans [la notice du modèle commun](../../../credits/rimbaud-v2.md).

Cette étape adapte la tenue et le portrait de l’atelier 21 à ces mouvements. Elle conserve la silhouette simplifiée pour l’ombre au sol. La caméra choisit le dos léger en vue arrière et la tenue complète de profil ou de face. Les deux maillages partagent le squelette et le matériau. Le visage ne dispose pas encore de mouvements des yeux. Le pan du turban, la sacoche et le pagne suivent les os, sans simulation de tissu. La scène de Zeila reste inchangée.

[Comparaison sur le quai](quai.jpg) à caméra fixe. Les deux dernières colonnes sont des angles de contrôle face au personnage. La vue du joueur est de dos.

Depuis la racine du projet importé avec Godot 4.8, lancer `godot --headless -s docs/atelier/capitaine/appuis.gd` pour mesurer la dérive de la cheville durant la partie à plat du pas en ligne droite. Le test échantillonne 241 poses et ne couvre ni les virages ni les freinages.

Pour comparer la vue V en Compatibilité, lancer `DEST=/tmp/cap- godot --rendering-method gl_compatibility -s docs/atelier/capitaine/banc.gd`. Le banc alterne l’ancienne silhouette et le capitaine articulé dans une scène fixe déjà chargée. Il mesure le coût en marche sur place après quatre images de chauffe, sur douze images par passage. Il ne mesure pas le premier chargement du personnage.

## Essai du 23 décembre · [vue V avant et après](vue-v.jpg)

Sur Mesa llvmpipe en Compatibilité à 1280 × 720, au repère vue_marche, recul 0,59375, l’ordre A B B A donne 3,46 / 3,58 / 3,74 / 3,83 i/s. Les deux séries se chevauchent. Les appels de dessin restent à 101 et les primitives visibles passent de 511 360 à 513 096. Ce test court ne démontre ni un gain ni la cadence du Latitude. La dérive maximale des chevilles en appui à plat vaut 0,089 mm en simulation. Les quatre ressources ajoutées pèsent 641 644 octets au total.
