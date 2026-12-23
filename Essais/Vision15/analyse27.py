"""Comparer les surfaces des bottines et du pantalon à chaque niveau de détail."""
from pathlib import Path
import os,sys,subprocess,csv
dest,exe,*poses=map(Path,sys.argv[1:])
taille=53*12*4*2
paires=[]
for p in poses:
    data=p.read_bytes()
    assert len(data)%taille==0
    paires.extend(data[i:i+taille] for i in range(0,len(data),taille*int(os.environ.get("PAS","12"))))
with (dest/'ecarts.csv').open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['niveau','tests','contacts','minimum_mm','pose_min','volume','cote'])
    for d in sorted(dest.glob('[0-9]')):
        for nom in ['Tunique','Humain_001']:
            (d/(nom+'.poses')).write_bytes(b''.join(paires))
        result=subprocess.run([exe,str(len(paires))],cwd=d,capture_output=True,text=True,check=True)
        a=list(csv.DictReader(result.stdout.splitlines()))
        assert len(a)==4*len(paires)
        b=min(a,key=lambda r:float(r['mm']))
        w.writerow([d.name,len(a),sum(float(r['mm'])==0 for r in a),b['mm'],b['image'],b['volume'],b['cote']])
        f.flush()
