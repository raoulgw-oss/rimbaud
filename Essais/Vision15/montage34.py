"""Premier pas, à caméra fixe, depuis la même phase de repos."""
import csv,sys,subprocess
from pathlib import Path
from functools import lru_cache
import numpy as np
from PIL import Image,ImageDraw,ImageFont
src,poses,out=map(Path,sys.argv[1:])
fond='#193437'
couleurs=['#ffc69b','#9addc8']
@lru_cache(None)
def police(t):return ImageFont.truetype('DejaVuSans-Bold.ttf',t)
def texte(dr,x,y,s,c='white',t=22,ancre='lm'):
    dr.text((x,y),s,font=police(t),fill=c,anchor=ancre)
lignes=list(csv.DictReader(poses.open()))
def courbe(q,v):
    a=[float(r['tete_x']) for r in lignes if r['version']==v and int(r['volume'])==q and float(r['distance'])==1.84 and int(r['ms'])<=540]
    assert len(a)==136
    return np.interp(np.arange(55)*10,np.arange(136)*4,a)-a[0]
def vue(q,i):
    return Image.open(src/f'{q*55+i:04d}.png').convert('RGB')
def tracer(dr,y,v,i):
    for j in range(2):
        x=28+640*j
        dr.line((x,y-35,x+580,y-35),fill='#678888',width=2)
        pts=[(x+round(580*k/54),y-35-round(1.7*z)) for k,z in enumerate(v[j])]
        dr.line(pts,fill=couleurs[j],width=4)
        a,b=pts[i]
        dr.line((a,y-70,a,y),fill='white')
        dr.ellipse((a-5,b-5,a+5,b+5),fill='white')
        texte(dr,x,y+21,'0 ms',t=16)
        texte(dr,x+580,y+21,'540 ms',t=16,ancre='rm')
        texte(dr,x+290,y+21,f'{v[j][i]:.1f} mm'.replace('.',','),couleurs[j],20,'mm')
def titre(dr,y):
    for j,s in enumerate(['33    /    Avant','34    /    Après']):
        texte(dr,24+640*j,y,s,couleurs[j],25)
planche=Image.new('RGB',(1800,1890),fond)
dp=ImageDraw.Draw(planche)
texte(dp,24,36,'RIMBAUD    /    HUMAIN GÉNÉRIQUE    34',couleurs[1],28)
texte(dp,1776,36,'Départ de marche',ancre='rm')
for col,i in enumerate((0,12,30)):
    texte(dp,300+600*col,96,str(10*i)+' ms',ancre='mm')
proc=subprocess.Popen(['ffmpeg','-v','error','-n','-f','rawvideo','-pix_fmt','rgb24','-s','1280x1140','-r','25','-i','-','-c:v','libx264','-threads','3','-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'Elan.mp4')],stdin=subprocess.PIPE)
for q,leg in enumerate(['Mince    /    Face','Fort    /    Dos']):
    v=[courbe(q,j) for j in ['temoin','b24']]
    for i in range(55):
        im=Image.new('RGB',(1280,1140),fond)
        dr=ImageDraw.Draw(im)
        titre(dr,33)
        texte(dr,610,33,leg,t=18,ancre='rm')
        texte(dr,1252,33,f'Ralenti ×4    /    {10*i} ms',t=18,ancre='rm')
        photo=vue(q,i)
        im.paste(photo,(0,65))
        dr.line((640,65,640,984),fill=fond,width=3)
        texte(dr,640,1008,'Déplacement latéral de la tête dans le repère initial',t=19,ancre='mm')
        tracer(dr,1095,v,i)
        proc.stdin.write(im.tobytes())
        if i in (0,12,30):
            y=130+875*q
            for j in range(2):
                x=600*(0,12,30).index(i)+j*300
                im_c=photo.crop((640*j+140,0,640*j+500,920)).resize((296,756),Image.Resampling.LANCZOS)
                planche.paste(im_c,(x+2,y))
                texte(dp,x+150,y+785,('33    ' if not j else '34    ')+f'{v[j][i]:.1f} mm'.replace('.',','),couleurs[j],20,'mm')
            if i==12:texte(dp,900,y+838,leg+'    ·    Déplacement latéral de la tête',ancre='mm')
proc.stdin.close()
assert proc.wait()==0
planche.save(out/'Elan.jpg',quality=96)
