# Capitaine du sambouk · vue V à Aden

Le capitaine réutilise le squelette MakeHuman à 53 os déjà présent dans humain_v2.glb. Ses 53 matrices de liaison sont identiques à celles du maître Humain V3, étude 15. Les deux clips communs sont échantillonnés dans Godot à partir de cette étude, avec ses corrections de mains et d’appuis. La marche boucle en 48 poses sur 1,08 m. Le repos est une pose fixe. Les crédits du corps et de la capture de marche figurent dans [la notice du modèle commun](../../../credits/rimbaud-v2.md).

Cette étape adapte la tenue et le portrait de l’atelier 21 à ces mouvements. Elle conserve la silhouette simplifiée pour l’ombre au sol. La caméra choisit le dos léger en vue arrière et la tenue complète de profil ou de face. Les deux maillages partagent le squelette et le matériau. La scène de Zeila reste inchangée.

[Comparaison sur le quai](quai.jpg) à caméra fixe. Les deux dernières colonnes sont des angles de contrôle face au personnage. La vue du joueur est de dos.

Depuis la racine du projet importé avec Godot 4.8, lancer `godot --headless -s docs/atelier/capitaine/appuis.gd` pour mesurer la dérive de la cheville durant la partie à plat du pas en ligne droite. Le test échantillonne 241 poses et ne couvre ni les virages ni les freinages.

Pour comparer la vue V en Compatibilité, lancer `DEST=/tmp/cap- godot --rendering-method gl_compatibility -s docs/atelier/capitaine/banc.gd`. Le banc alterne l’ancienne silhouette et le capitaine articulé dans une scène fixe déjà chargée. Il mesure le coût en marche sur place après quatre images de chauffe, sur douze images par passage. Il ne mesure pas le premier chargement du personnage.

## Essai du 23 décembre · [vue V avant et après](vue-v.jpg)

Sur Mesa llvmpipe en Compatibilité à 1280 × 720, au repère vue_marche, recul 0,59375, l’ordre A B B A donne 3,46 / 3,58 / 3,74 / 3,83 i/s. Les deux séries se chevauchent. Les appels de dessin restent à 101 et les primitives visibles passent de 511 360 à 513 096. Ce test court ne démontre ni un gain ni la cadence du Latitude. La dérive maximale des chevilles en appui à plat vaut 0,089 mm en simulation. Les quatre ressources ajoutées pèsent 641 644 octets au total.

## Seconde passe du 23 décembre · [comparaison des poses](mouvement.jpg)

La première ligne montre 154bacd. Les deux suivantes reprennent les mêmes caméras et les mêmes phases dans les deux moteurs. Le script portrait.gd utilise la variable DEST comme préfixe de sortie dans une copie de test. Il enregistre sept vues dont quatre figurent sur la planche.

Les deux maillages opaques utilisent le canal alpha de la couleur des sommets comme masque. Les valeurs sur 255 sont 25 pour les iris et reflets, 51 pour les sourcils, 76 pour la besace et son fermoir, 102 pour le pan du turban, 127 pour la futa et 255 ailleurs. Conserver ces groupes pendant les réexports. La phase du pas pilote le mouvement par instance. Le regard reste fixe au repos. Le tissu suit une déformation simple sans calcul de collision.

Les deux maillages passent ensemble de 595 523 à 596 609 octets. Au même banc, le capitaine historique puis la seconde passe puis la seconde passe puis le capitaine historique donnent 3,83 / 3,73 / 3,76 / 3,73 i/s, toujours à 101 appels. Le banc compare le personnage historique à la version finale. Il ne mesure pas isolément le coût des retouches entre les deux planches. En Forward+ logiciel, le portrait isolé se ferme normalement. La scène entière a dépassé 120 s après les captures, y compris lors de l’essai témoin sans le nouveau personnage.

## Vue de dos · [avant et après en Compatibilité](dos.jpg)

Les deux premières colonnes montrent le modèle isolé et la troisième un recadrage identique en vue V dans Aden. Le sommet des manches est arrondi, le gilet épouse mieux le dos et une bande de cuir continue passe sur l’épaule. Seule la ressource de dos change. La transition vers le modèle complet, moins arrondi aux épaules, reste à surveiller en pivotant.

Le dos passe de 4 144 à 6 062 triangles et de 72 899 à 100 786 octets. Un essai intermédiaire à 6 886 triangles a été écarté. Les quatre vues de contrôle de epaule.gd passent dans les deux moteurs. Le test de marche mesure 0,089 mm de dérive à plat.

Dans une copie de test, définir DOS_AVANT avec le chemin absolu du capitaine_dos.res de 53e16a1 et DEST avec un préfixe de capture. Lancer bancdos.gd en Compatibilité. Le test remplace le maillage après chaque pose témoin, ce qui ajoute un coût de changement au témoin. Les quatre passages sur llvmpipe donnent 3,56 / 3,59 / 3,71 / 3,01 i/s avec 101 appels de dessin et 513 096 puis 515 014 primitives. La dispersion et le changement de ressource empêchent de conclure à un gain de cadence.

## Coudes fermés · 23 décembre au soir

Au trot et à la course, la manche et son revers se séparaient au coude et on voyait l'intérieur du bras. `coudes.gd` pose une boule de tissu au centre exact de chaque coude : elle ne bouge pas quand le bras se plie, donc elle bouche la manche à toutes les allures. Le bas de la chemise, qui traversait le gilet quand le buste tourne, est rentré sous la ceinture.

- `godot --headless -s docs/atelier/capitaine/coudes.gd` : à relancer seulement si les deux modèles sont refaits (il refuse un modèle déjà fermé).
- `DEST=/tmp/coudes.png godot --rendering-method gl_compatibility -s docs/atelier/capitaine/coudes_vue.gd` : planche de contrôle, dix poses sous trois angles. **À refaire pour tout personnage qui court** (prochain capitaine, Rimbaud).
- Coût : 336 triangles de dos, 576 de face, aucune image, aucune matière en plus.
