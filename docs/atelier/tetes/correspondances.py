from chemins import *
from tete import *; import rendre as B
from mathutils.bvhtree import BVHTree; from mathutils import Vector
V=former(dict()); V=yeux(V); print([len(x) for x in bords_yeux()])
B.init((700,760)); 
c=np.array([0,1.555,.05]); B.lampe('cle',c+[.9,.7,1.6],c,28,.8); B.lampe('deb',c+[-1.2,.1,1.4],c,9,1.2)
q=FT; B.maille('tete',V,q,couleurs(V),B.matiere())
W,HH=700,760; f=5200.; R=np.diag([1,-1,-1.]); t=-R@(c+[0,0,2.5]); B.camera(R,t,f,W/2,HH/2,W,HH); B.image(ranger('base.png'))
A=mp(ranger('base.png')); bv=BVHTree.FromPolygons(V.tolist(),FT.tolist()); o=c+[0,0,2.5]; I=[];K=[];bad=0
for x,y,_ in A:
    d=R.T@np.array([(x-W/2)/f,(y-HH/2)/f,1.]); p,n,i,_=bv.ray_cast(Vector(o),Vector(d))
    if p is None:   # hors du contour : point le plus proche de la silhouette
        bad+=1; s=((V[:,:2]-(o+d*2.45)[:2])**2).sum(1)+9*(~tete)+9*(V[:,2]<0); j=np.argmin(s); I.append([j,j,j]); K.append([1,0,0]); continue
    g=FT[i]; M=np.stack([V[g[0]],V[g[1]],V[g[2]]],1); w=np.linalg.solve(M,np.array(p)); I.append(g); K.append(w)
print('hors',bad); np.savez(ICI+'/correspondances.npz',I=np.array(I),K=np.array(K))
