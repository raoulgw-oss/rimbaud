"""Outils de sculpture : poussées douces, sillons et bourrelets le long d'une ligne, symétriques."""
from chemins import *
from bouche import *
def normales(X,q):
    a,b,c,d=(X[q[:,k]] for k in range(4)); n=np.cross(c-a,d-b); N_=np.zeros_like(X); 
    for k in range(4): np.add.at(N_,q[:,k],n)
    return N_/np.maximum(np.linalg.norm(N_,axis=1,keepdims=True),1e-9)
def pousser(X,c,r,v,sym=True,p=2.):
    """Poussée gaussienne ; c centre, r rayons (mm), v vecteur."""
    Y=X.copy()
    for s in ((1,-1) if sym and abs(c[0])>.01 else (1,)):
        d=(((X-np.array(c)*[s,1,1])/np.array(r))**2).sum(1); Y+=np.exp(-d**(p/2))[:,None]*np.array(v)*[s,1,1]
    return Y
def gonfler(X,q,c,r,h,sym=True):
    n=normales(X,q); Y=X.copy()
    for s in ((1,-1) if sym and abs(c[0])>.01 else (1,)):
        d=(((X-np.array(c)*[s,1,1])/np.array(r))**2).sum(1); Y+=n*(h*np.exp(-d))[:,None]
    return Y
def ligne(X,q,pts,larg,h,sym=True,avant=True,bouts=.25,profil='g',seul=None,stries=0.):
    """Sillon (h<0) ou bourrelet (h>0) le long d'une ligne (x,y) posée sur la surface ; larg = demi-largeur."""
    n=normales(X,q); Y=X.copy(); P_=np.array(pts,float); t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P_[:,:2],axis=0),axis=1))]; u=np.linspace(0,t[-1],160); L=np.stack([Pc(t,P_[:,k])(u) for k in range(P_.shape[1])],1)
    for s in ((1,-1) if sym else (1,)):
        l=L*([s]+[1]*(L.shape[1]-1)); av=np.flatnonzero((X[:,2]>60) if avant else np.ones(len(X),bool))
        if l.shape[1]==2:
            # z : le point le plus en avant à cet endroit
            f=av[n[av,2]>.05]; k=KD(X[f][:,:2]); d,i=k.query(l,k=6); z=X[f][i,2].max(1); z=np.convolve(np.pad(z,8,'edge'),np.ones(17)/17,'valid'); l=np.c_[l,z]
        else: l=X[KD(X).query(l,k=8)[1]].mean(1); l=np.stack([np.convolve(np.pad(l[:,k],10,'edge'),np.ones(21)/21,'valid') for k in range(3)],1)
        d,i=KD(l).query(X[av],distance_upper_bound=larg*4); ok=np.isfinite(d); I=av[ok]; d=d[ok]; i=i[ok]; b=np.minimum(i,159-i)/159; e=lisse(0,bouts,b) if bouts else 1.
        lar=larg if np.isscalar(larg) else np.interp(i/159,np.linspace(0,1,len(larg)),larg); hh=h if np.isscalar(h) else np.interp(i/159,np.linspace(0,1,len(h)),h)
        if stries: hh=hh*(1+stries*np.sin((X[I,0]*s*1.0-(X[I,1]-1570)*.9)*2.6+1.3*np.sin(X[I,0]*.9)))
        Y[I]+=n[I]*(hh*e*np.exp(-(d/lar)**2))[:,None]
    return Y
def lisser(X,P,poids,n=10,mu=0.):
    """Lissage ; mu<0 (ex. -.62) : sans rétrécir."""
    A=P.setdefault('A',laplacien(P['q'],len(X),P['use'])); Y=X.copy(); w=poids[:,None]
    for _ in range(n):
        Y=Y+.6*w*(A@Y-Y)
        if mu: Y=Y+mu*w*(A@Y-Y)
    return Y
def milieu(X,P,y0,y1):
    """Profil : points les plus en avant sur l'axe."""
    f=(np.abs(X[:,0])<.01)&P['use']&(X[:,1]>y0)&(X[:,1]<y1)&(X[:,2]>70)&(P['cup']<.01)&(P['Lin']@np.isin(np.arange(N),dedans(P)).astype(float)<.01); A=X[f]; return A[np.argsort(-A[:,1])]
def profil(X,P,cible,larg=7.,pos=True,zmin=118,y0=None,y1=None):
    """Amène la ligne de profil sur la courbe cible (y,z) ; l'effet s'éteint sur les côtés."""
    C=np.array(sorted(cible)); f=Pc(C[:,0],C[:,1]); A=milieu(X,P,C[0,0]-3,C[-1,0]+3); ys=np.arange(C[0,0],C[-1,0],.5); z=np.array([A[np.abs(A[:,1]-v)<1.2][:,2].max() if (np.abs(A[:,1]-v)<1.2).any() else np.nan for v in ys]); ok=~np.isnan(z); d=np.interp(ys,ys[ok],(f(ys)-z)[ok]); d*=np.minimum(lisse(0,1,(ys-C[0,0])/4),lisse(0,1,(C[-1,0]-ys)/4)); d=np.convolve(np.pad(d,3,'edge'),np.ones(7)/7,'valid')
    g=np.interp(X[:,1],ys,d,left=0,right=0); lar=larg if np.isscalar(larg) else np.interp(X[:,1],*larg); Y=X.copy(); Y[:,2]+=g*np.exp(-(X[:,0]/lar)**2)*lisse(zmin-12,zmin,X[:,2]); return Y
