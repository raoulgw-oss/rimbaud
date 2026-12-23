"""Contrôle en profil des positions à temps de jeu égal."""
from PIL import Image,ImageDraw,ImageFont,ImageChops
from pathlib import Path
import sys
a,b=map(Path,sys.argv[1:3])
out=Image.new('RGB',(4*400,2*720),'#dfd2bd')
dr=ImageDraw.Draw(out)
for q in range(2):
    for j,p in enumerate([a,b]):
        vues=[Image.open(p/f'{q}-{hz}.png').convert('RGB') for hz in [30,120]]
        print(p.name, q,ImageChops.difference(*vues).getbbox())
        for i,v in enumerate(vues):
            x=(2*j+i)*400
            y=q*720
            out.paste(v.crop((140,0,540,680)),(x,y+40))
            dr.rectangle((x,y,x+399,y+39),fill=('#744832','#115655')[j])
            dr.text((x+200,y+20),('Avant','Après')[j]+('    /    30 Hz','    /    120 Hz')[i],font=ImageFont.truetype('DejaVuSans.ttf',20),anchor='mm')
out.save(sys.argv[3])
