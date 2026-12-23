"""Pixels différents par distance, rectangle inclusif et écart maximal 8 bits."""
from pathlib import Path
from PIL import Image
import numpy as np
import sys
a,b=map(Path,sys.argv[1:])
print('moteur,volume,distance_m,pixels,delta_max,x_min,y_min,x_max,y_max')
for m in ['gl_compatibility','forward_plus']:
 for q in range(2):
  for d in [1.5,2.5,4.,7.,12.,20.]:
   f=f'{q}_{d:.1f}_regle.png'
   x,y=[np.asarray(Image.open(p).convert('RGB'),dtype=np.int16) for p in (a/('distance35_'+m)/f,b/('distance35_'+m)/f)]
   diff=abs(x-y).max(axis=-1)
   rows,cols=np.where(diff>0)
   rect=[cols.min(),rows.min(),cols.max(),rows.max()] if len(rows) else ['']*4
   print(m,q,d,len(rows),diff.max(),*rect,sep=',')
