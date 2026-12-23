"""Planche à phase et caméra fixes. Les captures viennent de vues30.gd."""
from pathlib import Path
import sys
from PIL import Image,ImageDraw,ImageFont
d,out=map(Path,sys.argv[1:])
def planche(nom,lignes):
    im=Image.new("RGB",(1960,140+500*len(lignes)),"#163437")
    dr=ImageDraw.Draw(im)
    def texte(x,y,s,c='white',t=25):
        dr.text((x,y),s,font=ImageFont.truetype('DejaVuSans-Bold.ttf',t),fill=c,anchor="lm")
    texte(23,43,"RIMBAUD    /    HUMAIN GÉNÉRIQUE     30","#9addc8",30)
    texte(1290,43,"Galons du bas de pantalon")
    for x,label in enumerate(["Dos au repos","Flexion de trois quarts","Changement de cap"]):
        texte(18+650*x,106,label)
    for ligne,(version,q,legende) in enumerate(lignes):
        y=140+500*ligne
        for i,k in enumerate([0,1,3]):
            with Image.open(d/f'{version}_{q}_{k}.png') as vue:im.paste(vue,(10+i*650,y))
        texte(18,y+475,legende+"    /    Gabarit "+("fort" if q else "mince"),"#9addc8" if version=="5" else "white",22)
    im.save(out/nom,quality=95)
planche('Galons.jpg',[(s,q,l) for q in range(2) for s,l in [('avant','29    /    Avant'),('5','30    /    Après')]])
planche('Variantes.jpg',[(str(i+1),1,l) for i,l in enumerate(['1    /    Recentrage','2    /    Tissu resserré','3    /    Bord supérieur élargi','4    /    Galons arrondis','5    /    Galons arrondis plus fins'])])
