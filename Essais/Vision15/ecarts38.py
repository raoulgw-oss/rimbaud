"""Comparer les canaux de flexion et vérifier que le repos restitue le 37."""
from pathlib import Path
import numpy as np
from PIL import Image
import sys,csv
src=Path(sys.argv[1])
print('moteur,cas,volume,gauche,droite,pixels_gauche,pixels_droite,superposition,ecart_somme,ecart_zero_37')
for moteur in sys.argv[2:]:
    d=src/('cotes38_'+moteur)
    for r in csv.DictReader(open(d/'cotes.csv')):
        i,q=int(r['cas']),int(r['volume'])
        def im(n):
            return np.array(Image.open(d/f'{i}_{n}.png').convert('RGB'),dtype=np.int16)[:,q*640:(q+1)*640]
        ref,zero,g,droite,actif=map(im,['avant','zero','gauche','droite','actif'])
        mg,md=[np.any(m!=zero,axis=2) for m in [g,droite]]
        mesures=[int(mg.sum()),int(md.sum()),int((mg&md).sum()),abs(actif-g-droite+zero).max(),abs(zero-ref).max()]
        print(moteur,i,q,r['gauche'],r['droite'],*mesures,sep=',')
