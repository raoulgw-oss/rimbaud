"""Comparer le rassemblement et le changement de direction à temps constant."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import sys
a,b,out=map(Path,sys.argv[1:])
im=Image.new("RGB",(1960,2310),"#163437")
g=ImageDraw.Draw(im)
def texte(x,y,s,c="white",t=26):
    g.text((x,y),s,font=ImageFont.truetype("DejaVuSans-Bold.ttf",t),fill=c,anchor="lm")
texte(23,43,"RIMBAUD    /    HUMAIN GÉNÉRIQUE     28","#9addc8",30)
texte(1090,43,"Cheville    /    Transfert de poids et pivot")
for k,s in enumerate(["Rassemblement · 2,46 s","Virage à 45° · 3,15 s","Virage à 135° · 3,37 s"]):
    texte(15+k*650,105,s)
for j,(source,label) in enumerate([(a,"27    /    Avant"),(b,"28    /    Après")]*2):
    y=134+j*541
    for k,z in enumerate([0,2,3]):
        with Image.open(source/f"{j//2}_{z}.png") as vue:im.paste(vue,(10+k*650,y))
    texte(20,y+520,label+"    ·    "+("Gabarit mince" if j<2 else "Gabarit fort"),"#9addc8" if j%2 else "white",22)
im.save(out,quality=96)
