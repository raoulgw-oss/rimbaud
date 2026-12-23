from pathlib import Path
import csv,sys
import numpy as np
base=np.loadtxt(Path(sys.argv[2])/'arrets.csv',delimiter=',',skiprows=1)
cas=(base[:,3]>0)&(base[:,3]<=.12)
with Path(sys.argv[1]).open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['serie','cas','distance_max_mm','retard_max_ms','recul_mm','sol_min_mm','derive_mm','vitesse_verticale_max_mm_s','variation_verticale_max_mm_s'])
    for dossier in sys.argv[2:]:
        a=np.loadtxt(Path(dossier)/'arrets.csv',delimiter=',',skiprows=1)
        assert a.shape==(120,11)
        assert np.array_equal(base[:,:4],a[:,:4])
        assert np.max(np.abs(base[~cas,4:6]-a[~cas,4:6]))<.001
        if dossier!=sys.argv[2]:
            assert np.allclose(base[cas,4]-a[cas,4],460.,atol=.001)
        b=a[cas]
        w.writerow([Path(dossier).name,len(b),*b[:,4:7].max(0),b[:,7].min(),*b[:,8:].max(0)])
