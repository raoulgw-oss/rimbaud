"""Corps nu commun (MakeHuman hm08, CC0) tel que Codex l'a accordé au squelette à 53 os.
usage : blender-py corps.py Humain-V3.blend atelier.glb corps.npz
Sources : branche sources-blender, HumainV3k/source/Humain-V3.blend et Relais/Vision15/jeu/atelier.glb.
Écrit le repos, les formes (âge, muscle, mince…), les coordonnées d'image, les poids et les zones."""
import json, struct, sys
import bpy
import numpy as np

bpy.ops.wm.open_mainfile(filepath=sys.argv[1])
b = open(sys.argv[2], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; J = json.loads(b[20:20 + n])
os_ = [J['nodes'][i]['name'] for i in J['skins'][0]['joints']]
o = bpy.data.objects['Corps']; m = o.data
axes = lambda P: np.stack([P[:, 0], P[:, 2], -P[:, 1]], 1)


def lire(k):
    P = np.zeros(len(m.vertices) * 3); k.data.foreach_get('co', P); return axes(P.reshape(-1, 3))


noms = [g.name for g in o.vertex_groups]
base = lire(m.shape_keys.key_blocks[0]); formes = {k.name: lire(k) - base for k in m.shape_keys.key_blocks[1:]}
G = np.zeros((len(m.vertices), len(noms)), 'f4')
for v in m.vertices:
    for g in v.groups: G[v.index, g.group] = g.weight
W = np.stack([G[:, noms.index(k)] if k in noms else np.zeros(len(G), 'f4') for k in os_], 1)
ordre = np.argsort(-W, 1, kind='stable')[:, :4]; poids = np.take_along_axis(W, ordre, 1); poids /= np.maximum(poids.sum(1, keepdims=True), 1e-9)
zones = {k: G[:, noms.index(k)] > .5 for k in ('body', 'helper-l-eye', 'helper-r-eye', 'lips', 'ears', 'scalp', 'fingernails', 'toenails', 'nipple', 'genitals', 'helper-tights', 'helper-skirt', 'joint-l-eye', 'joint-r-eye')}
uv = np.zeros(len(m.loops) * 2); m.uv_layers[0].data.foreach_get('uv', uv); uv = uv.reshape(-1, 2)
F, L = [], []   # triangles : sommets et coins (l'image a des coutures)
for p in m.polygons:
    v = list(p.vertices); l = list(p.loop_indices)
    for i in range(1, len(v) - 1): F.append([v[0], v[i], v[i + 1]]); L.append([l[0], l[i], l[i + 1]])
quads = np.array([list(p.vertices) if len(p.vertices) == 4 else list(p.vertices) + [p.vertices[-1]] for p in m.polygons]); coins = np.array([list(p.loop_indices) if len(p.vertices) == 4 else list(p.loop_indices) + [p.loop_indices[-1]] for p in m.polygons])
np.savez_compressed(sys.argv[3], base=base.astype('f4'), F=np.array(F), L=np.array(L), quads=quads, coins=coins, uv=uv.astype('f4'), os=ordre.astype('u1'), poids=poids.astype('f4'), noms_os=np.array(os_),
                    **{'forme_' + k: v.astype('f4') for k, v in formes.items()}, **{'zone_' + k: v for k, v in zones.items()})
print('corps', len(base), 'sommets', {k: int(v.sum()) for k, v in zones.items()})
