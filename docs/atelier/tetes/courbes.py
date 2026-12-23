from chemins import *
from argile import *
from mathutils.bvhtree import BVHTree; from mathutils import Vector
def z8(L,x0=215,y0=265,k=8.): return np.array([(x0+a/k,y0+b/k) for a,b in L],float)
G=dict(  # sa gauche (à droite de l'image)
 pli=z8([(1140,480),(1200,432),(1300,416),(1400,427),(1500,455),(1600,508),(1680,552),(1745,575)]),
 haut=z8([(1150,575),(1195,522),(1260,482),(1340,467),(1420,480),(1500,518),(1580,566),(1690,605)]),
 bas=z8([(1150,575),(1240,588),(1340,594),(1440,592),(1540,594),(1690,605)]),
 iris=z8([(1375,522)]))
Dr=dict( pli=z8([(640,560),(590,505),(520,455),(440,425),(350,410),(260,420),(180,452),(110,505),(60,560)]),
 haut=z8([(630,585),(570,565),(500,525),(420,492),(340,478),(260,492),(195,530),(110,590)]),
 bas=z8([(630,585),(540,596),(430,604),(320,606),(220,606),(110,590)]),
 iris=z8([(330,525)]))
M5=lambda L:z8(L,240,370,5.)   # bouche et nez : le montage commençait à y=800
bouche=dict(fente=M5([(150,540),(200,533),(290,528),(400,535),(500,535),(560,547),(610,548),(660,548)]), arc=M5([(150,540),(230,495),(300,462),(335,462),(400,490),(450,480),(480,480),(560,515),(660,548)]), ourlet=M5([(230,590),(330,630),(430,640),(530,620),(600,585)]))
def tete_mm(px,bv,R,t,f=4840.,cx=332.,cy=437.):
    o=-R.T@t; S=[]
    for x,y in px:
        d=R.T@np.array([(x-cx)/f,(y-cy)/f,1.]); p=bv.ray_cast(Vector(o),Vector(d))[0]; S.append(np.array(p) if p is not None else o+d*2.45)
    return np.array(S)
def charger():
    z=np.load(MODELE+'/calage.npz'); w=dict(zip(map(str,z['noms']),z['w'])); return w,z['R'],z['t']
if __name__=='__main__':
    w,R,t=charger(); V=yeux(former(w)); bv=BVHTree.FromPolygons(V.tolist(),FT.tolist())
    for n in ('pli','haut','bas','iris'):
        a=tete_mm(G[n],bv,R,t)*1000; b=tete_mm(Dr[n],bv,R,t)*1000; b[:,0]*=-1; print(n,'\n G',a.round(1).tolist(),'\n D',b.round(1).tolist())
    for n in bouche: print(n,(tete_mm(bouche[n],bv,R,t)*1000).round(1).tolist())
