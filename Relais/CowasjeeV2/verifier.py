exec(open('../Vision15/prepare.py').read().split('g,b=read')[0])
import numpy as np
old,_=read('../Vision15/jeu/atelier.glb')
g,b=read('jeu/Cowasjee.glb')
assert g['nodes'][:53]==old['nodes'][:53]
assert g['skins'][0]['joints']==old['skins'][0]['joints']
for i in g['accessors']:
 a=g['bufferViews'][i['bufferView']]
 if i['componentType']==5126:
  assert np.isfinite(np.frombuffer(b,dtype='<f4',count=a['byteLength']//4,offset=a['byteOffset'])).all()
print('Squelette V3 identique, 53 os, valeurs finies. Pose',g['animations'][0]['name'])
