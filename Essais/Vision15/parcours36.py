"""Contrôler la zone modifiée sur les images natives avant compression."""
import sys
from pathlib import Path
from PIL import Image,ImageChops
a,b=map(Path,sys.argv[1:3])
print('image,x_min,y_min,x_fin,y_fin')
for chemin in sorted(b.glob('*.png')):
    if not chemin.stem.isdigit():continue
    with Image.open(a/chemin.name) as ref, Image.open(chemin) as test:
        r=ImageChops.difference(ref.convert('RGB'),test.convert('RGB')).getbbox()
        print(int(chemin.stem),*(r or ['']*4),sep=',')
