# Bardey · Lecture de la plume V13

[Quatre vues du même geste](Inclinaison.jpg) dans la scène Godot 4.8 en mode Compatibilité. La caméra seule change. La main validée et le cadrage du jeu sont conservés.

| Vue | Angle apparent avec l’horizontale |
|---|---:|
| Comptoir en haut à gauche | 81,8° |
| Gros plan depuis le même endroit | 84,1° |
| Trois quarts en bas à gauche | 51,3° |
| Profil en bas à droite | 42,2° |

Au repos, l’axe de 18 cm monte de 12,19 cm, soit **42,6° par rapport au registre**. Pour mesurer la projection, on transforme la pointe et le sommet de la hampe dans le repère du monde avec la transformation de Manche, puis on projette les deux points dans la caméra Godot. Les mesures correspondent à la pose de référence avant les petits mouvements du shader.

Depuis le comptoir, la profondeur masque l’essentiel de l’inclinaison. Pour rendre ce geste plus lisible, je propose de tester un léger décalage latéral du cadrage en conservant le visage et les deux mains visibles. Le gros plan seul accentue l’effet. L’appui du poignet reste à examiner en mouvement.
