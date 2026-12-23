"""Contrôle du dernier appui à un dixième de la vitesse de référence."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import subprocess,sys
src,out=map(Path,sys.argv[1:])
assert all((src/f'{i:04d}.png').is_file() for i in range(102))
img=Image.new("RGB",(1960,1260),"#163437")
g=ImageDraw.Draw(img)
def titre(x,y,s,c='white',t=25):
    g.text((x,y),s,font=ImageFont.truetype('DejaVuSans-Bold.ttf',t),fill=c,anchor="lm")
titre(20,40,'RIMBAUD    /    HUMAIN GÉNÉRIQUE     29','#9addc8',30)
titre(1060,40,'Dernier appui    /    28 à gauche, 29 à droite')
for j,(offset,nom) in enumerate([(0,'Profil · gabarit mince'),(51,'Dos · gabarit fort')]):
    y=80+j*430
    titre(20,y+26,nom)
    for k,i in enumerate((20,30,35)):
        with Image.open(src/f'{offset+i:04}.png') as vue:
            for cote in range(2):
                x=k*650+10+cote*321
                crop=(62,35,562,475) if not j else (269,160,625,473)
                left,top,right,bottom=crop
                piece=vue.crop((left+cote*640,top,right+cote*640,bottom))
                piece=piece.resize((320,round(320*piece.height/piece.width)),Image.Resampling.LANCZOS)
                img.paste(piece,(x,y+56))
                titre(x+8,y+371,'Avant' if not cote else 'Après','#9addc8' if cote else 'white',21)
        titre(k*650+227,y+371,f'{360+4*i} ms')
img.crop((0,0,1960,930)).save(out/'Pose.jpg',quality=96)
filtre=[
 "pad=1280:608:0:72:color=0x193437",
 "drawbox=x=639:y=72:w=2:h=480:c=0xf5ebd9:t=fill",
 "drawtext=text='28    /    AVANT':fontsize=27:x=320-tw/2:y=22:fontcolor=white",
 "drawtext=text='29    /    APRÈS':fontsize=27:x=960-tw/2:y=22:fontcolor=0x9addc8",
 "drawtext=text='Profil    /    Pied gauche    /    Ralenti ×10':fontsize=23:x=(w-tw)/2:y=568:fontcolor=white:enable='lt(n,51)'",
 "drawtext=text='Dos    /    Pied droit    /    Ralenti ×10':fontsize=23:x=(w-tw)/2:y=568:fontcolor=white:enable='gte(n,51)'"]
if not (out/'Pose.mp4').exists():subprocess.run(['ffmpeg','-v','error','-n','-framerate','25','-i',str(src/'%04d.png'),'-vf',','.join(filtre),'-c:v','libx264','-threads','3','-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'Pose.mp4')],check=True)
