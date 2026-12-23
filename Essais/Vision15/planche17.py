"""Comparaison à taille native des plans orthographiques après éloignement."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageChops
import csv

dossiers=[Path(p) for p in sys.argv[1:4]]
out=Image.new('RGB',(1440,760),'#dfd2bd')
draw=ImageDraw.Draw(out)
for q in range(2):
    nom=f'{q}_proche_0.png'
    assert not ImageChops.difference(*(Image.open(p/nom).convert('RGB') for p in dossiers[:2])).getbbox()
    for j,p in enumerate(dossiers):
        lignes=[t for t in csv.DictReader((p/'mesures.csv').open()) if int(t['volume'])==q]
        assert len(lignes)==91
        series={nom:[int(t['triangles']) for t in lignes if t['serie']==nom] for nom in ['recul','retour','oscillation','zoom','ortho','proche']}
        for nom in ('recul','retour','zoom'):
            a=series[nom]
            assert a==sorted(a,reverse=nom=='recul')
        osc=series['oscillation']
        print(q,p.name,sum(a!=b for a,b in zip(osc,osc[1:])),series['ortho'],series['zoom'][-1])
        if j==2: continue
        x=(q*2+j)*360
        out.paste(Image.open(p/f'{q}_ortho_0.png').crop((460,0,820,720)),(x,40))
        draw.rectangle((x,0,x+359,39),fill=('#744832','#115655')[j])
        draw.text((x+180,20),('Avant','Après')[j]+'    /    '+str(series['ortho'][0])+' triangles',font=ImageFont.truetype('DejaVuSans.ttf',18),anchor='mm')
out.save(sys.argv[4])
