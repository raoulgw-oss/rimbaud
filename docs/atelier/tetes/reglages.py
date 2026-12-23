"""Réglages de forme de la tête commune : front, orbites, paupières, nez, lèvres, mâchoire, oreilles, crâne…
usage : python3 reglages.py targets.npz ../personnages/corps.npz reglages.npz
Source : MakeHuman 1.3.2 (paquet PyPI « makehuman », fichier data/targets.npz), formes CC0. Le corps commun de Codex
garde l'ordre des points de MakeHuman (hm08) : chaque réglage s'y applique tel quel, à l'échelle 0,1.
Chaque réglage va de -1 (« decr ») à 1 (« incr ») ; gauche et droite sont réunies, l'asymétrie a ses propres réglages."""
import sys
import numpy as np

Z = np.load(sys.argv[1], allow_pickle=True); D = np.load(sys.argv[2]); base = D['base'].astype(float); N = 13380; H = np.flatnonzero(base[:N, 1] > 1.36)
noms = [x[8:-7] for x in Z.files if x.endswith('.vector') and Z[x].ndim == 2 and len(Z[x])]
P = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
fondu = P(1.385, 1.450, base[:N, 1])[:, None]; col = (np.abs(base[:N, 1] - 1.425) < .02)


def forme(n):
    V = np.zeros((19200, 3)); V[Z['targets/' + n + '.index']] = Z['targets/' + n + '.vector'] * 1e-4; return V[:N]


R = {}
OPP = [('-decr', '-incr'), ('-down', '-up'), ('-in', '-out'), ('-backward', '-forward'), ('-concave', '-convex'), ('-compress', '-uncompress')]
for dossier in ('head', 'forehead', 'eyebrows', 'eyes', 'nose', 'mouth', 'cheek', 'chin', 'ears', 'neck'):
    L = [n for n in noms if n.startswith(dossier + '/')]
    for n in L:
        court = n.split('/')[1]
        if court.startswith('r-'): continue
        f = lambda m: forme(dossier + '/' + m) + (forme(dossier + '/r-' + m[2:]) if m.startswith('l-') else 0)
        nom = court[2:] if court.startswith('l-') else court
        for a, z in OPP:
            if court.endswith(z): R[nom[:-len(z)] + {'-up': '-y', '-out': '-x', '-forward': '-z'}.get(z, '')] = (f(court[:-len(z)] + a), f(court)); break
            if court.endswith(a): break
        else: R[nom] = (None, f(court))
for n in noms:   # asymétrie : le même geste d'un côté (-1) ou de l'autre (1)
    if n.startswith('asym/asym-') and n.endswith('-l'): R[n[5:-2]] = (forme(n), forme(n[:-1] + 'r'))
six = ['macrodetails/%s-%s-young' % (e, s) for e in ('caucasian', 'african', 'asian') for s in ('male', 'female')]; moyenne = sum(forme(n) for n in six) / 6
for nom, n in (('type-europe-homme', six[0]), ('type-europe-femme', six[1]), ('type-afrique-homme', six[2]), ('type-asie-homme', six[4]), ('type-europe-age', 'macrodetails/caucasian-male-old'), ('type-afrique-age', 'macrodetails/african-male-old')):
    V = forme(n) - moyenne; V = V - V[col].mean(0); V[:, 1] -= 0; R[nom] = (None, V)
sortie = {}; garde = []
for k, (a, z) in R.items():
    if max(np.abs(z[H]).max(), 0 if a is None else np.abs(a[H]).max()) < 2e-4: continue
    q = [np.zeros((len(H), 3)) if a is None else (a * fondu)[H], (z * fondu)[H]]; sortie[k] = np.round(np.stack(q) * 1e5).astype('i2'); garde.append(k)   # centièmes de millimètre
np.savez_compressed(sys.argv[3], points=H.astype('u2'), noms=np.array(garde), simple=np.array([R[k][0] is None for k in garde]), formes=np.stack([sortie[k] for k in garde])); print(len(garde), 'réglages,', len(H), 'points'); print(' '.join(garde))
