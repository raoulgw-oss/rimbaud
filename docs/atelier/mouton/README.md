# Mouton adouci (23/12)

Le mouton du troupeau d'Aden était taillé à la hache (566 triangles, facettes plates).
Il est refait à partir du même modèle, avec les mêmes repères (tête marquée par UV.x > 5,5, pattes sous 0,265 m), donc les mêmes animations :

1. `godot -s docs/atelier/mouton/exporter.gd` (avec un écran, xvfb-run ici) écrit /tmp/mouton.json.
2. `blender-py docs/atelier/mouton/adoucir.py /tmp/mouton.json /tmp/mouton_doux.json` : la toison seule est subdivisée et bouclée ; tête et pattes gardent leur dessin, normales adoucies.
3. `godot --headless -s docs/atelier/mouton/importer.gd` écrit `art/bibliotheque/animaux/mouton.res` (1 488 triangles), lu par `cargaison.gd`.
