"""Comparer à phase égale deux rendus du parcours 19, en Compatibilité."""
from pathlib import Path
from PIL import Image, ImageChops
import csv,sys
a,b=map(Path,sys.argv[1:3])
assert (a/'parcours.csv').read_bytes()==(b/'parcours.csv').read_bytes()
with (b/'parcours.csv').open() as f:poses=list(csv.DictReader(f))
assert len(poses)==420
compte={}
for row in poses:
    i=int(row['image'])
    fichier=f'{i:04d}.png'
    avant=(a/fichier).read_bytes()
    apres=(b/fichier).read_bytes()
    v=compte.setdefault(row['etat'],[0,0,0,0])
    v[0]+=1
    if avant==apres:continue
    im=ImageChops.difference(Image.open(a/fichier).convert('RGB'), Image.open(b/fichier).convert('RGB'))
    if im.getbbox() is None:continue
    v[1]+=1
    if im.crop((720,0,1440,720)).getbbox():v[2]+=1
    if im.crop((0,0,1440,130)).getbbox():v[3]+=1
print('phase,total,images_modifiees,dont_gabarit_fort,dont_bande_superieure_130px')
for k,v in compte.items():print(k,*v,sep=',')
