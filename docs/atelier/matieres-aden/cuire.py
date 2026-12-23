"""Prépare deux images pour les sols d'Aden :
- jour.png : ombre du soleil au ras du sol, tirée de la carte de lumière (atlas.bin, RG8 4096 x 2048) ;
- dalles_relief.png : les dalles, avec le relief des joints dans la quatrième couche."""
import numpy as np
from PIL import Image
a = np.fromfile('/tmp/atlas.bin', np.uint8).reshape(2048, 4096, 2).astype(np.int32)
v = a[..., 0] + 256 * a[..., 1]
nl = .47 / np.sqrt(.93**2 + .47**2 + .61**2)
j = (v <= 4096 + min(110, 15 / nl)).astype(np.uint8) * 255
Image.fromarray(j).save('/tmp/jour.png')
g = np.asarray(Image.open('docs/atelier/memoire/sources/dalles.webp').convert('RGB'))
r = g[..., 0].astype(np.float32) / 255


def decale(im, dx, dy):
    """Lecture lissée à (x+dx, y+dy), 0 < dx < 2, avec raccord des bords."""
    x, y = int(np.floor(dx)), int(np.floor(dy))
    fx, fy = dx - x, dy - y
    b = np.roll(im, (-y, -x), (0, 1))
    h = b * (1 - fx) + np.roll(b, -1, 1) * fx
    return h * (1 - fy) + np.roll(h, -1, 0) * fy


dx, dy = .00153 * 1024, .00106 * 1024
rel = np.clip((decale(r, dx, dy) - decale(r, -dx, -dy)) * .47, -.22, .19)
A = np.round((rel + .22) / .41 * 255).astype(np.uint8)
Image.fromarray(np.dstack([g, A]), 'RGBA').save('/tmp/dalles_relief.png')
print('jour', j.mean() / 255)
