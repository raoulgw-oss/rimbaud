from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import sys
a,b,dest=map(Path,sys.argv[1:])
out=Image.new("RGB",(5*388,4*452),'#dfd2bd')
d=ImageDraw.Draw(out)
for q in range(2):
    for j,p in enumerate((a,b)):
        for k,t in enumerate([12,48,96,156,252]):
            x,y=k*388,(2*q+j)*452
            im=Image.open(p/f'{q}_{t:03d}.png').resize((388,414),Image.Resampling.LANCZOS)
            out.paste(im,(x,y+38))
            d.rectangle((x,y,x+387,y+37),fill=('#754934','#12625e')[j])
            d.text((x+194,y+19),('Avant','Après')[j]+'   /   '+f'{t/120:.2f} s'.replace('.',','),font=ImageFont.truetype('DejaVuSans.ttf',18),anchor='mm')
out.save(dest,quality=96)
