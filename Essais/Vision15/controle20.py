"""Comparer les captures de marche à la géométrie complète, à phase égale."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageChops
import sys,csv
dirs=[Path(p) for p in sys.argv[1:3]]
out=Path(sys.argv[3])
im=Image.new('RGB',(1840,1520),'#dfd2bd')
dr=ImageDraw.Draw(im)
for m,p in enumerate(dirs):
    rows=list(csv.DictReader((p/'mesures.csv').open()))
    assert len(rows)==240
    for q in range(2):
        for plan in ['proche','seuil','recul','loin','retour']:
            seq=[r for r in rows if r['plan']==plan and int(r['gabarit'])==q]
            assert len(seq)==24 and all(int(r['appels'])==6 for r in seq)
            tri=[int(r['triangles']) for r in seq]
            print(q,plan,min(tri),max(tri),sum(x!=y for x,y in zip(tri,tri[1:])))
            if plan in ['recul','retour']:
                assert tri==sorted(tri,reverse=plan=='recul')
                continue
            for i in [0,6,12,18]:
                a,b=[Image.open(p/f'{q}_{plan}_{i:02}{s}.png').convert('RGB') for s in ('_ref','')]
                if plan=='proche':assert ImageChops.difference(a,b).getbbox() is None
                if m or i!=6 or plan=='seuil':continue
                for j,v in enumerate([a,b]):
                    x=460*(j+2*int(plan=='loin'))
                    y=760*q
                    im.paste(v.crop((410,0,870,720)),(x,y+40))
                    dr.rectangle((x,y,x+459,y+39),fill=('#754934','#12625e')[j])
                    label=('Référence','Adaptatif')[j]+'    /    '+('2,5 m' if plan=='proche' else '12 m')
                    dr.text((x+230,y+20),label,font=ImageFont.truetype('DejaVuSans.ttf',20),anchor='mm')
im.save(out/'Distances.png')
