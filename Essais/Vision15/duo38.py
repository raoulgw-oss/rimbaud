"""Contrôle du matériau partagé sur deux phases de marche décalées."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import sys
src,out=map(Path,sys.argv[1:])
plan=Image.new('RGB',(1280,1640),'#193437')
draw=ImageDraw.Draw(plan)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',24)
def texte(x,y,s):
    draw.text((x,y),s,font=font,fill='#ace4da',anchor='lm')
texte(24,30,'RIMBAUD    /    38     •     Appuis opposés     /     Mince à gauche, fort à droite')
for i,(moteur,mode,nom) in enumerate([('forward_plus','avant','37     /     Témoin en Forward+'),('forward_plus','actif','38     /     Forward+'),('gl_compatibility','actif','38     /     Compatibilité')]):
    y=58+525*i
    plan.paste(Image.open(src/f'cotes38_{moteur}/0_{mode}.png'),(0,y))
    texte(24,y+502,nom)
    texte(756,y+502,'0,52 s    /    1,06 s')
plan.save(out/'Appuis.jpg',quality=96,subsampling=0)
