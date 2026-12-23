"""Résumer les distances triangle à triangle des trois bancs."""
import csv
from pathlib import Path
import sys
src,out=map(Path,sys.argv[1:3])
def resume(d,n,nom):
    with (d/'e.csv').open() as f:
        lignes=list(csv.DictReader(f))
    assert len(lignes)==n*4,(nom,len(lignes),n)
    petite=min(lignes,key=lambda r:float(r['mm']))
    return [nom,len(lignes),sum(float(r['mm'])==0 for r in lignes),*(petite[k] for k in ('mm','image','volume','cote'))]
def sauver(nom,lignes):
    with (out/nom).open('w') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(['variante','mesures','contacts','min_mm','image_min','volume_min','cote_min'])
        w.writerows(lignes)
v=src/'apres34'
lignes=[resume(v/n,71,n) for n in ['actuel']+[f'v{i}' for i in range(100,107)]]
lignes.extend(resume(v/f'v{i}/pan',126,f'v{i}') for i in range(107,112))
lignes.extend(resume(src/f'bras{a}',126,f'bras{a}') for a in ['0','.4','.6','.8','1.0'])
sauver('variantes.csv',lignes)
lignes=[]
for test,n in [('controle',71),('stress',605),('stressi',605),('huit35',896),('huit35i',896),('petits',864)]:
    for surface in (['pan','mains'] if test!='petits' else ['mains']):
        cle=f'{test}_{surface}'
        lignes.append(resume(src/f'int_{cle}',n,cle))
for tri in [12638,6316,3158]:
    for v in ['avant','apres']:
        cle=f'lod_{tri}_{v}'
        lignes.append(resume(src/cle,71,cle))
sauver('contacts.csv',lignes)
