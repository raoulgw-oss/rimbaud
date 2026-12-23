"""Planche à focale constante et montage du pivot à 27,5 %."""
from pathlib import Path
import subprocess,sys
from PIL import Image,ImageDraw,ImageFont
src,out=map(Path,sys.argv[1:])
def texte(x,y,s,taille=25,couleur='white'):
    font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',taille)
    draw.text((x,y),s,font=font,fill=couleur,anchor='lm')
for moteur,nom in [('images','Compatibilité'),('forward','Forward+')]:
    plan=Image.new('RGB',(1806,2690),'#193437')
    draw=ImageDraw.Draw(plan)
    texte(22,42,'RIMBAUD     /     HUMAIN GÉNÉRIQUE     37      •      Le genou au pivot',33,'#ace4da')
    texte(1440,42,'Godot 4.8  /  '+nom,24)
    for i,angle in enumerate(['+45°    •    3,17 s','−45°    •    3,18 s','−135°    •    3,82 s','+180°    •    4,45 s']):
        texte(i*452+22,104,angle)
    for q in range(2):
        for v,ref in enumerate(['p10','i5']):
            y=132+638*(2*q+v)
            for i,j in enumerate([1,2,4,5]):
                im=Image.open(src/moteur/f'{ref}_{q}_{j}.png')
                plan.paste(im.resize((450,611),Image.Resampling.LANCZOS),(i*452,y))
            texte(22,y+625,['36     /     Témoin','37     /     Guidage du genou'][v]+'      •      '+['Mince','Fort'][q],20,'#ace4da')
    plan.save(out/('Axe.jpg' if moteur=='images' else 'AxeForward.jpg'),quality=95,subsampling=0)
d=src/'mouvement'
assert all((d/f"{i:04d}.png").exists() for i in range(200))
filtre=['[0:v][1:v]vstack=shortest=1','pad=1280:1060:0:58:color=0x193437',
        'drawbox=x=639:y=58:w=2:h=960:c=0x193437:t=fill',
        'drawbox=x=0:y=537:w=1280:h=2:c=0x193437:t=fill']
for x,y,s in [(24,16,'36    /    Témoin'),(664,16,'37    /    Guidage du genou'),(26,1026,'Mince de dos    /    Fort de face'),(664,1026,'Pivot de 45°    •    Vitesse ×0,275')]:
    filtre.append(f"drawtext=text='{s}':x={x}:y={y}:fontsize=23:fontcolor=0x9addc8")
subprocess.run(['ffmpeg','-v','error','-n','-framerate','25','-i',str(d/'%04d.png'),
                '-framerate','25','-start_number','100','-i',str(d/'%04d.png'),
                '-filter_complex',','.join(filtre),'-frames:v','100','-c:v','libx264','-threads','4',
                '-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'Genou.mp4')],check=True)
