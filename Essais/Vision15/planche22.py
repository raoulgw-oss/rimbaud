from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import sys
a,b,dest=map(Path,sys.argv[1:])
out=Image.new('RGB',(1800,1170),'#dfd2bd')
d=ImageDraw.Draw(out)
for k,(q,i,label) in enumerate(((0,0,'220 ms'),(0,1,'275 ms'),(0,3,'275 ms, trois quarts'),(1,1,'275 ms, fort'))):
    for j,p in enumerate((a,b)):
        x,y=k*450,j*585
        v=Image.open(p/f'{q}_{i}.png').resize((450,533),Image.Resampling.LANCZOS)
        out.paste(v,(x,y+52))
        d.rectangle((x,y,x+449,y+51),fill=('#754934','#12625e')[j])
        d.text((x+225,y+26),('Avant','Après')[j]+'    /    '+label,font=ImageFont.truetype('DejaVuSans.ttf',22),anchor='mm')
out.save(dest,quality=96)
