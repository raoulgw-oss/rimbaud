"""Comparer l’entrée du pivot de 90 degrés, clavier et parcours programmé."""
import csv
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import sys
a,b,dest=map(Path,sys.argv[1:])
def lire(p):
    with p.open() as f:
        return [t for t in csv.DictReader(f) if t['volume']=='0' and t['angle']=='90' and int(t['t_ms'])<=320]
avant,apres=lire(a),lire(b)
with (dest/'amorce.csv').open('w') as out:
    out.write('t_ms,reference_mm,avant_mm,apres_mm\n')
    for x,y in zip(avant,apres):
        out.write(','.join((x['t_ms'],x['reference_mm'],x['clavier_mm'],y['clavier_mm']))+'\n')
im=Image.new('RGB',(1140,630),'#f8f4ed')
dr=ImageDraw.Draw(im)
def texte(x,y,v,t=20,c='#193437',bold=False):
    f=ImageFont.truetype('DejaVuSans'+('-Bold' if bold else '')+'.ttf',t)
    dr.text((x,y),v,font=f,fill=c)
def point(t,v):return (100+3*t,500-15*abs(v))
texte(44,23,'Premier appui après la marche',34,bold=True)
texte(46,77,'Déplacement latéral du bassin en mm   /   Quart de tour au clavier')
for v in [0,5,10,15,20]:
    x,y=point(0,v)
    dr.line([(x,y),(1060,y)],fill='#d3cec4',width=2)
    texte(50,y-13,str(v))
for t in [0,80,160,240,320]:
    x,y=point(t,0)
    texte(x-12,515,str(t)+(' ms' if t==320 else ''))
for i,(source,c,lib) in enumerate([(avant,'#ad5731','Avant'),(apres,'#11625e','Après, confondu avec la référence 08')]):
    dr.line([point(0,0)]+[point(int(r['t_ms']),float(r['clavier_mm'])) for r in source],fill=c,width=6,joint='curve')
    texte(96+250*i,566,lib,21,c,True)
im.save(dest/'Amorce.png')
