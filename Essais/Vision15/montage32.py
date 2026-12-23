"""Synchroniser rendus du pivot et vitesse mesurée sur la chaussure mobile."""
import csv,sys,subprocess
from pathlib import Path
from functools import lru_cache
from PIL import Image,ImageDraw,ImageFont
src,axes,out=map(Path,sys.argv[1:])
fond='#193437'
couleurs=['#ffc69b','#9addc8']
@lru_cache(None)
def police(t):return ImageFont.truetype('DejaVuSans-Bold.ttf',t)
def texte(dr,x,y,s,c='white',t=22,ancre='lm'):
    dr.text((x,y),s,font=police(t),fill=c,anchor=ancre)
lignes=list(csv.DictReader(axes.open()))
def vitesses(q,v):
    a=[float(r['lacet_deg']) for r in lignes if int(r['version'])==v and int(r['volume'])==q and int(r['cap'])==[135,-135][q] and int(r['transfert'])==1]
    assert len(a)==81
    return [0]+[abs(a[i+1]-a[i-1])/.008 for i in range(1,80)]+[0]
def vue(q,i):
    return Image.open(src/f'{q*81+i:04d}.png').convert('RGB')
def tracer(dr,y,v,i=None):
    for j in range(2):
        x=28+640*j
        dr.line((x,y,x+580,y),fill='#678888',width=2)
        pts=[(x+round(580*k/80),y-round(.29*z)) for k,z in enumerate(v[j])]
        dr.line(pts,fill=couleurs[j],width=4)
        if i is not None:
            a,b=pts[i]
            dr.line((a,y-98,a,y),fill='white')
            dr.ellipse((a-5,b-5,a+5,b+5),fill='white')
        texte(dr,x,y+21,'0 ms',t=16)
        texte(dr,x+580,y+21,'320 ms',t=16,ancre='rm')
        texte(dr,x+290,y+21,f'{v[j][i] if i!=None else max(v[j]):.0f} °/s',couleurs[j],20,'mm')
def titre(dr,y):
    for j,s in enumerate(['31    /    Avant','32    /    Après']):
        texte(dr,24+640*j,y,s,couleurs[j],25)
def cadre(dr,y):
    dr.line((640,y,640,y+479),fill=fond,width=3)
planche=Image.new('RGB',(1280,2224),fond)
dp=ImageDraw.Draw(planche)
texte(dp,24,34,'RIMBAUD    /    HUMAIN GÉNÉRIQUE    32',couleurs[1],26)
texte(dp,1256,34,'Rotation du pied libre',ancre='rm')
titre(dp,88)
proc=subprocess.Popen(['ffmpeg','-v','error','-n','-f','rawvideo','-pix_fmt','rgb24','-s','1280x736','-r','25','-i','-','-c:v','libx264','-threads','3','-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'Pivot.mp4')],stdin=subprocess.PIPE)
for q,leg in enumerate(['Mince    /    +135°    /    Face','Fort    /    −135°    /    Dos']):
    v=[vitesses(q,j) for j in (31,32)]
    for i in range(81):
        im=Image.new('RGB',(1280,736),fond)
        dr=ImageDraw.Draw(im)
        titre(dr,33)
        texte(dr,610,33,leg,t=18,ancre='rm')
        texte(dr,1252,33,f'Ralenti ×10    /    {4*i} ms',t=18,ancre='rm')
        photo=vue(q,i)
        im.paste(photo,(0,65))
        cadre(dr,65)
        texte(dr,640,568,'Vitesse de rotation du pied libre',t=19,ancre='mm')
        tracer(dr,690,v,i)
        proc.stdin.write(im.tobytes())
        if i in (22,58):
            y=120+q*924+462*(i==58)
            planche.paste(photo.crop((0,60,1280,470)),(0,y))
            dp.line((640,y,640,y+409),fill=fond,width=3)
            texte(dp,24,y+435,leg+'    /    '+str(i*4)+' ms',t=20)
proc.stdin.close()
assert proc.wait()==0
texte(dp,640,1995,'Vitesse maximale de rotation du pied libre',ancre='mm')
tracer(dp,2150,v)
planche.save(out/'Pivot.jpg',quality=96)
