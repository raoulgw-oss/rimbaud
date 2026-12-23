"""Mesure : moteur contre photo, même cadrage, valeurs vues par une plaque sensible au bleu ; carte des écarts et note par zone."""
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.ndimage import gaussian_filter as G
c=np.asarray(Image.open('donnees-rimbaud/carjat.png').convert('L').resize((1328,1748),3),float)/255
e=np.asarray(Image.open('/tmp/rb2/k_photo.png').convert('RGB'),float)/255; e=e[...,1]*.3+e[...,2]*.7
Z={'yeux':(420,560,870,730),'nez':(550,640,720,880),'bouche':(480,860,790,1000),'joues':(420,700,960,900),'menton':(460,970,860,1130),'front':(430,360,940,560),'cheveux':(280,60,1090,360)}
vis=np.zeros_like(c); yy,xx=np.mgrid[0:c.shape[0],0:c.shape[1]]; vis=(((xx-690)/250)**2+((yy-780)/360)**2<1)
q=np.linspace(2,98,25); a=np.percentile(c[vis],q); b=np.percentile(e[vis],q); k=np.polyfit(b,a,1); e2=np.clip(e*k[0]+k[1],0,1)
s=4.; cf,ef=G(c,s),G(e2,s); d=ef-cf; r={n:float(np.abs(d[y0:y1,x0:x1]).mean()*100) for n,(x0,y0,x1,y1) in Z.items()}
r['ressemblance']=float(np.corrcoef(cf[vis],ef[vis])[0,1]); print({n:round(v,3) for n,v in r.items()})
np.savez('/tmp/rb2/ecart2.npz',d=d)
im=np.zeros(c.shape+(3,)); t=np.clip(np.abs(d)/.35,0,1)[...,None]; im=.5+np.where(d[...,None]>0,np.array([.5,.15,-.4]),np.array([-.4,-.05,.5]))*t
b=(200,20,1200,1420); f=lambda x:Image.fromarray((np.clip(x,0,1)*255).astype('u1')).convert('RGB').crop(b)
S=Image.new('RGB',(4000,1400)); [S.paste(f(x),(1000*i,0)) for i,x in enumerate((e2,(e2+c)/2,c,im))]; S.resize((2000,700),3).save('/tmp/rb2/ecart2.jpg',quality=92)
