"""Ombre du soleil au sol d'Aden, quatre fois plus légère et au bord aussi net.

/tmp/jour.png (docs/atelier/matieres-aden/cuire.py, ombre ou soleil tous les 3 cm) devient une carte
deux fois plus petite. Elle ne dit plus « ombre ou soleil » mais « à quelle distance du bord », ce
qui redessine le même bord entre deux points. La matière lit : clamp(carte*4.-1.5, 0., 1.).
Les niveaux réduits portent la part de soleil, serrée de la même façon : de loin, rien ne change.
"""
import numpy as np
from PIL import Image
from scipy import ndimage

j = np.asarray(Image.open("/tmp/jour.png").convert("L")) > 127
d = ndimage.distance_transform_edt(j) - ndimage.distance_transform_edt(~j)
d -= np.sign(d) * .5
c = np.clip(.5 + d / 4, 0, 1).reshape(1024, 2, 2048, 2).mean((1, 3))
niveaux = [c]
part = j.astype(float).reshape(1024, 2, 2048, 2).mean((1, 3))
while max(part.shape) > 1:
    h, l = part.shape
    part = part.reshape(max(h // 2, 1), min(h, 2), max(l // 2, 1), min(l, 2)).mean((1, 3))
    niveaux.append(.5 + (part - .5) / 4)
with open("/tmp/jour_sol.bin", "wb") as f:
    for n in niveaux:
        f.write(np.round(n * 255).astype(np.uint8).tobytes())
