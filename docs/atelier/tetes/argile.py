"""Planche d'argile : tête subdivisée, face / trois quarts / profil."""
from chemins import *
from tete import *; import rendre as B
import bpy
Q=D['quads'].astype(int); QT=Q[tete[Q].all(1)&(Q<N).all(1)]
def globe(c,R=.0121,n=72,iris=.0057,pup=.0021,vise=(0,0,1),eclat=1):
    """Globe en argile, taillé comme par un sculpteur : iris en cuvette douce, pupille profonde, éclat laissé en relief."""
    v=np.array(vise,float); v/=np.linalg.norm(v); a=np.cross([0,1,0],v); a/=np.linalg.norm(a); b=np.cross(v,a)
    th=np.r_[np.linspace(0,.60,90),np.linspace(.615,np.pi,40)]; f=2*np.pi*np.arange(n)/n; P=[]
    for t in th:
        r=R*np.sin(t); z=R*np.cos(t); x,y=r*np.cos(f),r*np.sin(f); d=np.zeros(n)
        if t<1.2:   # iris : une seule marche franche, cuvette douce ; pupille ronde
            d-=.00016/(1+np.exp((r-iris)/.00014))+.00085*(1-min(1.,r/iris)**2)+.0030/(1+np.exp((r-pup*1.22)/.00013))
        P.append(c+a*x[:,None]+b*y[:,None]+v*(z+d)[:,None])
    P=np.concatenate(P); F_=[[i*n+k,(i+1)*n+k,(i+1)*n+(k+1)%n,i*n+(k+1)%n] for i in range(len(th)-1) for k in range(n)]
    return P,np.array(F_)
def centre_globe(V,s,R=.0121,jeu=.0004):
    """Centre du globe : à fleur du bord des paupières."""
    from scipy.optimize import least_squares
    L=bords_yeux()[s]; P=V[L]; c0=base[(np.arange(len(base))>=N)&((base[:,0]>0)==(s==0))].mean(0); a=np.linalg.norm(base[L]-c0,axis=1); return P,c0
def vues(objs,sortie,taille=(620,760),angles=(0,-38,-90),c=(0,1.545,.045),f=4200,ech=24,d=2.4,pitch=0):
    from PIL import Image
    c=np.array(c); ims=[]
    for k,a in enumerate(angles):
        r=np.radians(a); Ry=np.array([[np.cos(r),0,np.sin(r)],[0,1,0],[-np.sin(r),0,np.cos(r)]]); R=np.diag([1,-1,-1.])@Ry; t=np.array([0,0,d])-R@c
        for n in ('cle','deb','con'): 
            o=bpy.data.objects.get(n)
            if o: bpy.data.objects.remove(o)
        T_=Ry.T
        B.lampe('cle',c+T_@np.array([-.9,.85,1.25]),c,15,.75); B.lampe('deb',c+T_@np.array([1.2,.05,1.3]),c,2.6,1.4); B.lampe('con',c+T_@np.array([.8,.6,-1.2]),c,9,.6)
        B.camera(R,t,f,taille[0]/2,taille[1]/2,*taille); g=ranger('_v%d.png')%k; B.image(g); ims.append(Image.open(g).convert('RGB'))
    S=Image.new('RGB',(taille[0]*len(ims),taille[1])); [S.paste(i,(taille[0]*k,0)) for k,i in enumerate(ims)]; S.save(sortie,quality=93); return S
