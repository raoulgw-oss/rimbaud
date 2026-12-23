"""Refait donnees/terre.png (masque terre/mer du jeu, 320 × 260) depuis la carte peinte de Codex.

Usage : python3 outils/masque_terre.py art/carte/fond_large.png [--apercu /tmp/masque.png]
La carte élargie fait 1850 × 1040 unités de jeu (ou le double) ; la zone jouable commence à x = 400.
Mer = pixel bleu (le bleu domine le rouge). Les petites taches sont nettoyées.
"""
import sys
from PIL import Image, ImageFilter

src = sys.argv[1]
im = Image.open(src).convert("RGB")
k = im.width / 1850.0
zone = im.crop((round(400 * k), 0, round(1680 * k), round(1040 * k)))   # 1280 × 1040 unités
petit = zone.resize((320, 260), Image.LANCZOS)
px = petit.load()
m = Image.new("L", (320, 260))
mp = m.load()
for y in range(260):
    for x in range(320):
        r, g, b = px[x, y]
        mp[x, y] = 0 if b > r + 18 else 255   # 0 = mer, 255 = terre
m = m.filter(ImageFilter.MedianFilter(3))
m.convert("P").save("donnees/terre.png")
print("donnees/terre.png refait depuis", src)
if "--apercu" in sys.argv:
    ap = zone.resize((1280, 1040)).convert("RGB")
    bord = m.resize((1280, 1040), Image.NEAREST).filter(ImageFilter.FIND_EDGES)
    ap.paste((255, 0, 0), mask=bord.point(lambda v: 255 if v > 0 else 0))
    ap.save(sys.argv[sys.argv.index("--apercu") + 1])
