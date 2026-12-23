"""Comparer le montage du cuir et ses variantes à focale constante."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import sys
src,dst=map(Path,sys.argv[1:])
def texte(x,y,s,taille=25,couleur='white'):
    font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',taille)
    draw.text((x,y),s,font=font,fill=couleur,anchor='lm')
for moteur,nom in [('gl_compatibility','Compatibilité'),('forward_plus','Forward+')]:
    dossier=src/('vues36_'+moteur)
    for variantes in (False,True):
        if variantes and moteur=='forward_plus':continue
        lignes=[(0,0,'35    /    Témoin'),(0,1,'B1    /    Quartiers et plis'),(0,2,'B2    /    Bout rapporté'),(0,3,'B3    /    Sans plis'),(0,4,'B4    /    Contours renforcés')] if variantes else [(q,v,('35    /    Témoin' if not v else '36    /    B2')+'     •     '+['Mince','Fort'][q]) for q in range(2) for v in (0,2)]
        plan=Image.new('RGB',(1804,132+465*len(lignes)),'#193437')
        draw=ImageDraw.Draw(plan)
        texte(22,42,'RIMBAUD     /     HUMAIN GÉNÉRIQUE     36      •      Les bottines de cuir',33,'#ace4da')
        texte(1440,42,'Godot 4.8  /  '+nom,24)
        for i,s in enumerate(['Profil au repos','Trois quarts en vol','Pointe avant le contact']):
            texte(i*602+22,104,s)
        for k,(q,v,legende) in enumerate(lignes):
            y=132+465*k
            for i in range(3):
                im=Image.open(dossier/f'{v}_{q}_{i}.png')
                plan.paste(im.resize((600,422),Image.Resampling.LANCZOS),(i*602,y))
            texte(22,y+443,legende,23,'#ace4da')
        plan.save(dst/('Variantes.jpg' if variantes else ('Cuir.jpg' if moteur=='gl_compatibility' else 'CuirForward.jpg')),quality=95,subsampling=0)
