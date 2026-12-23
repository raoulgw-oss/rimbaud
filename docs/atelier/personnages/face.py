"""Tête modelée par Codex (celle de Cowasjee), rapportée au corps commun point par point.
usage : python3 face.py ../humain/sources/generique_v38.glb corps.npz face.npz
Écrit les traits en volume, la peinture de la peau par rapport à son teint moyen, les yeux, les sourcils et la moustache."""
import json, struct, sys
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

T_ = {5120: 'i1', 5121: 'u1', 5122: 'i2', 5123: 'u2', 5125: 'u4', 5126: 'f4'}; N_ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; J = json.loads(b[20:20 + n]); B = b[28 + n:]


def acc(i):
    a = J['accessors'][i]; c = N_[a['type']]; lire = lambda x, n, typ: np.frombuffer(B, '<' + T_[typ], n, J['bufferViews'][x['bufferView']].get('byteOffset', 0) + x.get('byteOffset', 0))
    R = lire(a, a['count'] * c, a['componentType']).reshape(-1, c) if 'bufferView' in a else np.zeros((a['count'], c), T_[a['componentType']])
    if 'sparse' in a: s = a['sparse']; R = R.copy(); R[lire(s['indices'], s['count'], s['indices']['componentType'])] = lire(s['values'], s['count'] * c, a['componentType']).reshape(-1, c)
    return R


def piece(nom):
    m = J['meshes'][next(x for x in J['nodes'] if x['name'] == nom)['mesh']]; q = m['primitives'][0]; A = q['attributes']; C = acc(A['COLOR_0'])[:, :3].astype(float)
    if J['accessors'][A['COLOR_0']]['componentType'] == 5123: C = C / 65535
    B_ = acc(q['targets'][1]['POSITION']).astype(float) if len(q.get('targets', [])) > 1 else 0.
    return acc(A['POSITION']).astype(float), acc(q['indices']).reshape(-1, 3).astype(int), np.clip(C, 0, 1) ** (1 / 2.2), B_


def morceaux(V, F):
    l = np.unique(np.round(V * 1e5), axis=0, return_inverse=True)[1].ravel(); m = l.max() + 1
    return connected_components(coo_matrix((np.ones(2 * len(F)), (np.r_[l[F[:, 0]], l[F[:, 1]]], np.r_[l[F[:, 1]], l[F[:, 2]]])), (m, m)), False)[1][l]


D = np.load(sys.argv[2]); base, BF = D['base'].astype(float), D['F']; V, F, C, VB = piece('Humain.001')
# Les deux maillages ont la même construction : on part des points restés en place, puis on suit les arêtes communes.
d, i = cKDTree(base).query(V); m = np.where(d < 1e-5, i, -1); A = {(t[a], t[b_]): t[c] for t in BF.tolist() for a, b_, c in ((0, 1, 2), (1, 2, 0), (2, 0, 1))}
while True:
    avant = (m < 0).sum()
    for t in F.tolist():
        for a, b_, c in ((0, 1, 2), (1, 2, 0), (2, 0, 1)):
            if m[t[c]] < 0 <= min(m[t[a]], m[t[b_]]): m[t[c]] = A.get((m[t[a]], m[t[b_]]), A.get((m[t[b_]], m[t[a]]), -1))
    if (m < 0).sum() == avant: break
k = np.flatnonzero(m < 0)   # un globe n'a gardé aucun point en place : il suit l'ordre des points de l'autre
if len(k):
    reste = np.setdiff1d(np.arange(13380, len(base)), m); assert len(reste) == len(k); m[k] = reste
assert len(np.unique(m)) == len(m)
teint = np.median(C[(V[:, 1] > 1.50) & (V[:, 1] < 1.62) & (V[:, 2] > .05) & (m < 13380)], 0); X = dict(points=m, traits=(V - base[m]).astype('f4'), traits_b=np.asarray(VB, 'f4'), peinture=(C / teint).astype('f4'), teinte=C.astype('f4'), teint=teint)
for nom in ('Portrait', 'Moustache'):
    V, F, C, VB = piece(nom); X.update({nom + '_V': V.astype('f4'), nom + '_F': F, nom + '_C': C.astype('f4'), nom + '_B': np.asarray(VB, 'f4'), nom + '_m': morceaux(V, F)})
np.savez_compressed(sys.argv[3], **X); print('face', len(m), 'points, teint', teint.round(3))
