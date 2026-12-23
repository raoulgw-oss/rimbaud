from chemins import *
from rimbaud import *; from PIL import Image,ImageOps,ImageDraw
def proj(X):
    w,R,t=charger(); Y=(R@(X/1000).T).T+t; return np.c_[4840*Y[:,0]/Y[:,2]+332,4840*Y[:,1]/Y[:,2]+437]
if __name__=='__main__':
    P=preparer(); X=np.load(ranger('tete_finale.npz'))['X']; w,R,t=charger(); print(R,t)
    q=quads_visibles(P); p=proj(X); im=Image.new('L',(664*3,874*3),0); d=ImageDraw.Draw(im)
    for a in q: d.polygon([tuple(p[i]*3) for i in a],fill=255)
    m=np.asarray(im)>0; e=np.zeros_like(m); e[1:-1,1:-1]=m[1:-1,1:-1]&~(m[:-2,1:-1]&m[2:,1:-1]&m[1:-1,:-2]&m[1:-1,2:])
    ph=ImageOps.autocontrast(Image.open(MODELE+'/carjat.png').convert('L')); ph=ImageOps.equalize(ph).resize(im.size,3).convert('RGB'); g=np.asarray(ph).copy(); g[e]=[255,30,30]
    Image.fromarray(g).crop((420,1150,1620,1850)).save(ranger('z.jpg'),quality=90)
