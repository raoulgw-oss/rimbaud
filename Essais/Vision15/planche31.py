"""Comparer les profils à phase et distance constantes sur les deux gabarits."""
import sys
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
src,out=map(Path,sys.argv[1:])
def texte(draw,x,y,s,t=24,c='#ffffff'):
    draw.text((x,y),s,font=ImageFont.truetype("DejaVuSans-Bold.ttf",t),fill=c,anchor='lm')
vert='#9addc8'
fond='#193437'
def planche():
    im=Image.new('RGB',(1960,2150),fond)
    dr=ImageDraw.Draw(im)
    texte(dr,16,36,'RIMBAUD    /    HUMAIN GÉNÉRIQUE    31',30,vert)
    texte(dr,1360,36,'Du bout au cou-de-pied')
    for i,leg in enumerate(['Profil au repos','Trois quarts en vol','Pointe avant le contact']):
        texte(dr,16+i*650,100,leg)
    for j in range(4):
        q=j//2
        n='9' if j%2 else 'avant'
        y=138+j*500
        for i in range(3):
            with Image.open(src/f'{n}_{q}_{i}.png') as vue:im.paste(vue,(10+i*650,y))
        titre=('31    /    Après' if j%2 else '30    /    Avant')+'     ·     Gabarit '+('fort' if q else 'mince')
        texte(dr,16,y+475,titre,22,vert if j%2 else 'white')
    im.save(out/'Bottines.jpg',quality=96)
def variantes():
    im=Image.new('RGB',(1510,1720),fond)
    dr=ImageDraw.Draw(im)
    texte(dr,18,42,'RIMBAUD    /    31       ·       Dix profils du cuir au même appui',29,vert)
    for i,n in enumerate(['avant']+list(range(1,11))):
        x=10+(i%3)*500
        y=82+(i//3)*408
        with Image.open(src/f'{n}_0_0.png') as vue:
            im.paste(vue.resize((490,345),Image.Resampling.LANCZOS),(x,y))
        texte(dr,x+5,y+373,'Témoin 30' if not i else '9    /    Retenu' if i==9 else str(i),22,vert if i==9 else 'white')
    im.save(out/'Profils.jpg',quality=95)
planche()
variantes()
