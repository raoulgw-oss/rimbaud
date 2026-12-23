"""Contrôler les écarts main-tunique du pas court et des changements de direction."""
import csv,sys
from pathlib import Path
from collections import defaultdict
with Path(sys.argv[1]).open('w') as f:
    sortie=csv.writer(f,lineterminator='\n')
    sortie.writerow(['serie','action','valeur','volume','main','nombre','minimum_mm','contacts'])
    for chemin in sys.argv[2:]:
        d=Path(chemin)
        with (d/'parcours.csv').open() as source:
            poses=list(csv.DictReader(source))
        groupes=defaultdict(list)
        with (d/'mesure.csv').open() as source:
            for row in csv.DictReader(source):
                p=poses[int(row['image'])]
                cle=('longueur_m',p['longueur']) if 'longueur' in p else ('cap_deg',p['angle'])
                groupes[(*cle,row['volume'],row['cote'])].append(float(row['mm']))
        assert sum(map(len,groupes.values()))==4*len(poses)
        for k,mesures in sorted(groupes.items()):
            sortie.writerow([d.name,*k,len(mesures),min(mesures),mesures.count(0)])
