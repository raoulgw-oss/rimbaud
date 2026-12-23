"""Comparer les relevés des courbes et trois sommets sur la semelle mobile."""
import csv,sys,re
from pathlib import Path
import numpy as np
root,sortie=map(Path,sys.argv[1:])
def reglages(d):
    if d.name=='base':return ['0.08','','','','','1']
    s=(d/'foulee.gd').read_text()
    valeurs=[re.search('var '+nom+r':=([.0-9]+)',s)[1] for nom in ['attente','rampe','arrondi']]
    if ':lift=pow' not in s:return valeurs+['','','1']
    ligne=s.split(':lift=pow')[1].splitlines()[0]
    return valeurs+[ligne.split('u-')[1].split(')')[0],ligne.split('))),')[1].split(')')[0],ligne.split('*force*')[1] if '*force*' in ligne else '1']
def mesures(d):
    a=np.loadtxt(d/'trajectoires.csv',delimiter=',',skiprows=1).reshape(36,85,3,8)
    pos=a[:,:,:,5:]
    v=np.diff(pos,axis=1)/4.
    acc=np.diff(v,axis=1)/.004
    ref=np.where((a[:,:,:,3]<160)[:,:,:,None],pos[:,2:3,:,[0,2]],pos[:,-3:-2,:,[0,2]])
    ecart=np.linalg.norm(pos[:,:,:,[0,2]]-ref,axis=-1)[:,2:-2]
    hauteur=pos[:,2:-2,:,1]
    appuis=list(csv.DictReader((d/'appuis31.txt').read_text().splitlines()[2:]))
    assert len(appuis)==36
    torsion=max(abs(float(r['torsion'])) for r in csv.DictReader((d/'cheville.csv').open()) if r['segment']=='pivot')
    return [max(float(r[k]) for r in appuis) for k in ('derive_porteur_mm','levee_mobile_mm','vitesse_lacet_max_deg_s','acceleration_lacet_max_deg_s2')]+[torsion,np.linalg.norm(v,axis=-1).max(),np.linalg.norm(acc,axis=-1).max(),abs(v[...,1]).max(),abs(v[:,-11:,:,1]).max(),ecart[hauteur<.5].max(),ecart[hauteur<1].max()]
with (sortie/'variantes.csv').open('w',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow('version,attente,rampe,arrondi,attente_vol,exposant,gain,derive_mm,levee_mm,lacet_deg_s,accel_deg_s2,torsion_deg,v_m_s,a_m_s2,vy_m_s,vy_fin36ms_m_s,ecart_sous_0_5mm,ecart_sous_1mm'.split(','))
    for i in ['base',*'abcdefghijklmnopqrstuvwx']:
        d=root/i
        w.writerow([i,*reglages(d),*[round(float(x),6) for x in mesures(d)]])
