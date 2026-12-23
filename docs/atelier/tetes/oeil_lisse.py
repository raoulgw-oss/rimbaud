from chemins import *; import sys
from oeil import *
def laplacien(q,n,use):
    E=np.unique(np.sort(np.stack([q,np.roll(q,-1,1)],-1).reshape(-1,2),1),axis=0); A=sp.csr_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(n,n)); d=np.maximum(np.asarray(A.sum(1)).ravel(),1); return sp.diags(1/d)@A
def raccorder(X,P,r0=6.3,r1=12.6,force=1.,fond=None,it=0):
    """Surface à courbure régulière entre le pli (fixe) et le visage (fixe) : bilaplacien."""
    from scipy.sparse.linalg import spsolve
    n=len(X); A=laplacien(P['q'],n,P['use']); L=sp.identity(n)-A; L2=(L@L).tocsr(); rho=P['rho'].copy()
    # au-delà de 12 anneaux : distance à l'œil
    Y=X.copy(); 
    for s in (1,-1):
        c=np.array([32*s,1553]); dd=np.hypot((P['X'][:,0]-c[0])/1.18,P['X'][:,1]-c[1]); av=(P['X'][:,2]>100)&(P['X'][:,0]*s>1.)&P['use']&(P['cup']<.01)
        fr=av&(((rho>r0)&(rho<=12))|((rho>50)&(dd<fond))); I=np.flatnonzero(fr); F_=np.flatnonzero(~fr); M=L2[I]; Y[I]=spsolve(M[:,I].tocsc(),-(M[:,F_]@Y[F_]))
    return Y
if __name__=='__main__':
    P=preparer(); X=poser_yeux(P); X=raccorder(X,P,r0=float(sys.argv[1]) if len(sys.argv)>1 else 6.3,fond=float(sys.argv[2]) if len(sys.argv)>2 else 24.); scene(X,P)
    vues(None,ranger('y1.jpg'),taille=(620,420),c=(0,1.553,.10),f=9500,angles=(0,-38,-90)); vues(None,ranger('y2.jpg'),taille=(620,760))
    from PIL import Image
    a=Image.open(ranger('y1.jpg')); b=Image.open(ranger('y2.jpg')); S=Image.new('RGB',(1860,1180)); S.paste(a,(0,0)); S.paste(b,(0,420)); S.save(ranger('deux.jpg'),quality=92)
