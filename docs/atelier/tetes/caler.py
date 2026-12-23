from chemins import *
from tete import *; import rendre as B
from scipy.spatial.transform import Rotation as Rot
from PIL import Image
PH=MODELE+'/carjat.png'; L=np.load(MODELE+'/carjat_reperes.npy'); W,HH=664,874; f=4840.; cx,cy=W/2,HH/2
q=np.load(ICI+'/correspondances.npz'); I,K=q['I'],q['K']
libre=[i for i,n in enumerate(NOMS) if not n.startswith(('type-afrique','type-asie','type-europe-age','head-age','ear-shape','asym','neck','head-trans','head-back','head-angle'))]
asy=[i for i,n in enumerate(NOMS) if n.startswith('asym')]; P=libre+asy; sig=np.array([.40]*len(libre)+[.16]*len(asy))
for j,i in enumerate(P):
    if NOMS[i].startswith('type-'): sig[j]=.5
    if NOMS[i] in ('head-age','head-fat'): sig[j]=.35
PROF=('nose-scale-depth','nose-trans-z','mouth-trans-z','head-scale-depth','chin-prominent','chin-prognathism','eye-trans-z','eyebrows-trans-z','nose-point','nose-hump','nose-curve')
for j,i in enumerate(P):
    if NOMS[i] in PROF: sig[j]=.16
    if NOMS[i] in ('eye-scale','eye-trans-y','eye-trans-x'): sig[j]=.22
rang=np.full(len(base),-1); rang[H]=np.arange(len(H))
def bary(X): return (X[I]*K[...,None]).sum(1)
def forme_pts(i,s):
    d=np.zeros((len(base),3)); d[H]=FO[i,s]; return bary(d)
JB=np.stack([[forme_pts(i,0),forme_pts(i,1)] for i in P])   # P,2,478,3
or_=np.flatnonzero(D['zone_ears'])
def oreille(s,quoi):
    e=or_[(base[or_,0]*s>0)&(or_<N)]; b=base[e]; return e[np.argmax(b[:,1])] if quoi=='haut' else e[np.argmax(b[:,0]*s)] if quoi=='bord' else e[np.argmin(b[:,1])]
PLUS=[(oreille(1,'haut'),(512,322)),(oreille(1,'bord'),(531,350)),(oreille(1,'bas'),(485,433)),(oreille(-1,'bas'),(200,432))]
ip=np.array([p[0] for p in PLUS]); Lp=np.array([p[1] for p in PLUS],float)
JP=np.stack([[ (lambda d:(d.__setitem__(H,FO[i,s]),d[ip])[1])(np.zeros((len(base),3))) for s in (0,1)] for i in P])
poids=np.ones(478); fin=[*range(468,478)]; poids[fin]=.6
for s in ([33,133,159,145,158,153,157,154,160,144,161,163,173,155,246,7],[263,362,386,374,385,380,384,381,387,373,388,390,398,382,466,249],[61,291,0,17,13,14,78,308,40,270,37,267,39,269,185,409,84,314,181,405,91,321,146,375],[1,2,4,5,98,327,97,326,48,278,115,344,220,440,168,6,197,195],[152,148,377,176,400,149,378,150,379,136,365,172,397,58,288,132,361]): poids[s]=1.8
def projeter(X,R,t): Y=X@R.T+t; return np.c_[f*Y[:,0]/Y[:,2]+cx,f*Y[:,1]/Y[:,2]+cy],Y
w=np.zeros(len(P)); R=np.diag([1,-1,-1.]); R=Rot.from_euler('YXZ',[9,0,0],degrees=True).as_matrix()@R; ctr=np.array([0,1.52,.06]); t=np.array([0,0,2.2])-R@ctr
biais=np.zeros((478,2)); bz=None; UTZ=float(os.environ.get('UTZ','4')); hist=[]
def gn(w,R,t,n=12,lam=1.,cam=True):
    for _ in range(n):
        Wd={P[j]:w[j] for j in range(len(P))}; X=bary(base)+sum(abs(w[j])*JB[j,int(w[j]>=0)] for j in range(len(P))); Xp=base[ip]+sum(abs(w[j])*JP[j,int(w[j]>=0)] for j in range(len(P)))
        X=np.r_[X,Xp]; u,Y=projeter(X,R,t); r=u-np.r_[L[:,:2]-biais,Lp]; pw=np.r_[poids,[.7]*len(ip)]
        c=np.sqrt((r**2).sum(1)); pw=pw/np.sqrt(1+(c/6.)**2)
        sg=np.where(w>=0,1,-1); dX=np.concatenate([JB[np.arange(len(P)),(w>=0).astype(int)]*sg[:,None,None],JP[np.arange(len(P)),(w>=0).astype(int)]*sg[:,None,None]],1)@R.T   # P,n,3
        Z_=Y[:,2]; pr=lambda d:np.stack([f*(d[...,0]/Z_-Y[:,0]*d[...,2]/Z_**2),f*(d[...,1]/Z_-Y[:,1]*d[...,2]/Z_**2)],-1)
        Jw=pr(dX); Rc=X@R.T; Jr=np.stack([pr(np.cross(np.eye(3)[k],Rc)) for k in range(3)]); Jt=np.stack([pr(np.tile(np.eye(3)[k],(len(X),1))) for k in range(3)])
        J=np.concatenate([Jw,Jr,Jt]).reshape(len(P)+6,-1).T; rr=r.reshape(-1); pp=np.repeat(pw,2)/1.2
        if bz is not None:
            pass
        A=(J*pp[:,None]).T@(J*pp[:,None]); g=(J*pp[:,None]).T@(rr*pp)
        if bz is not None:
            ech=f/Y[:478,2].mean(); zz=Y[:468,2]*ech; zz=zz-zz.mean(); cib=L[:468,2]-L[:468,2].mean()-bz; rz=zz-cib; pz=1/UTZ/np.sqrt(1+(rz/10)**2)
            Jz=np.r_[(dX[:,:468,2]-dX[:,:468,2].mean(1,keepdims=True))*ech,np.zeros((6,468))]; A+=(Jz*pz)@(Jz*pz).T; g+=(Jz*pz)@(rz*pz)
        reg=np.r_[lam/sig**2,[1e-6]*3,[1e-6]*3]*np.r_[np.ones(len(P)),np.ones(6)]; A+=np.diag(reg); g+=reg*np.r_[w,np.zeros(6)]
        d=-np.linalg.solve(A,g); w=np.clip(w+d[:len(P)],-1.15,1.15); w=np.where(SIMPLE[P]&(w<0),0,w); R=Rot.from_rotvec(d[len(P):len(P)+3]).as_matrix()@R; t=t+d[len(P)+3:]
    return w,R,t,np.sqrt((r[:478]**2).sum(1)).mean()
def rendu(w,R,t,sortie):
    V=yeux(former({NOMS[P[j]]:w[j] for j in range(len(P))})); B.maille('tete',V,FT,couleurs(V),MAT); B.camera(R,t,f,cx,cy,W,HH); B.image(sortie); return V
if __name__=='__main__':
    B.init((W,HH),ech=10,clarte=.55); MAT=B.matiere(); c=np.array([0,1.555,.05]); B.lampe('cle',c+[1.1,.9,1.5],c,34,.7); B.lampe('deb',c+[-1.2,-.1,1.4],c,3,1.2)
    lam=float(os.environ.get('LAM','10'))
    for y in (-12,12):
        R1=Rot.from_euler('YXZ',[y,0,0],degrees=True).as_matrix()@np.diag([1,-1,-1.]); t1=np.array([0,0,2.2])-R1@ctr; w1,R1,t1,e1=gn(w*0,R1,t1,n=25,lam=1e7); print('pose seule',y,e1,Rot.from_matrix(R1@np.diag([1,-1,-1])).as_euler('YXZ',degrees=True).round(1),t1.round(3))
        if y==-12 or e1<e0: R,t,e0=R1,t1,e1
    for it in range(6):
        w,R,t,e=gn(w,R,t,lam=lam*(3. if it==0 else 1.)); V=rendu(w,R,t,ranger('f%d.png')%it); M=mp(ranger('f%d.png')%it)
        X=bary(V if 0 else former({NOMS[P[j]]:w[j] for j in range(len(P))})); u,_=projeter(X,R,t); b=M[:,:2]-u; biais=b if it==0 else .5*biais+.5*b; _,Yx=projeter(X,R,t); zz=Yx[:468,2]*f/Yx[:,2].mean(); nb=(M[:468,2]-M[:468,2].mean())-(zz-zz.mean()); bz=nb if bz is None else .5*bz+.5*nb; ec=np.sqrt(((M[:,:2]-L[:,:2])**2).sum(1)); print('tour',it,'ajust %.2f px, detecteur %.2f px'%(e,ec.mean()), 'yaw/pitch/roll',Rot.from_matrix(R@np.diag([1,-1,-1])).as_euler('YXZ',degrees=True).round(1),flush=True)
    o=np.argsort(-abs(w)); print({NOMS[P[i]]:round(float(w[i]),2) for i in o[:45]})
    np.savez(MODELE+'/calage.npz',noms=np.array([NOMS[i] for i in P]),w=w,R=R,t=t,f=f)
    a=Image.open(PH).convert('RGB'); b=Image.open(ranger('f5.png')).convert('RGB'); S=Image.new('RGB',(1992,874)); S.paste(a,(0,0)); S.paste(b,(664,0)); S.paste(Image.blend(a,b,.5),(1328,0)); S.save(ranger('fit.jpg'),quality=93)
