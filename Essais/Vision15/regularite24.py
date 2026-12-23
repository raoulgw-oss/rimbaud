"""Comparer les vitesses des six os à pas de temps identique."""
import csv,sys
import numpy as np
from pathlib import Path

def charger(d):
    return np.loadtxt(Path(d)/'cycle.csv',delimiter=',')[:,2:].reshape(2,2001,6,3)

dest=Path(sys.argv[1])
ref=charger(sys.argv[2])
with (dest/'regularite.csv').open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['serie','volume','os','variation_max_mm_s','variation_rms_mm_s','ecart_max_mm','ecart_rms_mm','amplitude_z_mm'])
    for d in sys.argv[2:]:
        a=charger(d)
        delta=np.linalg.norm(np.diff(a,n=2,axis=1),axis=-1)/.002
        e=np.linalg.norm(a-ref,axis=-1)
        assert np.array_equal(a[:,:,[0,5]],ref[:,:,[0,5]])
        for q in range(2):
            for j,os in enumerate(['tete','coude_g','poignet_g','coude_d','poignet_d','bassin']):
                values=[delta[q,:,j].max(),np.mean(delta[q,:,j]**2)**.5,e[q,:,j].max(),np.mean(e[q,:,j]**2)**.5,np.ptp(a[q,270:811,j,2])]
                w.writerow([Path(d).name,q,os,*[round(r,4) for r in values]])
