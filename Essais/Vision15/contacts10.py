"""Distance aux sommets de la tunique pour les mains du générique."""
import sys
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

def poses(d,nom):
    data=np.fromfile(d/(nom+'.bin'),dtype='<f4')
    n=data.size//14
    xyz=data[:6*n].reshape(2,n,3)
    ids=data[6*n:10*n].view('<i4').reshape(n,4)
    poids=data[10*n:].reshape(n,4)
    matrices=np.fromfile(d/(nom+'.poses'),dtype='<f4').reshape(132,53,4,3)
    # Extrémités distales du maillage bras, hors zones des poignets de manche.
    seuil=.386 if "--pouces" in sys.argv else .426
    mask=np.abs(xyz[0,:,0])>seuil if nom!='Tunique' else xyz[0,:,1]<1.16
    for i,mat in enumerate(matrices):
        v=xyz[i//66,mask]
        tr=np.einsum('ij,ijkl->ikl',poids[mask],mat[ids[mask]])
        yield np.einsum('ij,ijk->ik',v,tr[:,:3])+tr[:,3]

d=Path(sys.argv[1])
print('volume,angle,temps_ms,gauche_mm,droite_mm')
for i,(main,tissu) in enumerate(zip(poses(d,'Humain_001'),poses(d,'Tunique'))):
    arbre=cKDTree(tissu)
    valeurs=[arbre.query(main[main[:,0]*s>0])[0].min()*1000 for s in (1,-1)]
    print('%d,%d,%d,%.3f,%.3f'%(i//66,90 if i%66<33 else -90,i%33*40,*valeurs))
