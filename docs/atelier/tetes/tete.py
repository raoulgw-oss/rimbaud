from chemins import *
import numpy as np, sys, os, subprocess
from scipy.spatial import cKDTree
T=os.path.dirname(ICI)+'/'
D=np.load(T+'personnages/corps.npz'); base=D['base'].astype(float); F=D['F'].astype(int); N=13380
Z=np.load(T+'tetes/reglages.npz'); H=Z['points'].astype(int); NOMS=list(Z['noms']); FO=Z['formes'].astype(float)*1e-5; SIMPLE=Z['simple']
lv=D['zone_lips']; tete=(base[:,1]>1.24)
FT=F[tete[F].all(1)]
def former(w,V0=None):
    """w : dictionnaire ou vecteur des réglages."""
    V=(base if V0 is None else V0).copy(); d=np.zeros((len(H),3))
    for k,x in (w.items() if isinstance(w,dict) else zip(NOMS,w)):
        i=NOMS.index(k); d+=abs(x)*FO[i,0 if x<0 else 1]
    V[H]+=d; return V
def yeux(V,R0=None):
    """Replace les globes derrière les paupières : déplacement et taille suivent le bord, sans le traverser."""
    P=V.copy(); L=bords_yeux()
    for s in (0,1):
        q=np.flatnonzero((np.arange(len(V))>=N)&((base[:,0]>0)==(s==0))); c0=base[q].mean(0); l=L[s]; l=l[base[l,2]>c0[2]+.004]; a,b=base[l],V[l]; A,B_=a-a.mean(0),b-b.mean(0)
        k=np.clip((A*B_).sum()/(A*A).sum(),.86,1.12); c=b.mean(0)+k*(c0-a.mean(0)); R0b=np.linalg.norm(a-c0,axis=1)
        # les paupières ne doivent pas être traversées : recul du globe si besoin
        for _ in range(4):
            e=(np.linalg.norm(b-c,axis=1)-k*R0b); g=np.percentile(-e,85); c=c-[0,0,max(-.001,min(.0015,g))*.6]
        P[q]=(base[q]-c0)*k+c
    return P
_L=None
def bords_yeux():
    global _L
    if _L is None:
        c=[base[(np.arange(len(base))>=N)&((base[:,0]>0)==(s==0))].mean(0) for s in (0,1)]
        _L=[np.flatnonzero((np.linalg.norm(base-k,axis=1)<.0175)&(np.arange(len(base))<N)) for k in c]
    return _L
def couleurs(V,peau=(.66,.54,.46),iris=(.42,.47,.52)):
    C=np.tile(np.array(peau),(len(V),1)); C[lv]=C[lv]*[.80,.62,.60]
    for s in (-1,1):   # sourcils
        c=np.stack([np.linspace(.013,.052,14)*s, np.interp(np.linspace(0,1,14),[0,.6,1],[1.5700,1.5765,1.5680])],1); d=cKDTree(c).query(base[:,:2])[0]; C*=(1-.62*np.exp(-(d/.0042)**2)*(base[:,2]>.05))[:,None]
    for s in (0,1):
        q=np.flatnonzero((np.arange(len(V))>=N)&((base[:,0]>0)==(s==0))); c=base[q].mean(0); r=np.hypot(base[q,0]-c[0],base[q,1]-c[1]); av=base[q,2]>c[2]; C[q]=(.86,.83,.79); C[q[(r<.0062)&av]]=iris; C[q[(r<.0024)&av]]=.03
    h=(base[:,1]>1.625)|((base[:,2]<.035)&(base[:,1]>1.56)); C[h&(np.arange(len(V))<N)&~D['zone_ears']]=(.16,.11,.08); return C
def mp(f):
    subprocess.run([os.environ.get('PYTHON_REPERES','python3'),ICI+'/reperes.py',f],capture_output=True); return np.load(f.rsplit('.',1)[0]+'.npy')
