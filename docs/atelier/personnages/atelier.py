"""Atelier des personnages nommés : corps commun, pose, étoffes drapées, cheveux, écriture du modèle.
Tout se modèle dans la pose finale, puis revient à la pose de liaison du squelette commun."""
import json, struct
from os.path import join
import numpy as np
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes
from tete import ICI, Tete, bruit, creux, lisse, normales

T_ = {5120: 'i1', 5121: 'u1', 5122: 'i2', 5123: 'u2', 5125: 'u4', 5126: 'f4'}
N_ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def rot(axe, deg):
    a = np.asarray(axe, float); a = a / np.linalg.norm(a); t = np.deg2rad(deg); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K


def quat(q):
    x, y, z, w = np.asarray(q, float) / np.linalg.norm(q)
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def vers_quat(M):
    from scipy.spatial.transform import Rotation; return Rotation.from_matrix(M).as_quat()


class Squelette:
    def __init__(self, glb):
        b = open(glb, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; self.J = J = json.loads(b[20:20 + n]); self.B = b[28 + n:]
        s = J['skins'][0]; self.noeuds = s['joints']; self.noms = [J['nodes'][i]['name'] for i in self.noeuds]; self.id = {k: i for i, k in enumerate(self.noms)}
        rang = {n: i for i, n in enumerate(self.noeuds)}; self.parent = [-1] * len(self.noms)
        for i, x in enumerate(J['nodes']):
            for c in x.get('children', []):
                if c in rang: self.parent[rang[c]] = rang.get(i, -1)
        self.IB = self.acc(s['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1)
        self.L = []
        for i in self.noeuds:
            x = J['nodes'][i]; M = np.eye(4); M[:3, :3] = quat(x.get('rotation', [0, 0, 0, 1])) * np.array(x.get('scale', [1, 1, 1])); M[:3, 3] = x.get('translation', [0, 0, 0]); self.L.append(M)
        for c in J['animations'][0]['channels']:   # première image de « repos »
            if c['target']['node'] not in rang: continue
            v = self.acc(J['animations'][0]['samplers'][c['sampler']]['output'])[0]; M = self.L[rang[c['target']['node']]]
            if c['target']['path'] == 'rotation': M[:3, :3] = quat(v)
            elif c['target']['path'] == 'translation': M[:3, 3] = v
        self.calculer()

    def acc(self, i):
        a = self.J['accessors'][i]; v = self.J['bufferViews'][a['bufferView']]; c = N_[a['type']]
        return np.frombuffer(self.B, '<' + T_[a['componentType']], a['count'] * c, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, c)

    def calculer(self):
        G = []
        for i, p in enumerate(self.parent): G.append(self.L[i] if p < 0 else G[p] @ self.L[i])
        self.G = np.array(G); self.M = self.G @ self.IB

    def incliner(self, nom, axe, deg):
        """Tourne un os autour d'un axe du monde, sans déplacer son origine."""
        i = self.id[nom]; p = self.parent[i]; R = rot(axe, deg) @ self.G[i][:3, :3]
        self.L[i][:3, :3] = np.linalg.inv(self.G[p][:3, :3]) @ R; self.calculer()

    def pointer(self, nom, bout, cible):
        """Oriente l'os pour que son enfant vise un point ou une direction."""
        a = self.G[self.id[nom]][:3, 3]; d = self.G[self.id[bout]][:3, 3] - a; v = np.asarray(cible, float) - a
        axe = np.cross(d, v); s = np.linalg.norm(axe)
        if s > 1e-9: self.incliner(nom, axe, np.rad2deg(np.arctan2(s, d @ v)))

    def bras(self, cote, cible, coude=(0, -1, -.6)):
        """Amène le poignet à un point ; `coude` dit de quel côté le coude sort."""
        u, l, h = 'upperarm_' + cote, 'lowerarm_' + cote, 'hand_' + cote; A = self.G[self.id[u]][:3, 3]; c = np.asarray(cible, float)
        a = np.linalg.norm(self.G[self.id[l]][:3, 3] - A); b = np.linalg.norm(self.G[self.id[h]][:3, 3] - self.G[self.id[l]][:3, 3])
        d = c - A; n = min(np.linalg.norm(d), (a + b) * .995); d /= np.linalg.norm(d); x = (a * a - b * b + n * n) / (2 * n); y = np.sqrt(max(a * a - x * x, 0))
        e = np.asarray(coude, float); e = e - (e @ d) * d; e /= np.linalg.norm(e)
        self.pointer(u, l, A + d * x + e * y); self.pointer(l, h, A + d * n)

    def _repere_main(self, c):
        P = lambda k: self.G[self.id[k + '_' + c]][:3, 3]; k = P('index_01') - P('pinky_01'); d = P('middle_02') - P('middle_01'); d /= np.linalg.norm(d); k -= (k @ d) * d; k /= np.linalg.norm(k)
        return np.stack([d, k, np.cross(d, k)], 1)

    def main(self, c, doigts, index, part=.45):
        """Oriente la main : direction des doigts, puis côté de l'index. L'avant-bras prend une part de la torsion."""
        def cadre():
            d = np.asarray(doigts, float); d = d / np.linalg.norm(d); k = np.asarray(index, float); k = k - (k @ d) * d; k /= np.linalg.norm(k); return np.stack([d, k, np.cross(d, k)], 1)
        from scipy.spatial.transform import Rotation
        l = self.id['lowerarm_' + c]; h = self.id['hand_' + c]; ax = self.G[h][:3, 3] - self.G[l][:3, 3]; ax /= np.linalg.norm(ax); v = Rotation.from_matrix(cadre() @ self._repere_main(c).T).as_rotvec()
        self.incliner('lowerarm_' + c, ax, np.rad2deg(v @ ax) * part); R = cadre() @ self._repere_main(c).T; self.L[h][:3, :3] = np.linalg.inv(self.G[self.parent[h]][:3, :3]) @ R @ self.G[h][:3, :3]; self.calculer()

    def fermer(self, c, deg=(55, 60, 40), pouce=25, doigts=('index', 'middle', 'ring', 'pinky')):
        """Plie les doigts vers la paume."""
        P = lambda k: self.G[self.id[k + '_' + c]][:3, 3]; a = P('middle_02') - P('middle_01'); b = P('middle_03') - P('middle_02'); k = P('index_01') - P('pinky_01'); a /= np.linalg.norm(a); s = np.sign(np.cross(a, b) @ k) or 1
        for f in doigts:
            for i, d in enumerate(deg): k = P('index_01') - P('pinky_01'); self.incliner('%s_0%d_%s' % (f, i + 1, c), s * k, d)
        if pouce:
            for i in (2, 3): self.incliner('thumb_0%d_%s' % (i, c), s * (P('index_01') - P('pinky_01')) + 1.2 * a * 0, pouce)

    def poser(self, P, os, w, inverse=False):
        """Pose de liaison vers pose finale, ou l'inverse."""
        M = (self.M[os] * w[..., None, None]).sum(1)
        if inverse: M = np.linalg.inv(M)
        return np.einsum('nij,nj->ni', M[:, :3, :3], P) + M[:, :3, 3]


class Champ:
    """Distance signée au corps posé, sur une grille : sert à draper les étoffes."""
    def __init__(self, V, F, pas=.008, marge=.12):
        self.pas = pas; self.o = V.min(0) - marge; self.n = np.ceil((V.max(0) + marge - self.o) / pas).astype(int)
        a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]; S = np.concatenate([V, (a + b + c) / 3, (a + b) / 2, (b + c) / 2]); N = normales(V, F)
        g = lambda i, j: N[F[:, i]] + N[F[:, j]]; NS = np.concatenate([N, N[F].sum(1), g(0, 1), g(1, 2)]); NS /= np.maximum(np.linalg.norm(NS, axis=1), 1e-9)[:, None]
        G = np.stack(np.meshgrid(*[self.o[k] + pas * np.arange(self.n[k]) for k in range(3)], indexing='ij'), -1).reshape(-1, 3)
        d, i = cKDTree(S).query(G, k=4, workers=-1); s = ((G[:, None] - S[i]) * NS[i]).sum(-1); m = np.sign(np.median(s, 1)); m[m == 0] = 1
        self.d = np.where(d[:, 0] < pas * 1.6, s[:, 0], d[:, 0] * m).reshape(self.n); self.G = G

    @classmethod
    def partie(cls, plein, V, F, masque):
        """Champ d'une partie du corps, refermée là où elle a été coupée : l'étoffe ne file plus dans le vide."""
        c = cls.__new__(cls); c.pas, c.o, c.n, c.G = plein.pas, plein.o, plein.n, plein.G; q = F[masque[F].all(1)]; S = np.concatenate([V[masque], V[q].mean(1)])
        if not hasattr(plein, 'proche'): plein.proche = cKDTree(V).query(c.G, workers=-1)[1]
        d = cKDTree(S).query(c.G, workers=-1)[0]; c.d = np.where(masque[plein.proche], plein.d.ravel(), np.maximum(d, .001)).reshape(c.n); return c

    def lire(self, A, P):
        return map_coordinates(A, ((P - self.o) / self.pas).T, order=1, mode='nearest')

    def tendre(self, rayon, ecart, lissage=1.2):
        """Étoffe tendue par-dessus les creux de moins de deux `rayon`, à `ecart` de la peau."""
        dehors = self.d > rayon; r = distance_transform_edt(~dehors) * self.pas; f = np.where(dehors, -(self.d - rayon), r) - (rayon - ecart)
        return -gaussian_filter(f, lissage)

    def surface(self, f):
        V, F, _, _ = marching_cubes(f, 0., spacing=(self.pas,) * 3); return V + self.o, F[:, ::-1] if self._dedans(V, F, f) else F

    def _dedans(self, V, F, f):
        c = V[F].mean(1) + self.o; n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]
        return np.median(self.lire(f, c + n * self.pas) - self.lire(f, c - n * self.pas)) < 0


def couper(V, F, s, *attributs):
    """Garde s > 0, avec un bord net au passage de zéro."""
    A = [np.asarray(a, float) for a in attributs]; pos = s > 0; n = pos[F].sum(1); garde = [F[n == 3]]; nV, nA, k = [], [[] for _ in A], len(V); cle = {}

    def point(i, j):
        nonlocal k
        q = (min(i, j), max(i, j))
        if q not in cle:
            t = s[i] / (s[i] - s[j]); nV.append(V[i] + t * (V[j] - V[i]))
            for a, l in zip(A, nA): l.append(a[i] + t * (a[j] - a[i]))
            cle[q] = k; k += 1
        return cle[q]
    X = []
    for f in F[(n == 1) | (n == 2)]:
        for r in range(3):
            a, b, c = f[r], f[(r + 1) % 3], f[(r + 2) % 3]
            if pos[a] and not pos[b] and not pos[c]: X.append([a, point(a, b), point(a, c)]); break
            if not pos[a] and pos[b] and pos[c]: p, q = point(a, b), point(a, c); X += [[p, b, c], [p, c, q]]; break
    V2 = np.concatenate([V, np.array(nV).reshape(-1, 3)]); F2 = np.concatenate(garde + [np.array(X, int).reshape(-1, 3)])
    A2 = [np.concatenate([a, np.array(l).reshape(-1, *a.shape[1:])]) for a, l in zip(A, nA)]; g, r = np.unique(F2, return_inverse=True)
    return (V2[g], r.reshape(-1, 3), *[a[g] for a in A2])


def trancher(V, F, s, niveaux, *attributs):
    """Coupe la surface le long de lignes s = niveau. Rend aussi le rang de la bande : une raie peinte a un bord net."""
    L = [-1e9, *sorted(niveaux), 1e9]; R = []; k = 0
    for i in range(len(L) - 1):
        X = couper(V, F, s - L[i], s, *attributs) if i else (V, F, s, *attributs)
        if i < len(L) - 2: X = couper(X[0], X[1], L[i + 1] - X[2], *X[2:])
        if len(X[1]): R.append((X[0], X[1] + k, np.full(len(X[0]), i), *X[2:])); k += len(X[0])
    return tuple(np.concatenate(z) for z in zip(*R))


def adoucir(V, F, passes=5, f=.5, fixe=None):
    import scipy.sparse as sp
    n = len(V); i = np.r_[F[:, 0], F[:, 1], F[:, 2]]; j = np.r_[F[:, 1], F[:, 2], F[:, 0]]; A = sp.coo_matrix((np.ones(len(i) * 2), (np.r_[i, j], np.r_[j, i])), (n, n)).tocsr(); A.data[:] = 1
    L = sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A; P = V.copy()
    for k in range(passes):
        d = L @ P - P
        if fixe is not None: d[fixe] = 0
        P = P + f * d
        d = L @ P - P
        if fixe is not None: d[fixe] = 0
        P = P - f * .92 * d   # Taubin : lisse sans rétrécir
    return P


def pli(x):
    """Profil d'un pli d'étoffe : crête étroite, creux large, entre -1 et 1."""
    s = .5 + .5 * np.sin(x); return 2 * s ** 1.7 - .85


class Personne:
    def __init__(self, sq, corps, visage=None, homme=1., mince=0., muscle=0., age=0., corpulent=0., modele=None):
        # `modele` : traits en volume et peau peinte de Codex (face.npz), comme Cowasjee. L'image ne donne plus que les proportions et le teint.
        self.modele = modele; D = np.load(corps); self.sq = sq; base = D['base'].astype(float); os, w = D['os'].astype(int), D['poids'].astype(float); self.F = D['F']
        W = np.zeros((len(base), len(sq.noms))); np.put_along_axis(W, os, w, 1); V = base.copy(); tete = lisse(1.36, 1.44, base[:, 1])[:, None]
        for k, q in dict(homme=homme, mince=mince, muscle=muscle, age=age, corpulent=corpulent).items():
            if not q: continue
            # La forme garde la longueur des os : on retire le déplacement moyen de chaque os.
            d = D['forme_' + k].astype(float); m = (W.T @ d) / np.maximum(W.sum(0), 1e-9)[:, None]; V += q * (d - W @ m) * (1 - tete)
        self.tete = Tete(visage, base, oeil=(modele or {}).get('oeil', 1.)) if visage else None
        if modele is not None:
            X = self.face = np.load(join(ICI, 'face.npz')); m = X['points']; k = lisse(1.415, 1.450, base[m, 1])[:, None]
            V[m] += (X['traits'] + modele.get('b', 0.) * X['traits_b']) * k; q = np.arange(len(V)) < 13380; V = self.relief(V); V[q] = self.paupiere(V)[q]
            o = D['zone_ears']; g = modele.get('oreilles', 1.)
            for sg in (-1, 1): e = o & (np.sign(base[:, 0]) == sg); c = V[e].mean(0) * [.93, 1, 1]; V[e] = c + (V[e] - c) * g
        if visage: V = self.tete.former(V); self.visage = self.tete.texture()
        yeux = np.arange(len(base)) >= 13380   # globes un peu trop gros pour ces paupières
        for sg in (-1, 1) if modele is None else (): q = yeux & (np.sign(base[:, 0]) == sg); c = V[q].mean(0); V[q] = c + (V[q] - c) * .90 + [0, 0, -.0012]
        self.zones = {k[5:]: D[k] for k in D.files if k.startswith('zone_')}; self.zones['yeux'] = yeux
        self.base = base; self.repos = V; self.os = os; self.w = w; self.V = sq.poser(V, os, w); self.pieces = []; self.images = {}

    def relief(self, V):
        """Traits propres au personnage : bosses et creux doux, symétriques. (x, y, étendue x, étendue y, avancée, écart, montée)"""
        P = V.copy(); f = lisse(.02, .07, V[:, 2])
        for x, y, ex, ey, dz, dx, dy in self.modele.get('relief', ()):
            for sg in (-1, 1) if x else (1,):
                w = np.exp(-((V[:, 0] - sg * x) / ex) ** 2 - ((V[:, 1] - y) / ey) ** 2) * f; P += w[:, None] * [sg * dx, dy, dz]
        return P

    def paupiere(self, V):
        """Abaisse la paupière du haut de quelques dixièmes de millimètre : le regard cesse d'être étonné."""
        k = self.modele.get('paupiere', 0.); w = np.exp(-((np.abs(V[:, 0]) - .030) / .013) ** 2 - ((V[:, 1] - 1.5595) / .0038) ** 2) * lisse(.09, .11, V[:, 2])
        return V + w[:, None] * [0, -k, .35 * k]

    def regard(self, teinte):
        """Iris, paupières, cils, sourcils et moustache modelés par Codex, portés sur ce visage."""
        X, md = self.face, self.modele; M = self.sq.M[self.sq.id['head']]; ton = teinte / X['teint']; poil = np.asarray(md.get('poil', (.075, .055, .05)))

        def porter(nom, *plus):
            V = self.relief(X[nom + '_V'].astype(float) + md.get('b', 0.) * X[nom + '_B'])
            for g in plus: V = g(V)
            return self.tete.former(V)

        F, C, m = X['Portrait_F'], X['Portrait_C'].astype(float), X['Portrait_m']; taille = np.bincount(m)[m]

        def finir(V):   # la paupière et les cils descendent, pas l'iris ; les sourcils prennent leur épaisseur
            P = self.paupiere(V); V = np.where((taille == 112)[:, None], P, V)
            for sg in (-1, 1):
                q = (taille == 60) & (np.sign(V[:, 0]) == sg); a = np.polyfit(V[q, 0], V[q, 1], 2); y = np.polyval(a, V[q, 0]); u = np.abs(V[q, 0]); u = (u - u.min()) / np.ptp(u)
                V[q, 1] = y + (V[q, 1] - y) * (1 + (md.get('sourcils', 1.) - 1) * (1 - .55 * u)) - md.get('fronce', 0.) * (1 - lisse(0, .60, u)) - md.get('bas', 0.); V[q, 2] += .0008
            return V
        V = porter('Portrait', finir)
        for k in np.unique(m):
            q = m == k; n = q.sum(); clair = C[q].mean()
            if n == 60: C[q] = poil * (C[q].mean(1, keepdims=True) / .15) ** .7
            elif n == 112 and clair > .28: C[q] = C[q] * ton
            elif n > 1000: C[q] = C[q] * [.86, .82, .78]
        self.poser('Regard', V @ M[:3, :3].T + M[:3, 3], F, C, rigide='head', uv=np.full((len(V), 2), 2.))
        if md.get('moustache'):
            V, F, C = porter('Moustache'), X['Moustache_F'], X['Moustache_C'].astype(float).mean(1, keepdims=True); y0 = V[:, 1].mean(); l, h = md['moustache']; V[:, 0] *= l; V[:, 1] = y0 + (V[:, 1] - y0) * h
            self.poser('Regard', V @ M[:3, :3].T + M[:3, 3], F, poil * (C / .15) ** .8, rigide='head', uv=np.full((len(V), 2), 2.))

    def champ(self, masque, pas=.009):
        C = self.__dict__.setdefault('_champs', {}); B = self.F[(self.F < 13380).all(1)]
        if pas not in C: C[pas] = Champ(self.V[:13380], B, pas)
        return Champ.partie(C[pas], self.V[:13380], B, masque[:13380])

    def cacher(self, portee=.05, os=(), jupe=None):
        """Peau recouverte : elle ne sera pas dessinée. On garde une marge près des bords."""
        T = np.concatenate([p[1] for p in self.pieces if p[0] in ('Etoffe', 'Tunique')]); V = self.V; N = normales(V, self.F); d, i = cKDTree(T).query(V, k=24, distance_upper_bound=portee); ok = np.isfinite(d); i = np.where(ok, i, 0); r = T[i] - V[:, None]; a = (r * N[:, None]).sum(-1); lat = np.sqrt(np.maximum((r ** 2).sum(-1) - a * a, 0))
        q = (ok & (a > .002) & (lat < .012)).any(1); q[13380:] = False; A = self.F
        if os:   # sous une tunique : tout le buste jusqu'au col
            m = np.array([any(k.startswith(o) for o in os) for k in self.sq.noms]); b = np.array([k.startswith(('lowerarm', 'hand', 'index', 'middle', 'ring', 'pinky', 'thumb')) for k in self.sq.noms]); R = self.repos
            q |= (((m[self.os] * self.w).sum(1) > .5) | ((R[:, 1] < 1.405) | (R[:, 1] < 1.45) & (np.abs(R[:, 0]) > .062)) & (R[:, 1] > .95) & ((b[self.os] * self.w).sum(1) < .3)) & (np.arange(len(V)) < 13380)
            # Le haut de l'épaule rentre de 14 mm : la lisière de peau gardée ne perce plus l'étoffe.
            x = np.abs(R[:, 0]); r = np.clip((x - .044) / .022, 0, 1) * np.clip((1.50 - R[:, 1]) / .03, 0, 1) * (R[:, 1] > 1.2) * ((b[self.os] * self.w).sum(1) < .3)
            r[13380:] = 0; self.V = V - N * (.014 * r)[:, None]
        if jupe: m = np.array([k.startswith(('pelvis', 'thigh', 'calf')) for k in self.sq.noms]); q |= ((m[self.os] * self.w).sum(1) > .5) & (V[:, 1] > jupe[0]) & (V[:, 1] < jupe[1])
        for _ in range(3):
            nu = np.zeros(len(V), bool)
            for k in range(3): nu[A[:, k]] |= ~q[A].all(1)
            q = q & ~nu
        return q

    def lier(self, P, voisins=14, portee=.035):
        """Poids d'un point d'étoffe : ceux du corps autour de lui."""
        A = cKDTree(self.V[:13380]); d, i = A.query(P, k=voisins); g = np.exp(-(d - d[:, :1]) ** 2 / (2 * portee ** 2)); g /= g.sum(1, keepdims=True)
        W = np.zeros((len(P), len(self.sq.noms)))
        for k in range(voisins):
            for c in range(4): np.add.at(W, (np.arange(len(P)), self.os[i[:, k], c]), g[:, k] * self.w[i[:, k], c])
        o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o, w / w.sum(1, keepdims=True)

    def poser(self, nom, V, F, C, os=None, rigide=None, uv=None, alpha=None):
        """Ajoute une pièce modelée dans la pose finale."""
        V = np.asarray(V, float); C = np.clip(np.broadcast_to(np.asarray(C, float), (len(V), 3)), .004, 1)
        if rigide: o = np.zeros((len(V), 4), int); o[:, 0] = self.sq.id[rigide]; w = np.zeros((len(V), 4)); w[:, 0] = 1
        elif os is not None: o, w = os
        else: o, w = self.lier(V)
        self.pieces.append((nom, V, np.asarray(F, int), C, o, w, uv, alpha))

    def peau(self, cache=None, teinte=1., ongles=True):
        """Peau visible : l'image peinte devant, la même teinte ailleurs."""
        t = self.tete; p = t.peau * teinte * np.asarray((self.modele or {}).get('ton', 1.)); R = self.repos; V = self.V; F = self.F; Nr = normales(R, F); cr = creux(R, F)
        c = p * (1 + .045 * bruit(R, 46, 3) + .035 * bruit(R, 150, 4))[:, None]
        creuse = .50 - .32 * lisse(1.45, 1.42, R[:, 1]) * lisse(1.30, 1.34, R[:, 1])   # creux des clavicules : une ombre, pas une tache
        c = c * (1 - creuse * np.clip(cr, 0, 1) + .10 * np.clip(-cr, 0, 1))[:, None]
        c *= (1 - .16 * lisse(1.47, 1.42, R[:, 1]) * lisse(1.36, 1.40, R[:, 1]) * lisse(0, .08, R[:, 2]))[:, None]
        main = np.isin(self.os[:, 0], [i for i, k in enumerate(self.sq.noms) if any(q in k for q in ('hand', 'index', 'middle', 'ring', 'pinky', 'thumb'))])
        paume = main & (Nr[:, 1] < -.25); c[paume] = c[paume] * .55 + np.array([.78, .56, .43]) * .45
        for z in ('fingernails', 'toenails'): c[self.zones[z]] = c[self.zones[z]] * .5 + np.array([.74, .55, .45]) * .5
        c[self.zones['ears']] *= .93
        a = lisse(.10, .42, Nr[:, 2]) * lisse(1.442, 1.456, R[:, 1]) * lisse(.02, .05, R[:, 2]); a[self.zones['ears']] = 0; a[self.zones['yeux']] = 1; a[self.zones['lips']] = 1
        uv = t.uv(R)
        if self.modele is not None:   # la peinture de Codex, dans le teint du personnage
            X = self.face; m = X['points']; k = lisse(1.415, 1.450, self.base[m, 1])[:, None]; f = self.modele.get('fard', 1.); y = m >= 13380
            q = p * X['peinture'].astype(float) ** f * (1 + .02 * bruit(R[m], 60, 3))[:, None]; c[m] = c[m] * (1 - k) + q * k
            for z, yy, ex, ey, e in self.modele.get('ombres', ()): c *= (1 - e * np.exp(-((np.abs(self.base[:, 0]) - z) / ex) ** 2 - ((self.base[:, 1] - yy) / ey) ** 2) * lisse(.03, .08, self.base[:, 2]))[:, None]
            c[m[y]] = X['teinte'][y] * [.80, .77, .74]; a[:] = 0; uv = np.full((len(V), 2), 2.); self.regard(p)
        self.couleur_peau = c; garde = np.ones(len(F), bool) if cache is None else ~cache[F].all(1)
        self.poser('Peau', V, F[garde], c, (self.os, self.w), uv=uv, alpha=a)

    def fondre(self):
        """Peau plus sombre à la racine des cheveux et sous la coiffe : la lisière n'est plus découpée au couteau."""
        T = [p[1][np.unique(p[2])] for p in self.pieces if p[0] in ('Cheveux', 'Coiffe')]
        if self.modele is None or not T: return
        I = np.linalg.inv(self.sq.M[self.sq.id['head']]); T = np.concatenate(T); T = T[(T @ I[:3, :3].T + I[:3, 3])[:, 1] > 1.550]   # pas la barbe
        for n, V, F, C, *_ in self.pieces:
            if n == 'Peau': q = self.repos[:, 1] > 1.52; d = cKDTree(T).query(V[q])[0]; C[q] *= (.42 + .58 * lisse(.0005, .011, d))[:, None]

    def brut(self, sortie, case, teinte_visage=1.):
        self.fondre()
        """Le personnage posé, sans squelette, pour cuire.gd. `case` : place du visage dans l'atlas (colonne, rangée, largeur, hauteur)."""
        noms = list(dict.fromkeys(p[0] for p in self.pieces)); f = open(sortie, 'wb'); f.write(struct.pack('<i', len(noms))); total = 0
        for nom in noms:
            X = [[] for _ in range(6)]; k = 0
            for _, V, F, C, o, w, uv, al in [p for p in self.pieces if p[0] == nom]:
                g, r = np.unique(F, return_inverse=True); F = r.reshape(-1, 3); V, C = V[g], C[g]; uv = np.zeros((len(g), 2)) if uv is None else uv[g]; al = np.zeros(len(g)) if al is None else al[g]
                pt = np.unique(np.round(V * 40000).astype(np.int64), axis=0, return_inverse=True)[1].ravel(); P = np.zeros((pt.max() + 1, 3)); P[pt] = V; N = normales(P, pt[F])[pt]
                prem, inv = np.unique(np.c_[pt, np.round(C * 60).astype(int)], axis=0, return_index=True, return_inverse=True)[1:]; inv = inv.ravel(); F = inv[F]; F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]; V, N, C, uv, al = (z[prem] for z in (V, N, C, uv, al))
                for l, z in zip(X, (V, N, C, uv, al, F + k)): l.append(z)
                k += len(V)
            V, N, C, uv, al, F = (np.concatenate(l) for l in X); uv = np.where(uv > 1.5, 2., np.asarray(case[:2]) + np.clip(uv, .01, .99) * np.asarray(case[2:]));   # 2 : peau peinte par points, sans image ni grain d'étoffe
            b = nom.encode(); total += len(F)
            f.write(struct.pack('<i', len(b)) + b + struct.pack('<ii', len(V), len(F) * 3)); f.write(V.astype('<f4').tobytes() + N.astype('<f4').tobytes() + np.c_[C, al].astype('<f4').tobytes() + uv.astype('<f4').tobytes() + F[:, ::-1].astype('<i4').tobytes())
        f.close(); print('  %d triangles avant allègement' % total)

    def ecrire(self, sortie, nom_image=None):
        J, sq = self.sq.J, self.sq; vues, acces, data = [], [], bytearray()

        def ajouter(a, typ, comp, cible=None, borne=False):
            while len(data) % 4: data.append(0)
            v = {'buffer': 0, 'byteOffset': len(data), 'byteLength': a.nbytes}; data.extend(a.tobytes())
            if cible: v['target'] = cible
            vues.append(v); d = {'bufferView': len(vues) - 1, 'componentType': comp, 'count': len(a), 'type': typ}
            if borne: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
            acces.append(d); return len(acces) - 1
        noeuds = [{'name': 'Squelette', 'children': []}]
        for i, k in enumerate(sq.noms):
            noeuds.append({'name': k, 'translation': sq.L[i][:3, 3].tolist(), 'rotation': vers_quat(sq.L[i][:3, :3]).tolist(), 'children': [j + 1 for j, p in enumerate(sq.parent) if p == i]})
            if sq.parent[i] < 0: noeuds[0]['children'].append(i + 1)
        for x in noeuds:
            if not x['children']: x.pop('children')
        peau = {'joints': list(range(1, len(sq.noms) + 1)), 'skeleton': 1, 'inverseBindMatrices': ajouter(sq.IB.transpose(0, 2, 1).astype('<f4').reshape(-1, 16), 'MAT4', 5126)}
        maillages = []; total = 0; racine = [0]
        for nom in dict.fromkeys(p[0] for p in self.pieces):
            L = [p for p in self.pieces if p[0] == nom]; k = 0; X = [[] for _ in range(7)]; img = any(p[6] is not None for p in L)
            for _, V, F, C, o, w, uv, al in L:
                g, r = np.unique(F, return_inverse=True); F = r.reshape(-1, 3); V, C, o, w = V[g], C[g], o[g], w[g]
                uv = np.zeros((len(g), 2)) if uv is None else uv[g]; al = np.zeros(len(g)) if al is None else al[g]
                q, prem, inv = np.unique(np.round(V * 40000).astype(np.int64), axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); F = inv[F]; F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
                V, C, o, w, uv, al = (z[prem] for z in (V, C, o, w, uv, al)); Vr = sq.poser(V, o, w, True)
                for l, z in zip(X, (Vr, F + k, C, o, w, uv, al)): l.append(z)
                k += len(V)
            V, F, C, o, w, uv, al = (np.concatenate(l) for l in X); N = normales(V, F); total += len(F); print('  %-10s %6d points %6d triangles' % (nom, len(V), len(F)))
            CC = np.concatenate([np.clip(C, 0, 1) ** 2.2, al[:, None]], 1); A = {'POSITION': ajouter(V.astype('<f4'), 'VEC3', 5126, 34962, True), 'NORMAL': ajouter(N.astype('<f4'), 'VEC3', 5126, 34962), 'COLOR_0': ajouter(CC.astype('<f4'), 'VEC4', 5126, 34962), 'JOINTS_0': ajouter(o.astype('u1'), 'VEC4', 5121, 34962), 'WEIGHTS_0': ajouter(w.astype('<f4'), 'VEC4', 5126, 34962)}
            if img: A['TEXCOORD_0'] = ajouter(uv.astype('<f4'), 'VEC2', 5126, 34962)
            maillages.append({'name': nom, 'primitives': [{'attributes': A, 'indices': ajouter(F.astype('<u4').reshape(-1), 'SCALAR', 5125, 34963), 'mode': 4}]})
            noeuds.append({'name': nom, 'mesh': len(maillages) - 1, 'skin': 0}); racine.append(len(noeuds) - 1)
        g = {'asset': {'version': '2.0', 'generator': 'Rimbaud, atelier des personnages'}, 'scene': 0, 'scenes': [{'nodes': racine}], 'nodes': noeuds, 'meshes': maillages, 'skins': [peau], 'accessors': acces, 'bufferViews': vues, 'buffers': [{'byteLength': len(data)}]}
        t = json.dumps(g, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4)
        while len(data) % 4: data.append(0)
        open(sortie, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(data)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(data), 0x4E4942) + data); print('  total %d triangles, %.1f Mo' % (total, len(data) / 1e6))
