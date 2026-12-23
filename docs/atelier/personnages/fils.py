"""Les deux fils du pacha avaient le visage de l'abban et d'Abdi. Deux nouveaux visages, fondus à partir des repères communs.
usage : python3 fils.py dossier   (atlas.gd range ensuite les images dans leur case)"""
import os, sys
import numpy as np
from PIL import Image
from scipy.interpolate import RBFInterpolator
from scipy.ndimage import map_coordinates
from tete import ICI
from visages import VISAGES

FILS = dict(aine=('abban', 'interprete', .62), cadet=('abdi', 'tolosa', .66))
lire = lambda n: np.asarray(Image.open(os.path.join(ICI, 'visages', VISAGES[n]['image'])).convert('RGB')).astype(float)
for nom, (base, autre, part) in FILS.items():
    A, B = lire(base), lire(autre); a, b = (np.array(VISAGES[n]['reperes'], float) for n in (base, autre)); bord = np.array([(x, y) for x in (0, 128, 255) for y in (0, 128, 255) if (x, y) != (128, 128)], float)
    y, x = np.mgrid[:256, :256]; P = np.stack([x.ravel(), y.ravel()], 1).astype(float); Q = RBFInterpolator(np.r_[a, bord], np.r_[b, bord], kernel='thin_plate_spline', smoothing=1)(P)
    W = np.stack([map_coordinates(B[..., k], [Q[:, 1], Q[:, 0]], order=1, mode='nearest') for k in range(3)], 1).reshape(256, 256, 3); Image.fromarray(np.clip(A * (1 - part) + W * part, 0, 255).astype('u1')).save('%s/%s.png' % (sys.argv[1], nom))
