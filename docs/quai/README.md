# Descendre à terre à Aden

Scène de Claude à la révision c56cb81, avec les calques et les coordonnées ci-dessous chargés sur une copie locale dans Godot 4.8. Les captures montrent la détection des portes. Les marchandises, les textes et le déclenchement de quête restent du ressort du jeu.

![Le capitaine devant Saïd](echoppe.jpg)
![Le capitaine chez Bardey](bardey.jpg)

## Repères pour quai.gd

Quatre plans de 1600 × 720, coin supérieur gauche à (0, 0). Défilement horizontal de 0 à 320 pour un écran de 1280 × 720. Conserver l’ordre actuel, fond à 0,30, façades et sol à 1, premier plan à 1 devant le capitaine. Les pieux peuvent défiler à 1,08 si le déplacement supplémentaire est compensé aux bords.

| Entrée | Zone dans le monde | Position testée des pieds |
| --- | --- | --- |
| echoppe, à gauche | Rect2(332, 381, 110, 173) | (387, 580) |
| bardey, à droite | Rect2(1185, 386, 114, 168) | (1242, 580) |

Les deux portes sont inversées par rapport aux positions provisoires. Fixer sol_haut à 554 et sol_bas à 674. La marge de 10 px de quai.gd place les pieds entre 564 et 674. La porte centrale reste fermée. Dans la vue de gauche, les pieux masquent le début de l’aide. Dessiner l’aide au-dessus du premier plan (z_index 11) et préférer un texte court.

## Capitaine

Dans art/personnages, huit poses par bande, pieds alignés sur le bord inférieur. Le code divise déjà la largeur par huit. Le profil de 100 × 128 px laisse de la place aux grandes enjambées. Face et dos font 64 × 128 px. Le repos est une seule image de 64 × 128 px. Hauteur à l’écran de 123 à 150 px.

[Profil](profil.jpg) · [De dos](dos.jpg) · [De face](face.jpg)

Les commandes haut et bas ont été vérifiées via des cibles de déplacement. Les deux zones de proximité sont reconnues. Les liaisons avec le marché et la quête restent à vérifier après intégration. Godot signale aussi une taille redéfinie par les ancres dans quai.gd à la ligne 46.
