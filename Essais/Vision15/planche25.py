from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import sys
a,b,dest=map(Path,sys.argv[1:])
out=Image.new("RGB",(4*500,4*538),'#dfd2bd')
d=ImageDraw.Draw(out)
for q in range(2):
    for j,p in enumerate((a,b)):
        for k,t in enumerate([0,25,50,75]):
            x,y=k*500,(2*q+j)*538
            im=Image.open(p/f'{q}_{t}.png').resize((500,493),Image.Resampling.LANCZOS)
            out.paste(im,(x,y+45))
            d.rectangle((x,y,x+499,y+44),fill=('#85402c','#12625e')[j])
            texte=('Avant','Après')[j]+'    /    '+f'{t/50:.2f} s'.replace('.',',')
            d.text((x+250,y+22),texte,font=ImageFont.truetype('DejaVuSans.ttf',23),anchor='mm')
out.save(dest,quality=96)
