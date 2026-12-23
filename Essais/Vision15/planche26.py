"""Planche à éclairage et cadrage constants pour les bottines du générique."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import sys
a,b,out=map(Path,sys.argv[1:])
im=Image.new("RGB",(1960,1830),"#163437")
g=ImageDraw.Draw(im)
def texte(x,y,s,c="white",t=26):
    g.text((x,y),s,font=ImageFont.truetype("DejaVuSans-Bold.ttf",t),fill=c,anchor="lm")
texte(23,43,"RIMBAUD    /    HUMAIN GÉNÉRIQUE     26","#9addc8",30)
texte(1310,43,"Bottines    /    Appuis au sol")
for k,s in enumerate(["Profil","Trois quarts","Départ du pied arrière"]):
    texte(15+k*650,105,s)
for j,(source,label) in enumerate([(a,"25    /    Avant"),(b,"26    /    Après")]*2):
    y=134+j*421
    for k,z in enumerate([0,1,3]):
        with Image.open(source/f"{j//2}_{z}.png") as vue:
            im.paste(vue,(10+k*650,y))
    texte(20,y+400,label+"    ·    Gabarit "+("mince" if j<2 else "fort"),"#9addc8" if j%2 else "white",22)
im.save(out,quality=96)
