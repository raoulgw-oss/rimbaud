"""Agrandissements de contrôle à distance imposée."""
import sys
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
d,out=map(Path,sys.argv[1:])
im=Image.new("RGB",(1960,1830),"#163437")
g=ImageDraw.Draw(im)
def texte(x,y,s,c="white",t=26):
    g.text((x,y),s,font=ImageFont.truetype("DejaVuSans-Bold.ttf",t),fill=c,anchor="lm")
texte(23,43,"RIMBAUD    /    HUMAIN GÉNÉRIQUE     27","#9addc8",30)
texte(1000,43,"Maillages de distance agrandis pour le contrôle")
for k,s in enumerate(["Pleine définition","Niveau 3","Niveau 6"]):
    texte(15+k*650,105,s)
for j,(source,label) in enumerate([("bas26","26    /    Avant"),("bas","27    /    Après")]*2):
    y=134+j*421
    for k,z in enumerate([0,3,6]):
        with Image.open(d/f"{source}_{z}_{j//2}_{j//2}.png") as vue:im.paste(vue,(10+k*650,y))
    texte(20,y+400,label+"    ·    "+("Mince au repos" if j<2 else "Fort en flexion"),"#9addc8" if j%2 else "white",22)
im.save(out,quality=96)
