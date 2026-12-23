"""Reprendre le banc de surfaces pour mesurer l’espace entre les chaussures."""
from pathlib import Path
import struct,sys,subprocess,csv
import numpy as np
source,d,exe=map(Path,sys.argv[1:])
d.mkdir(exist_ok=True)
data=(source/'Tunique.bin').read_bytes()
n,total=struct.unpack_from('<ii',data)
p=np.frombuffer(data,'<f4',count=3*n,offset=8).reshape(-1,3)
faces=np.frombuffer(data,'<i4',count=total,offset=len(data)-4*total).reshape(-1,3)
poses=(source/'Tunique.poses').read_bytes()
images=len(poses)//(2*53*12*4)
assert images*2*53*12*4==len(poses)
for nom,signe in [('Tunique',-1),('Humain_001',1)]:
    tri=faces[(p[faces,0]*signe>0).all(axis=1)]
    assert len(tri)*6==total
    if signe==1:
        # Le banc attend deux côtés dans Humain_001. Le second reprend la chaussure
        # droite, ignorée à la lecture des résultats.
        tri=faces
    (d/(nom+'.bin')).write_bytes(struct.pack('<ii',n,tri.size)+data[8:-4*total-4*n]+np.ones(n,'<i4').tobytes()+tri.tobytes())
    (d/(nom+'.poses')).write_bytes(poses)
result=subprocess.run([exe,str(images)],cwd=d,capture_output=True,check=True,text=True)
a=[r for r in csv.DictReader(result.stdout.splitlines()) if r['cote']=='g']
assert len(a)==images*2
with (d/'espace.csv').open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['image','volume','mm'])
    for r in a:w.writerow([r['image'],r['volume'],r['mm']])
print(min(a,key=lambda r:float(r['mm'])))
