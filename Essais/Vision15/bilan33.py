"""Comparer les cinq amorces du pivot de 320 ms aux mesures du modèle retenu."""
import csv,sys
from pathlib import Path
import numpy as np
sources,out=map(Path,sys.argv[1:])
def charger(path):
    lignes=list(csv.reader(path.open()))[1:]
    assert len(lignes)%688==0
    return [(lignes[i][0],np.array([r[4:] for r in lignes[i:i+688]],float).reshape(8,86,-1)) for i in range(0,len(lignes),688)]
essais=charger(sources)
t,r=charger(out/'depart.csv')
assert np.array_equal(t[1],essais[0][1])
assert np.max(abs(r[1]-dict(essais)['a3']))<.001
assert np.max(abs(r[1][:,80:]-t[1][:,80:]))<.001
print('Écart aux positions de la variante a3 en mm',abs(r[1]-dict(essais)['a3']).max())
print('Écart à partir de 320 ms en mm',abs(r[1][:,80:]-t[1][:,80:]).max())
print('Écart maximal des chevilles en x et y en mm',abs(r[1][:,:,5:]-t[1][:,:,5:]).max())
with (out/'variantes.csv').open('w',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow('version,bassin_v0_mm_s,bassin_pic_mm_s,bassin_acc_m_s2,bassin_max_mm,bassin_80ms_mm,tete_v0_mm_s,tete_pic_mm_s,tete_acc_m_s2'.split(','))
    for nom,p in [t,*essais[1:],r]:
        p=p[:,:81]
        v=np.diff(p,axis=1)/.004
        a=np.diff(v,axis=1)/4
        stats=[v[:,0,0],v[:,:,0],a[:,:,0],p[:,:,0],p[:,20,0],v[:,0,2],v[:,:,2],a[:,:,2]]
        w.writerow([nom,*[round(float(abs(x).max()),4) for x in stats]])
