"""Comparer les pans de tunique à mêmes poses et mêmes focales."""
from pathlib import Path
import sys
from PIL import Image,ImageDraw,ImageFont
src,out=map(Path,sys.argv[1:3])
def texte(x,y,s,taille=25,couleur='white'):
    font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',taille)
    draw.text((x,y),s,font=font,fill=couleur,anchor='lm')
for moteur,titre in [('gl_compatibility','Compatibilité'),('forward_plus','Forward+')]:
    plan=Image.new('RGB',(1690,1780),'#193437')
    draw=ImageDraw.Draw(plan)
    texte(24,43,'RIMBAUD     /     HUMAIN GÉNÉRIQUE     35      •      Le passage de la cuisse',32,'#ace4da')
    texte(1380,43,'Godot 4.8  /  '+titre,22)
    for i,nom in enumerate(['Face    0,24 s','Trois quarts    0,32 s','Profil    0,40 s']):
        texte(i*564+24,110,nom)
    for q in range(2):
        for k,version in enumerate(['avant','apres']):
            y=140+410*(q*2+k)
            for i in range(3):
                im=Image.open(src/f'{version}_{moteur}/{version}_{q}_{i+1}.png')
                plan.paste(im.resize((562,377),Image.Resampling.LANCZOS),(i*564,y))
            texte(24,y+393,['Mince','Fort'][q]+'     /     '+['34     Témoin','35     Ourlet accompagné par la cuisse'][k],21,'#ace4da')
    plan.save(out/('Ourlet.jpg' if moteur=='gl_compatibility' else 'OurletForward.jpg'),quality=95,subsampling=0)
