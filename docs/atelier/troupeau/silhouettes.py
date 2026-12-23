"""Ombres au soleil d'un mouton sur le quai d'Aden, une image par cap (32 caps, 8 x 4 cases).

Entrée : fichier produit par exporter.gd. Sortie : image en niveaux de gris, 2 cm par pixel.
Chaque case est orientée comme le monde. Le soleil est celui de Programmes.ombre_quai().
"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ENTREE, SORTIE = sys.argv[1], sys.argv[2]
SOLEIL = np.array([1.97872, 1.29787])   # recul de l'ombre par mètre de hauteur
CAPS, COLONNES, LIGNES = 32, 8, 4
X0, Z0, PAS = -2.66, -2.02, .02          # coin de la case et taille d'un pixel, en mètres
LARGEUR, HAUTEUR = 172, 140
FIN = 4                                  # suréchantillonnage

brut = open(ENTREE, 'rb').read()
nv, ni = np.frombuffer(brut, '<u4', 2)
v = np.frombuffer(brut, '<f4', nv * 3, 8).reshape(-1, 3).astype(float)
uv = np.frombuffer(brut, '<f4', nv * 2, 8 + 12 * nv).reshape(-1, 2)
tri = np.frombuffer(brut, '<i4', ni, 8 + 20 * nv).reshape(-1, 3)

# Tête un peu baissée, comme dans la matière au repos.
bas = -uv[:, 0] * .16
q = v - [0, .52, .25]
y = q[:, 1] * np.cos(bas) + q[:, 2] * np.sin(bas)
z = -q[:, 1] * np.sin(bas) + q[:, 2] * np.cos(bas)
v = np.where((uv[:, 0] > .0001)[:, None], np.c_[q[:, 0], y, z] + [0, .52, .25], v)

planche = Image.new('L', (LARGEUR * COLONNES, HAUTEUR * LIGNES))
for k in range(CAPS):
    cap = 2 * np.pi * k / CAPS
    x = v[:, 0] * np.cos(cap) + v[:, 2] * np.sin(cap)
    z = -v[:, 0] * np.sin(cap) + v[:, 2] * np.cos(cap)
    h = np.maximum(v[:, 1], 0)
    p = np.c_[(x - h * SOLEIL[0] - X0) / PAS, (z - h * SOLEIL[1] - Z0) / PAS] * FIN
    assert p.min() > 4 and (p < np.array([LARGEUR, HAUTEUR]) * FIN - 4).all(), 'la case est trop petite'
    case = Image.new('L', (LARGEUR * FIN, HAUTEUR * FIN))
    trait = ImageDraw.Draw(case)
    for t in tri:
        trait.polygon([tuple(a) for a in p[t]], fill=255)
    case = case.filter(ImageFilter.GaussianBlur(FIN * .6)).resize((LARGEUR, HAUTEUR), Image.BOX)
    planche.paste(case, (k % COLONNES * LARGEUR, k // COLONNES * HAUTEUR))
planche.save(SORTIE)
