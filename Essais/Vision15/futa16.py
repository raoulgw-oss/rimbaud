"""Mesure écran pour les vues de face du film16 orthographique 1280 × 640."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
print("image,pixels_froids_avant,pixels_froids_apres")
for i in range(88):
    valeurs=[]
    for dossier in sys.argv[1:3]:
        with Image.open(Path(dossier)/f'{i:04d}.png') as im:
            zone=np.asarray(im.convert("RGB").crop((891,335,1029,370)),dtype=float)
            r,g,b=zone.transpose(2,0,1)
            valeurs.append(int(((b>=r-6)&(g>=r-6)).sum()))
    print(i,*valeurs,sep=',')
