"""Assembler le parcours générique à 25 i/s et ses phases de contrôle."""
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

import tempfile

trajet, extras, diagonale, sortie = map(Path,sys.argv[1:5])
version=str(int(sys.argv[5])) if len(sys.argv)>5 else "33"
tmp=tempfile.TemporaryDirectory()
src=Path(tmp.name)
for i in range(870):
    origine=trajet if i<420 else extras if i<770 else diagonale
    image=f"{i:04d}.png"
    (src/image).symlink_to((origine/image).resolve(strict=True))
titres = [
    (0, "Départ de face    /    0,85 m/s"),
    (64, "Freinage et quart de tour"),
    (109, "Profil    /    accélération vers 1,15 m/s"),
    (159, "Freinage et quart de tour opposé"),
    (204, "Face    /    retour à 0,65 m/s"),
    (251, "Freinage et demi-tour"),
    (331, "De dos    /    0,65 m/s"),
    (376, "Arrêt et repos"),
    (420, "Deux pas courts    /    touches de 100 ms"),
    (475, "Marche lente    /    0,45 m/s"),
    (554, "Freinage et changement de cap"),
    (620, "Recul de la caméra    /    2,5 à 12 m"),
    (676, "Retour au plein détail"),
    (730, "Portraits de près"),
    (770, "Depuis l’arrêt    /    Diagonale à 45°"),
]
filtres = [
    "pad=1440:848:0:76:color=0x193437",
    "drawbox=x=719:y=76:w=2:h=720:c=0xf5ebd9:t=fill",
    f"drawtext=text='RIMBAUD    /    HUMAIN GÉNÉRIQUE    {version}':x=32:y=25:fontsize=24:fontcolor=0x9addc8",
    "drawtext=text='GABARIT MINCE':x=360-tw/2:y=811:fontsize=20:fontcolor=white",
    "drawtext=text='GABARIT FORT':x=1080-tw/2:y=811:fontsize=20:fontcolor=white",
    "drawbox=x=0:y=72:w=iw:h=4:c=0x335753:t=fill",
]
for (debut, titre), (fin, _) in zip(titres, titres[1:]+[(870, "")]):
    filtres.append(f"drawtext=text='{titre}':x=w-tw-32:y=22:fontsize=28:fontcolor=white:enable='between(n,{debut},{fin-1})'")
assert len(list(src.glob('????.png')))==870
subprocess.run(["ffmpeg","-v","error","-n","-framerate","25","-i",str(src/"%04d.png"),
                "-vf",",".join(filtres),"-c:v","libx264","-threads","4","-crf","15",
                "-pix_fmt","yuv420p","-movflags","+faststart",str(sortie/f'Essai{version}.mp4')],check=True)
bleu='#193437'
out=Image.new('RGB',(2160,2648),bleu)
dr=ImageDraw.Draw(out)
def police(taille,gras=False):
    return ImageFont.truetype('DejaVuSans'+('-Bold' if gras else '')+'.ttf',taille)
dr.text((34,28),f'RIMBAUD    /    HUMAIN GÉNÉRIQUE     {version}',font=police(28,True),fill='#9addc8')
dr.text((2120,26),'Marche au clavier     /     Deux gabarits',anchor='rt',font=police(30),fill='white')
for j,(n,titre) in enumerate([(41,'Face'),(95,'Quart de tour'),(140,'Profil'),(186,'Retour'),(303,'Demi-tour'),(356,'Dos'),(434,'Pas court'),(568,'Freinage'),(769,'Portraits'),(781,'Premier appui'),(794,'Diagonale'),(826,'Reprise de marche')]):
    x=(j%3)*720
    y=94+(j//3)*636
    im=Image.open(src/f'{n:04d}.png')
    for k in range(2):
        centre=360+720*k if n<620 or n>=770 else 496+448*k
        pose=im.crop((centre-224,0,centre+224,720)).resize((358,576),Image.Resampling.LANCZOS)
        out.paste(pose,(x+358*k,y))
    dr.text((x+18,y+590),titre,font=police(23,True),fill='white')
    dr.text((x+692,y+592),f'{n/25:.2f} s'.replace('.',','),font=police(20),anchor='rt',fill='#9addc8')
out.save(sortie/'Planche.jpg',quality=96)
tmp.cleanup()
