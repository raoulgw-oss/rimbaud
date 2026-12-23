"""Conserver le minimum de chaque main et l'ensemble des contacts observés."""
import sys,csv
from pathlib import Path
from collections import defaultdict
dest=Path(sys.argv[1])
with (dest/'resultats.csv').open('w') as synthese,(dest/'contacts.csv').open('w') as details:
    bilan=csv.writer(synthese,lineterminator='\n')
    exemples=csv.writer(details,lineterminator='\n')
    bilan.writerow(['serie','volume','main','nombre','minimum_mm','image_min','contacts'])
    exemples.writerow(['serie','volume','main','image','angle','temps_pivot_s','origine_s','mm'])
    for dossier in sys.argv[2:]:
        dossier=Path(dossier)
        groupes=defaultdict(list)
        with (dossier/'parcours.csv').open() as f:
            poses=list(csv.DictReader(f))
        with (dossier/'mesure.csv').open() as f:
            for r in csv.DictReader(f):
                groupes[r['volume'],r['cote']].append((float(r['mm']),int(r['image'])))
        assert len(groupes)==4
        for (v,c),a in sorted(groupes.items()):
            assert len(a)==len(poses)
            d,k=min(a)
            bilan.writerow([dossier.name,v,c,len(a),d,k,sum(x==0 for x,i in a)])
            for x,i in a:
                if x==0 or i==k:
                    p=poses[i]
                    exemples.writerow([dossier.name,v,c,i,p.get('angle',''),p.get('t',''),p.get('origine',''),x])
