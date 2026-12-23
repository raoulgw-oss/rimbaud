"""Mesures du rassemblement en coordonnées monde, temps du pas de référence."""
import csv,sys
from pathlib import Path
import numpy as np
with Path(sys.argv[1]).open('w') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow('serie volume distance pointe_min_mm pointe_vitesse_descente_max_mm_s talon_vitesse_descente_max_mm_s pointe_accel_z_max_m_s2 flexion_accel_max_deg_s2 pointe_vitesse_descente_60ms_mm_s talon_500ms_mm derive_pointe_apres_498ms_mm'.split())
 for p in map(Path,sys.argv[2:]):
  a=np.loadtxt(p/'roule.csv',delimiter=',',skiprows=1)
  assert a.shape==(2710,8)
  for q in (0,1):
   for z in np.unique(a[:,1]):
    b=a[(a[:,1]==z)&(a[:,0]==q)&(a[:,2]>=270)]
    v=np.diff(b[:,3:],axis=0)/.002
    accel=np.diff(v,axis=0)/.002
    pfin=b[b[:,2]>=498][:,[3,5]]
    mesure=[b[:,3].min(),-v[:,0].min(),-v[:,1].min(),np.max(np.abs(accel[:,2]))/1000,np.max(np.abs(accel[:,4])),-v[-30:,0].min(),b[b[:,2]==500,4][0],np.linalg.norm(pfin-pfin[0],axis=1).max()]
    w.writerow([p.name,q,z,*np.round(mesure,5)])
