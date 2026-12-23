"""Planche à focale constante et comparaison temporelle des deux pieds."""
from pathlib import Path
import subprocess,sys
from PIL import Image,ImageDraw,ImageFont
src,out=map(Path,sys.argv[1:])
def texte(x,y,s,taille=25,couleur='white'):
    font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',taille)
    draw.text((x,y),s,font=font,fill=couleur,anchor='lm')
for variantes in [False,True]:
    lignes=[(0,c,2,nom) for c,nom in zip(['.','b','c','d','e'],['A   /   Pli horizontal','B   /   Deux plis obliques','C   /   Deux plis incurvés','D   /   Pli élargi','E   /   Pli et contre-pli'])] if variantes else [(q,'e',v,('37   /   Témoin' if not v else '38   /   Flexion du cuir')+'     •     '+['Mince','Fort'][q]) for q in range(2) for v in (0,2)]
    plan=Image.new('RGB',(1804,132+465*len(lignes)),'#193437')
    draw=ImageDraw.Draw(plan)
    texte(22,42,'RIMBAUD     /     HUMAIN GÉNÉRIQUE     38      •      Le pli du cou-de-pied',33,'#ace4da')
    for i,nom in enumerate(['Appui     0,52 s','En vol     0,72 s','Retour au sol     1,05 s']):
        texte(i*602+22,104,nom)
    for k,(q,c,v,legende) in enumerate(lignes):
        y=132+465*k
        for i,j in enumerate([0,1,4]):
            im=Image.open(src/c/f'{q}_{j}_{v}.png')
            plan.paste(im.resize((600,422),Image.Resampling.LANCZOS),(i*602,y))
        texte(22,y+443,legende,23,'#ace4da')
    plan.save(out/('Variantes.jpg' if variantes else 'Plis.jpg'),quality=95,subsampling=0)
d=src/'mouvement'
assert all((d/f"{i:04d}.png").exists() for i in range(320))
filtres=['[0:v][2:v]hstack=shortest=1[a];[1:v][3:v]hstack=shortest=1[b];[a][b]vstack=shortest=1','pad=1280:1000:0:58:color=0x193437',
         'drawbox=x=639:y=58:w=2:h=900:c=0x193437:t=fill',
         'drawbox=x=0:y=507:w=1280:h=2:c=0x193437:t=fill']
for x,y,s in [(24,16,'37    /    Témoin'),(664,16,'38    /    Flexion du cuir'),(26,966,'Pied droit du mince    /    Pied gauche du fort'),(968,966,'Vitesse ×0,30')]:
    filtres.append(f"drawtext=text='{s}':x={x}:y={y}:fontsize=22:fontcolor=0x9addc8")
sources=[]
for i in [0,80,160,240]:
    sources+=['-framerate','25','-start_number',str(i),'-i',str(d/'%04d.png')]
subprocess.run(['ffmpeg','-v','error','-n',*sources,'-filter_complex',','.join(filtres),'-frames:v','80','-c:v','libx264','-threads','3',
                '-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'Plis.mp4')],check=True)
