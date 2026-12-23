from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np
import sys
avant,apres,photos,dest=map(Path,sys.argv[1:])
out=Image.new('RGB',(1720,1210),'#f9f6ee')
d=ImageDraw.Draw(out)
ink='#153a3a'
cols=['#a54422','#086764']
def texte(x,y,t,n,c=ink,b=False,ancre='lt'):
    d.text((x,y),t,fill=c,font=ImageFont.truetype('DejaVuSans'+('-Bold' if b else '')+'.ttf',n),anchor=ancre)
texte(46,32,'RIMBAUD     /     HUMAIN GÉNÉRIQUE     24',23,cols[1],True)
texte(45,80,'Le poignet droit au raccord du cycle',43,ink,True)
texte(46,155,'Vitesse avant-arrière par rapport au corps, en mm/s     ·     Gabarit mince',24)
def point(t,v):return 142+12*(t-1144),626-v*.50
for v in range(0,801,200):
    x,y=point(1144,v)
    d.line([(x,y),(1582,y)],fill='#cfcbbd',width=2)
    texte(x-18,y,str(v),22,ink,False,'rm')
for t in range(1144,1265,20):
    x,y=point(t,0)
    d.line([(x,y),(x,210)],fill='#cfcbbd',width=2)
    texte(x,y+14,str(t)+' ms',20,ink,False,'mt')
for j,p in enumerate([avant,apres]):
    a=np.loadtxt(p/'cycle.csv',delimiter=',')[:2001,2:].reshape(-1,6,3)
    v=np.diff(a[:,4,2])/.002
    d.line([point(i*2+1,v[i]) for i in range(572,632)],fill=cols[j],width=6,joint='curve')
    texte(1180+j*210,96,('Avant','Après')[j],29,cols[j],True)
for k in range(3):
    for j,nom in enumerate(['temoin24','pas']):
        x=22+k*566+j*280
        im=Image.open(photos/f'{nom}_0_{k}.png').crop((75,0,525,720)).resize((280,448),Image.Resampling.LANCZOS)
        out.paste(im,(x,740))
        d.rectangle((x,695,x+279,739),fill=cols[j])
        texte(x+140,717,('Avant','Après')[j]+'   /   '+str(1164+k*40)+' ms',18,'white',False,'mm')
out.save(dest,quality=96)
