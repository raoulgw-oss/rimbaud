"""Bouche dessinée anneau par anneau (mm), d'après la photo : fente, arc du haut, ourlet du bas."""
from chemins import *
from oeil_lisse import *
from scipy.spatial import cKDTree as KD
def anneaux_bouche(P):
    e,c,su=anneaux(0); V=P['V']; dep=[474,468,509,467,466,455,362,5342]; R_=[]
    for d in dep:
        v=[x for x in e[d] if base[x,0]>1e-4]; ok=False
        for x in v:
            L,ok=su(d,x)
            if ok and len(L)==38: break
        R_.append(L)
    # colonnes par voisinage depuis l'anneau de la lèvre
    ref=R_[6]; i0=ref.index(362); r=ref[i0:]+ref[:i0]
    if base[r[1],0]<0: r=[r[0]]+r[1:][::-1]
    col={i:n for n,i in enumerate(r)}
    for k in (7,5,4,3,2,1,0):
        src=R_[6] if k==7 else R_[k+1]
        for i in R_[k]: p=[x for x in e[i] if x in src]; col[i]=col[p[0]]
    return R_,col
def attribut(P,R_,col,nc):
    rho=np.full(N,0.); ins=np.zeros(N); a=np.zeros(N,complex)
    for k,L in enumerate(R_): rho[L]=k; ins[L]=1; a[L]=np.exp(2j*np.pi*np.array([col[i] for i in L])/nc)
    LL=P['Lin']; m=LL@ins; return np.where(m>.999,LL@rho,99.),(np.degrees(np.angle(LL@a))/360*nc)%nc
FENTE=[(0,79.1),(5,79.5),(10,79.4),(17,78.3),(22,77.6),(26.4,77.0)]
ARC=[(0,84.5),(3,85.4),(6.6,86.5),(10,85.4),(16,82.3),(22,79.2),(26.4,77.15)]
OURLET=[(0,67.9),(6,68.3),(13,70.0),(19,72.6),(23,74.8),(26.4,76.85)]
def poser_bouche(X,P,FENTE=FENTE,ARC=ARC,OURLET=OURLET,zb=151.0,arche=11.3,hautz=(-3,-.9,.45,1.6,2.8,3.7,4.3,3.7),basz=(-3,-.9,.7,1.7,2.35,2.1,-.3,-2.2),lisser=True):
    R_,col=anneaux_bouche(P); r,c=attribut(P,R_,col,38); X=X.copy()
    c1=lambda A:Pc(np.array(A)[:,0],np.array(A)[:,1]+1400.)
    F_,A_,O_=c1(FENTE),c1(ARC),c1(OURLET); W=FENTE[-1][0]
    inv=[None]*38; 
    for i in R_[3]: inv[col[i]]=i
    x0=P['V'][inv,0]; y0=P['V'][inv,1]; f=x0/np.abs(x0).max(); up=np.zeros(38,bool); up[:]=[(j<=9 or j>=29) for j in range(38)]
    co=np.argmax(f); ci=np.argmin(f); up=np.array([(j<co or j>ci) for j in range(38)]); f[co]=1;f[ci]=-1
    f=np.sign(f)*np.abs(f)**.92; T_=np.zeros((8,38,3)); ax=np.abs(f)*W; s=np.sign(f); rel=np.clip(1-np.abs(f)**3.2,0,1); 
    arc=zb-arche*np.abs(f)**2.1
    fu=(0,0,.07,.21,.46,.75,1.); fl=(0,0,.05,.14,.33,.65,1.)
    for k in range(8):
        if k<7: y=np.where(up,F_(ax)+fu[k]*(A_(ax)-F_(ax)),F_(ax)-fl[k]*(F_(ax)-O_(ax))); x=ax+(.0 if k<2 else .22*(k-1)*np.abs(f)**8)
        else: y=np.where(up,A_(ax)+1.7*rel+.5,O_(ax)-2.4*rel-.7); x=ax+2.3*np.abs(f)**6
        z=arc+np.where(up,hautz[k],basz[k])*(rel if k<7 else (.25+.75*rel))-(1-rel)*(.9 if k in (1,2,3) else (.0 if k<7 else -.4))
        T_[k]=np.stack([x*s,y,z],1)
    g=np.flatnonzero((r<=7)&P['use']); n=np.arange(39); S=[CubicSpline(n,np.r_[T_[k],T_[k][:1]],bc_type='periodic')(c[g]) for k in range(8)]; K=np.stack(S,1); rr=r[g]
    d=np.diff(K,axis=1); sl=np.zeros_like(K); ok=d[:,:-1]*d[:,1:]>0; sl[:,1:-1]=np.where(ok,2*d[:,:-1]*d[:,1:]/np.where(ok,d[:,:-1]+d[:,1:],1),0); sl[:,0]=d[:,0]; sl[:,-1]=d[:,-1]
    i=np.clip(np.floor(rr).astype(int),0,6); u=(rr-i)[:,None]; I=np.arange(len(g)); X[g]=K[I,i]*(2*u**3-3*u**2+1)+sl[I,i]*(u**3-2*u**2+u)+K[I,i+1]*(-2*u**3+3*u**2)+sl[I,i+1]*(u**3-u**2)
    P['bouche']=(r,c); return X
def fondre(X,P,masque,fixe):
    """Courbure régulière sur « masque », le reste ne bouge pas."""
    from scipy.sparse.linalg import spsolve
    n=len(X); A=P.setdefault('A',laplacien(P['q'],n,P['use'])); L=sp.identity(n)-A; L2=P.setdefault('L2',(L@L).tocsr()); fr=masque&~fixe&P['use']; I=np.flatnonzero(fr); F_=np.flatnonzero(~fr); M=L2[I]; Y=X.copy(); Y[I]=spsolve(M[:,I].tocsc(),-(M[:,F_]@X[F_])); return Y
def fondre_oeil(X,P,fond=24.):
    rho,col=P['rho'],P['col']; m=np.sin(np.pi*np.clip(col,0,28)/14)  # + haut, - bas
    r0=5.0+1.3*np.clip(m*2,-1,1); r0=np.where(m<0,4.9-1.75*np.clip(-m*2.2,0,1),r0); M=np.zeros(len(X),bool)
    for s in (1,-1): dd=np.hypot((P['X'][:,0]-33*s)/1.2,P['X'][:,1]-1553); av=(P['X'][:,2]>100)&(P['X'][:,0]*s>1.)&(P['cup']<.01); M|=av&(((rho>r0)&(rho<=12))|((rho>50)&(dd<fond)))
    return fondre(X,P,M,np.zeros(len(X),bool))
def fondre_bouche(X,P,rx=36,ry=(16,17.)):
    r,_=P['bouche']; x,y,z=P['X'].T; dy=y-1478; e=np.hypot(x/rx,np.where(dy>0,dy/ry[0],dy/ry[1])); inte=P['Lin']@np.isin(np.arange(N),dedans(P)).astype(float)
    return fondre(X,P,(e<1)&(z>120)&(inte<.01)&(r>7),np.zeros(len(X),bool))
def dedans(P):
    """Points de l'intérieur de la bouche (derrière le premier anneau)."""
    if 'ded' in P: return P['ded']
    e,_,_=anneaux(0); R_,_=anneaux_bouche(P); lim=set(R_[1]); vus={520,523}; pile=[520,523]
    while pile:
        a=pile.pop()
        for b in e[a]:
            if b not in vus and b not in lim: vus.add(b); pile.append(b)
        if len(vus)>4000: print('fuite'); break
    P['ded']=np.array(sorted(vus)); print('intérieur',len(vus)); return P['ded']
def planche(X,P,sortie=ranger('deux.jpg')):
    from PIL import Image
    scene(X,P); vues(None,ranger('y1.jpg'),taille=(620,620),c=(0,1.512,.10),f=6800,angles=(0,-38,-90)); vues(None,ranger('y2.jpg'),taille=(620,700))
    a=Image.open(ranger('y1.jpg')); b=Image.open(ranger('y2.jpg')); S=Image.new('RGB',(1860,1320)); S.paste(a,(0,0)); S.paste(b,(0,620)); S.save(sortie,quality=92)
if __name__=='__main__':
    P=preparer(); X=poser_yeux(P); X=fondre_oeil(X,P); X=poser_bouche(X,P); X=fondre_bouche(X,P); planche(X,P)
