"""Relevés du premier pas à 4 ms et départs sur douze phases du repos."""
from pathlib import Path
import numpy as np
import sys,csv
root,out=map(Path,sys.argv[1:])
def charger(d,nom):
    return list(csv.reader((d/(nom+'.csv')).open()))[1:]
def series(nom):
    lignes=charger(root,nom)
    for sub in ['variantes','complement']:
        if sub=='complement' and nom!='phases':continue
        if (root/sub/(nom+'.csv')).exists():lignes.extend(charger(root/sub,nom))
    return lignes
a=series('elan')
b=series('phases')
versions=list(dict.fromkeys(r[0] for r in a))
assert len(versions)==16
def tableau(lignes,nom,depart):
    return np.array([r[depart:] for r in lignes if r[0]==nom],float)
with (out/'variantes.csv').open('w',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow('version,distance,bassin_v0_mm_s,bassin_pic_mm_s,bassin_acc_m_s2,bassin_max_mm,tete_v0_mm_s,tete_pic_mm_s,tete_acc_m_s2,genou_min_deg,genou_max_deg,pic_tete_12phases_mm_s,variation_v_depart_mm_s'.split(','))
    for nom in versions:
        p=tableau(a,nom,4).reshape(2,3,141,-1)
        phases=tableau(b,nom,3)
        assert phases.shape==(24,5)
        for j,dist in enumerate((1.84,.23,.07)):
            u=p[:,j,:136]
            v=np.diff(u,axis=1)/.004
            acc=np.diff(v,axis=1)/4.
            stats=[v[:,0,0],v[:,:,0],acc[:,:,0],u[:,:,0],v[:,0,2],v[:,:,2],acc[:,:,2],u[:,:,5:7].min(),u[:,:,5:7].max()]
            extra=[phases[:,1].max(),phases[:,4].max()] if j==0 else ['','']
            w.writerow([nom,dist,*[round(float(abs(x).max()),4) for x in stats],*extra])
for nom in ('elan','phases'):
    lignes=series(nom)
    with (out/(nom+'.csv')).open('w',newline='') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(next(csv.reader((root/(nom+'.csv')).open())))
        w.writerows(r for r in lignes if r[0] in ('temoin','b24'))
p=tableau(a,'temoin',4).reshape(6,141,-1)
r=tableau(a,'b24',4).reshape(6,141,-1)
print('Écart maximal des chevilles en x en mm',abs(p[:,:,7:]-r[:,:,7:]).max())
print('Écart après 540 ms sur les positions et angles relevés',abs(p[:,135:]-r[:,135:]).max())
