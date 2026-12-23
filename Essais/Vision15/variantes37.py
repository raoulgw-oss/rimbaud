"""Reconstituer les témoins et variantes du pivot sur une copie de la révision 36."""
from pathlib import Path
import sys
jeu,sortie=map(lambda s:Path(s).resolve(),sys.argv[1:])
def variante(nom,ouverture=None,famille=None,k=None):
    dossier=sortie/nom
    dossier.mkdir(parents=True)
    textes={f:(jeu/f).read_text() for f in ('pas.gd','humain_v3.gd','foulee.gd')}
    textes['cheville28.gd']=Path(__file__).with_name('axe37.gd').read_text()
    corps=textes['humain_v3.gd']
    if ouverture is not None:
        corps=corps.replace('Vector3(s*.10,0,1)',f'Vector3(s*{ouverture},0,1)')
    else:
        if famille in 'de':
            corps=corps.replace('rot:Basis):','rot:Basis,ouverture:float=.10):').replace('Vector3(s*.10,0,1)','Vector3(s*ouverture,0,1)')
            phase='clampf(s*tr.origin.x/.021,0.,1.)' if famille=='d' else 'smoothstep(0.,.85,p)*smoothstep(0.,.85,n+1.-p)*force'
            facteur=f'.10-{k}*'+('smoothstep(.0,1.,appui)' if famille=='d' else 'appui')
        else:
            rampe,expression={
                'f':('.85','.14*tanh((travers-.006)/(.14*maxf(.065,rayon)))'),
                'g':('.94','(.07+.10*tanh((travers-.011)/.011))'),
                'h':('1.05','(.085+.085*tanh((travers-.011)/.011))'),
                'i':('1.15','(.078+.105*tanh((travers-.011)/.011))')
            }[famille]
            phase=f'smoothstep(0.,{rampe},p)*smoothstep(0.,{rampe},n+1.-p)*force'
            facteur=f'{k}*appui'
            corps=corps.replace('rot:Basis):','rot:Basis,guidage:float=0.):')
            corps=corps.replace('  orienter(hanche,genou,b-a)',f'''  if guidage>0.:
   var travers=rot.x.dot(b-cible)*s
   var rayon=sqrt(maxf(0,l1*l1-avance*avance))
   var correction=guidage*{expression}
   pli=(Basis(Vector3.UP,cap)*Vector3(s*(.10-correction),0,1)).slide(dir).normalized()
   b=a+dir*avance+pli*rayon
  orienter(hanche,genou,b-a)''')
        textes['foulee.gd']=textes['foulee.gd'].replace('  h.placer_pied(s,cible,rot)',f'''  if pivot and not avec_canne and h.get_script().resource_path=="res://pas.gd":
   var appui:={phase}
   h.placer_pied(s,cible,rot,{facteur})
  else:h.placer_pied(s,cible,rot)''')
    textes['humain_v3.gd']=corps
    for fichier,s in textes.items():
        for f in textes:s=s.replace('res://'+f,str(dossier/f))
        (dossier/fichier).write_text(s)
for valeur in ['.10','.05','0.','-.05','-.10']:
    variante(valeur.replace('.','p'),valeur)
for famille in 'defghi':
    for i,k in enumerate([.03,.06,.09,.12,.15] if famille in 'de' else [.35,.50,.65,.80,1.],1):
        variante(f'{famille}{i}',famille=famille,k=k)
