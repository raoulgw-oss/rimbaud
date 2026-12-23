"""Contrôle des dernières phalanges du rig V3 à 53 os, export contacts10.gd."""
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree
import sys
d=Path(sys.argv[1])
x=np.fromfile(d/'Humain_001.bin','<f4')
n=len(x)//14
v=x[:6*n].reshape(2,n,3)
ids=x[6*n:10*n].view('<i4').reshape(n,4)
w=x[10*n:].reshape(n,4)
mat=np.fromfile(d/'Humain_001.poses','<f4').reshape(132,53,4,3)
print("volume,angle,temps_ms,cote,pouce_index,index_majeur,majeur_annulaire,annulaire_auriculaire")
for offset in (0,19):
    groupes=[np.where(((ids==j+offset)&(w>.65)).any(1))[0] for j in (23,11,14,20,17)]
    for i,m in enumerate(mat):
        points=[]
        for g in groupes:
            tr=np.einsum('ij,ijkl->ikl',w[g],m[ids[g]])
            points.append(np.einsum('ij,ijk->ik',v[i//66,g],tr[:,:3])+tr[:,3])
        mm=[cKDTree(a).query(b)[0].min()*1000 for a,b in zip(points,points[1:])]
        print('%d,%d,%d,%s,%.3f,%.3f,%.3f,%.3f'%(i//66,90 if i%66<33 else -90,i%33*40,'D' if offset else 'G',*mm))
