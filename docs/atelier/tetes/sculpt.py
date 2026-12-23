"""Sculpture de la tête de Rimbaud sur la tête réglée (fit.npz). Unités : mm, repère de la tête."""
from chemins import *
from argile import *; from anneaux import anneaux; from courbes import charger
from scipy.interpolate import PchipInterpolator as Pc, CubicSpline
import scipy.sparse as sp
def catmull(Q,n):
    """Matrices de subdivision (lisse, linéaire) et quads fins."""
    m=len(Q); E=np.sort(np.stack([Q,np.roll(Q,-1,1)],-1).reshape(-1,2),1); u,inv=np.unique(E,axis=0,return_inverse=True); inv=inv.reshape(m,4); ne=len(u)
    Fp=sp.csr_matrix((np.full(4*m,.25),(np.repeat(np.arange(m),4),Q.ravel())),(m,n)); Em=sp.csr_matrix((np.full(2*ne,.5),(np.repeat(np.arange(ne),2),u.ravel())),(ne,n))
    A=sp.csr_matrix((np.ones(4*m),(inv.ravel(),np.repeat(np.arange(m),4))),(ne,m)); nf=np.asarray(A.sum(1)).ravel(); bord=nf<2
    Es=sp.diags(np.where(bord,1.,.5))@Em+sp.diags(np.where(bord,0,.25))@A@Fp
    VF=sp.csr_matrix((np.ones(4*m),(Q.ravel(),np.repeat(np.arange(m),4))),(n,m)); VE=sp.csr_matrix((np.ones(2*ne),(u.ravel(),np.repeat(np.arange(ne),2))),(n,ne)); k=np.maximum(np.asarray(VE.sum(1)).ravel(),1)
    kf=np.maximum(np.asarray(VF.sum(1)).ravel(),1); vb=np.asarray(VE@bord.astype(float)).ravel()>0; I=sp.identity(n,format='csr')
    Vs=sp.diags(1/(k*kf))@VF@Fp+sp.diags(2/(k*k))@VE@Em+sp.diags((k-3)/k)@I
    VEb=VE@sp.diags(bord.astype(float)); nb=np.maximum(np.asarray(VEb.sum(1)).ravel(),1); Vb=.5*I+sp.diags(.5/nb)@VEb@Em; Vs=sp.diags((~vb).astype(float))@Vs+sp.diags(vb.astype(float))@Vb
    P=np.arange(m)+n; Ei=inv+n+m; q=np.stack([Q,Ei,np.repeat(P[:,None],4,1),np.roll(Ei,1,1)],-1).reshape(-1,4)
    return sp.vstack([Vs,Fp,Es]).tocsr(),sp.vstack([I,Fp,Em]).tocsr(),q
def lisse(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def preparer(niv=2,wf=None):
    w,R,t=charger(); w={k:(v if not k.startswith('asym') else .0*v) for k,v in w.items()}
    if wf: w=wf(w)
    V=former(w)*1000; V=V[:N]; V=.5*(V+0) ; Q=QT; S=None; V=former(w)[:N]*1000
    # symétrie exacte
    d,j=cKDTree(base[:N]*[-1,1,1]).query(base[:N]); V=np.where((d<2e-4)[:,None],.5*(V+V[j]*[-1,1,1]),V)
    rho=np.full(N,99.); ang=np.zeros(N,complex); cote=np.zeros(N)
    Lin=sp.identity(N,format='csr'); X=V.copy(); 
    for s in (0,1):
        e,c,su=anneaux(0); L,_=su(7784,7785); R_=[L]; vus=set(L); cur=L
        for k in range(11):
            nb=set().union(*[e[i] for i in cur])-vus
            if k==0: nb={i for i in nb if (base[i]-c)[2]*1000>8.0 and i not in range(7800,8060)}
            a=next(iter(nb)); b=[x for x in e[a] if x in nb]; L,ok=su(a,b[0]); vus|=set(L); R_.append(L); cur=L
        # colonnes : partir de l'anneau 1, coin intérieur = colonne 0
        ref=R_[2]; col={}
        i0=ref[int(np.argmin(base[ref,0]))]
        # orienter : la colonne suivante monte (paupière du haut)
        r=ref[ref.index(i0):]+ref[:ref.index(i0)]
        if base[r[5],1]<base[r[-5],1]: r=[r[0]]+r[1:][::-1]
        for n_,i in enumerate(r): col[i]=n_
        for k in (3,4,5,6,7,8,9,10,11): 
            for i in R_[k]:
                p=[x for x in e[i] if x in R_[k-1]]; col[i]=col[p[0]]
        for k in (1,0):
            for i in R_[k]: p=[x for x in e[i] if x in R_[k+1]]; col[i]=col[p[0]]
        for k,L in enumerate(R_):
            for i in L:
                ii=i if s==0 else j[i]; rho[ii]=k; ang[ii]=np.exp(2j*np.pi*col[i]/28); cote[ii]=1 if s==0 else -1
        if s==0: Rr=R_; Cc=col
    rel=np.where(rho<50,rho,12.)
    # points de la cuvette derrière les paupières : à masquer
    cup=np.zeros(N); 
    for s in (0,1):
        c=np.array([32,1549,117.5])*[1-2*s,1,1]; z=(np.linalg.norm(base[:N]*1000-c,axis=1)<18.5)&(rho>50); cup[z]=1
    M=sp.identity(N,format='csr'); LL=sp.identity(N,format='csr'); q=Q; n=N
    keep=np.unique(Q); 
    for _ in range(niv): A,B_,q=catmull(q,n); M=A@M; LL=B_@LL; n=A.shape[0]
    X=M@V; r=LL@rel; a=LL@ang; co=LL@cote; cu=LL@cup; mod=np.abs(LL@(rho<50).astype(float))
    use=np.zeros(n,bool); use[np.unique(q)]=1
    return dict(X=X,q=q,rho=np.where(mod>.999,r,99.),col=(np.degrees(np.angle(a))/360*28)%28,cote=np.sign(co),cup=cu,use=use,V=V,M=M,Lin=LL,anneaux=Rr,colonnes=Cc,sym=j)
if __name__=='__main__':
    P=preparer(); print(P['X'].shape,len(P['q']),(P['rho']<50).sum()); Rr,Cc=P['anneaux'],P['colonnes']
    for k in (1,2,5,8): L=sorted(Rr[k],key=lambda i:Cc[i]); print(k,[(Cc[i],*P['V'][i].round(1).tolist()) for i in L][::2])
