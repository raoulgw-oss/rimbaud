"""Relevés du genou dans le repère du pied, par série de poses à 100 Hz."""
from pathlib import Path
import numpy as np
import csv,sys
src,out=map(Path,sys.argv[1:])
def charger(d):
    data=list(csv.DictReader((d/'cheville.csv').open()))
    assert len(data)==10200
    return data
def calcul(rows):
    groupes={}
    for x in rows:
        key=x['volume'],x['cap'],x['cote']
        groupes.setdefault(key,[]).append(float(x['genou_mm'])*(1 if x['cote']=='_l' else -1))
    v,a=[np.concatenate([np.diff(z,n)*100**n for z in groupes.values()]) for n in [1,2]]
    return [len(rows),*(round(max(abs(float(x[c])) for x in rows),5) for c in ('genou_mm','axe_deg','torsion','flexion')),round(max(abs(v)),2),round(np.sqrt(np.mean(v*v)),2),round(max(abs(a)),1),round(np.sqrt(np.mean(a*a)),1)]
entete=['mesures','deport_max_mm','axe_max_deg','torsion_max_deg','flexion_max_deg','v_max_mm_s','v_rms_mm_s','a_max_mm_s2','a_rms_mm_s2']
ref=charger(src/'p10')
marche=[x for x in ref if x['segment']=='marche']
with (out/'variantes.csv').open('w') as f,(out/'caps.csv').open('w') as g:
    w=csv.writer(f,lineterminator='\n')
    u=csv.writer(g,lineterminator='\n')
    w.writerow(['variante','marche_identique',*entete])
    u.writerow(['version','volume','cap',*entete])
    for nom in ['p10','p05','0p','-p05','-p10']+[f'{s}{i}' for s in 'defghi' for i in range(1,6)]:
        data=charger(src/nom)
        pivot=[x for x in data if x['segment']=='pivot']
        w.writerow([nom,int([x for x in data if x['segment']=='marche']==marche),*calcul(pivot)])
        if nom in ('p10','i5'):
            for q in ['0','1']:
                for angle in ['45','-45','135','-135','90','180']:
                    u.writerow([36 if nom=='p10' else 37,q,angle,*calcul([x for x in pivot if x['volume']==q and x['cap']==angle])])
