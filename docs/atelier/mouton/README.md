# Mouton de Somalie à tête noire (ANI-01)

Gwendal, 23/12/2026 : c'est le mouton de tout le jeu. Il remplace la toison bouclée du matin.

Traits retenus, vérifiés sur photos : tête et cou noirs à bord net, corps blanc, poil ras sans laine, pas de cornes,
oreilles tombantes, fanon, croupe et base de queue grasses à deux lobes avec un petit bout pendant, sabots noirs. Garrot 0,64 m.

- Photos : [profil en marche, Pretoria](https://commons.wikimedia.org/wiki/File:Sheep_in_Pretoria_SA.jpg), [face](https://commons.wikimedia.org/wiki/File:Blackhead_Persian_sheep.jpg), [brebis, planche ancienne](https://commons.wikimedia.org/wiki/File:Picture_of_a_Black_Head_Persian_Ewe_(Coetzee_M_L_Esquire_Craddock)_-_taken_from_a_page_in_a_book(GN03488).jpg).
- Textes : [Blackhead Persian](https://en.wikipedia.org/wiki/Blackhead_Persian), [Blackheaded Somali](https://en.wikipedia.org/wiki/Blackheaded_Somali) (brebis 62 cm), [FAO](https://www.fao.org/4/t0376e/T0376E09.htm).

Fabrication :

1. `python3 docs/atelier/mouton/modeler.py /tmp/mouton_brut.npz` (scikit-image) : volumes fondus.
2. `blender-py docs/atelier/mouton/alleger.py /tmp/mouton_brut.npz /tmp/mouton.json` : 5 700 triangles, plis et poids d'animation.
3. `godot --headless -s docs/atelier/mouton/importer.gd -- /tmp/mouton.json res://art/bibliotheque/animaux/mouton.res` : versions allégées de loin.
4. `xvfb-run godot --rendering-method gl_compatibility -s docs/atelier/mouton/2d.gd` : icône et rangées sur le pont pour les vues 2D.

Robe, marche, cou et variations de carrure : matière `animaux` de `art/ports/aden/cargaison.gd`.
