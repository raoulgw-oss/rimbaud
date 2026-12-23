import csv,sys
from pathlib import Path
with Path(sys.argv[1]).open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['variante','volume','phase','cap','flexion_max_deg','inclinaison_abs_deg','torsion_abs_deg','extension_min_deg'])
    for p in map(Path,sys.argv[2:]):
        with (p/'cheville.csv').open() as g:a=list(csv.DictReader(g))
        for q in ['0','1']:
            for phase in ['rassemblement','marche','pivot']:
                for angle in (['45'] if phase!='pivot' else ['45','-45','90','135','-135','180']):
                    b=[r for r in a if r['volume']==q and r['cap']==angle and r['segment']==('pivot' if phase=='pivot' else 'marche') and (phase!='rassemblement' or float(r['temps'])>=2.16)]
                    assert b
                    w.writerow([p.name,q,phase,angle,max(float(r['flexion']) for r in b),max(abs(float(r['inclinaison'])) for r in b),max(abs(float(r['torsion'])) for r in b),min(float(r['flexion']) for r in b)])
