"""Officier de la Résidence d'Aden, vers 1880, monté sur l'Humain générique V3 de Codex.
usage : python3 modeler.py atelier.glb sortie.glb
Garde le squelette, les poids et les clips. Refait la tenue, la tête, le casque et les armes."""
import json, struct, sys
import numpy as np
rng = np.random.default_rng(1880)
T = {5120: 'i1', 5121: 'u1', 5122: 'i2', 5123: 'u2', 5125: 'u4', 5126: 'f4'}
N = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
b = open(sys.argv[1], 'rb').read()
n = struct.unpack('<I', b[12:16])[0]
J = json.loads(b[20:20 + n]); B = b[28 + n:]


def acc(i):
    a = J['accessors'][i]; v = J['bufferViews'][a['bufferView']]; c = N[a['type']]
    t = np.dtype('<' + T[a['componentType']]); o = v.get('byteOffset', 0) + a.get('byteOffset', 0)
    r = np.frombuffer(B, t, a['count'] * c, o).reshape(-1, c)
    return r / np.iinfo(t).max if a.get('normalized') else r


os_ = [J['nodes'][i]['name'] for i in J['skins'][0]['joints']]
OS = {k: i for i, k in enumerate(os_)}
S = {}
for m in J['meshes'][:6]:
    p = m['primitives'][0]; a = p['attributes']
    S[m['name']] = [acc(a['POSITION']).astype(float), acc(p['indices']).reshape(-1, 3).astype(int),
                    acc(a['COLOR_0'])[:, :3].astype(float) ** .4545, acc(a['JOINTS_0']).astype(int), acc(a['WEIGHTS_0']).astype(float)]


def composants(V, F):
    q = np.round(V * 20000).astype(np.int64)
    inv = np.unique(q, axis=0, return_inverse=True)[1].ravel()
    p = np.arange(inv.max() + 1); f = inv[F]
    while True:
        o = p.copy(); m = p[f].min(1)
        for k in range(3): np.minimum.at(p, f[:, k], m)
        p = p[p]
        if (o == p).all(): break
    L = p[inv]; u, k = np.unique(L[F[:, 0]], return_counts=True)
    return [(int(k[i]), L == u[i]) for i in np.argsort(-k, kind='stable')]


def extraire(nom, masque):
    V, F, C, Jn, W = S[nom]
    f = F[masque[F].all(1)]; g = np.unique(f); r = np.zeros(len(V), int); r[g] = np.arange(len(g))
    return [V[g].copy(), r[f], C[g].copy(), Jn[g].copy(), W[g].copy()]


def lisse(a, z, x):
    t = np.clip((x - a) / (z - a), 0, 1); return t * t * (3 - 2 * t)


def bruit(P, f, graine=0):
    r = np.random.default_rng(graine); s = 0
    for k in range(5):
        d = r.normal(size=3); d /= np.linalg.norm(d); s = s + np.sin(P @ d * f * (1 + .37 * k) + r.uniform(0, 6.28)) / (1 + .3 * k)
    return s / 3


def lum(C):
    l = C @ [.3, .59, .11]; return np.clip(l / np.median(l), .55, 1.5)


SORTIE = []


def poser(nom, V, F, C, Jn, W, norm=None):
    SORTIE.append((nom, np.asarray(V, float), np.asarray(F, int), np.clip(np.asarray(C, float), .01, 1), Jn, W, norm))


def rigide(n, os):
    Jn = np.zeros((n, 4), int); Jn[:, 0] = OS[os]; W = np.zeros((n, 4)); W[:, 0] = 1; return Jn, W


def poids_proches(P, ref):
    V, _, _, Jn, W = ref; k = np.array([np.argmin(((V - p) ** 2).sum(1)) for p in P]); return Jn[k], W[k]


def nappe(G, ferme_u=False):
    """Grille de points (u, v, 3) en triangles."""
    a, c = G.shape[:2]; F = []
    for i in range(a - 1 + ferme_u):
        for j in range(c - 1):
            p, q = i * c + j, ((i + 1) % a) * c + j
            F += [[p, q, p + 1], [p + 1, q, q + 1]]
    return G.reshape(-1, 3), np.array(F)


DRAP = np.array([.79, .70, .555]); ROUGE = np.array([.50, .125, .10]); MARINE = np.array([.10, .115, .19]); OR = np.array([.80, .62, .30])
CUIR = np.array([.33, .19, .12]); NOIR = np.array([.225, .135, .09]); TOILE = np.array([.80, .725, .60]); ACIER = np.array([.62, .63, .64])

# --- Vareuse de serge, décolorée aux épaules par le soleil
CT = composants(S['tunique'][0], S['tunique'][1])
corps = extraire('tunique', CT[0][1])
P = corps[0]
P[:, 1] = np.where(P[:, 1] < .80, .80 + (P[:, 1] - .80) * .93, P[:, 1])
# Poitrine tendue et taille prise : ce n'est plus une tunique flottante.
r = 1 - .055 * lisse(.80, .96, P[:, 1]) * (1 - lisse(1.0, 1.16, P[:, 1])) - .05 * (1 - lisse(.70, .93, P[:, 1]))
P[:, 0] *= r; P[:, 2] *= r


def serge(P, C, force=.75):
    """Coutil écru : plis d'origine, cassures, un peu de poussière et de sueur séchée."""
    l = 1 + (lum(C) - 1) * force; c = DRAP * (l * (1 + .035 * bruit(P, 21, 3) + .03 * bruit(P, 63, 4)))[:, None]
    clair = np.clip(.5 * lisse(1.20, 1.42, P[:, 1]) + .25 * bruit(P, 14, 5), 0, 1)[:, None] * .5
    c = c * (1 - clair) + np.array([.86, .79, .655]) * l[:, None] * clair
    pou = np.clip((1 - lisse(.70, .82, P[:, 1])) * .35 + .12 * bruit(P, 9, 6), 0, 1)[:, None]
    return c * (1 - pou) + np.array([.63, .49, .36]) * pou


bas_ = P[:, 1] < .79   # efface le galon brodé de la tunique d'origine
corps[2][bas_] = np.median(corps[2], 0)
poser('Vareuse', *corps[:2], serge(P, corps[2]), *corps[3:])
for k in (1, 2):
    m = extraire('tunique', CT[k][1]); P = m[0]; sg = np.sign(P[:, 0].mean())
    # Le revers de la tunique d'origine est rentré : la manche descend au poignet.
    a = np.array([sg * .20, 1.30, .019]); z = np.array([sg * .355, 1.115, .05]); d = z - a; t = ((P - a) @ d) / (d @ d)
    axe = a + np.clip(t, -.3, 1.4)[:, None] * d
    f = 1 - .20 * lisse(.55, .95, t)
    m[0][:] = axe + (P - axe) * f[:, None]
    poser('Vareuse', m[0], m[1], serge(m[0], np.where((m[2][:, 2] > m[2][:, 1] * 1.12)[:, None] | (m[2][:, 0] > .5)[:, None], np.median(m[2], 0), m[2])), *m[3:])
for k in (12, 13):
    m = extraire('tunique', CT[k][1]); poser('Vareuse', *m[:2], serge(m[0], m[2]), *m[3:])

# --- Avant-bras : manche ajustée au bras, parement en pointe, galon et bouton
CH = composants(S['humain'][0], S['humain'][1])
for k in (1, 2):
    bras = extraire('humain', CH[k][1]); V = bras[0]; sg = np.sign(V[:, 0].mean())
    a = np.array([sg * .318, 1.155, .012]); z = np.array([sg * .458, 1.011, .189]); L = np.linalg.norm(z - a); d = (z - a) / L
    e1 = np.cross(d, [0, 1, 0]); e1 /= np.linalg.norm(e1); e2 = np.cross(d, e1)
    s = (V - a) @ d; Q = V - a - s[:, None] * d; rr = np.hypot(Q @ e1, Q @ e2); an = np.arctan2(Q @ e2, Q @ e1)
    nu, nv = 36, 40; G = np.zeros((nv, nu + 1, 3)); C = np.zeros((nv, nu + 1, 3))
    for i in range(nv):
        t = -.10 + 1.085 * i / (nv - 1)
        pres = np.abs(s - min(t, .93) * L) < .017
        for j in range(nu + 1):
            th = 2 * np.pi * (j % nu) / nu
            w = np.exp(-(np.angle(np.exp(1j * (an[pres] - th))) / .35) ** 2); ray = (w @ rr[pres]) / w.sum()
            ray = max(ray, .027) + .0095 - .003 * t
            plis = .0022 * np.sin(38 * t + 2.2 * np.sin(th + 1.) + sg) * np.sin(np.pi * np.clip(t, 0, 1)) + .0016 * np.sin(71 * t + 3 * th)
            pointe = .155 * np.exp(-(np.angle(np.exp(1j * (th - 1.2))) / .55) ** 2)
            bas = 1 - t; hp = .20 + pointe
            c = DRAP * (1 + 26 * plis + .03 * np.sin(9 * th))
            if bas < hp: c = DRAP * 1.03; plis = .0018
            if abs(bas - hp) < .014: c = DRAP * .68; plis = .0012
            if i == nv - 1: ray -= .010; c = DRAP * .5
            G[i, j] = a + d * t * L + (ray + plis) * (np.cos(th) * e1 + np.sin(th) * e2); C[i, j] = c
    P, F = nappe(G); jw = poids_proches(P, bras); poser('Vareuse', P, F if sg > 0 else F[:, ::-1], C.reshape(-1, 3), *jw)

# --- Devant, col droit, boutons
m = extraire('tunique', CT[6][1]); doré = m[2][:, 0] > .5
poser('Vareuse', m[0], m[1], np.where(doré[:, None], DRAP * .78, DRAP * (1 + .5 * (lum(m[2]) - 1))[:, None]), *m[3:])
bouton = extraire('tunique', CT[7][1]); centre = bouton[0].mean(0)


def surface(x, y, avant=True):
    V = corps[0]; k = np.hypot(V[:, 0] - x, V[:, 1] - y) < .016
    k &= (V[:, 2] > 0.02) if avant else (V[:, 2] < 0.02)
    z = V[k][:, 2]; return (z.max() if avant else z.min()) if len(z) else np.nan


def bande(ligne, large, ep, avant=True, n0=40, passes=4):
    """Bande posée sur la vareuse le long d'une ligne (x, y), épaisseur ep."""
    G = []; a, z_ = np.array(ligne[0]), np.array(ligne[1]); d = (z_ - a) / np.hypot(*(z_ - a)); t_ = np.array([-d[1], d[0]]) * large
    for i in range(n0):
        q = a + (z_ - a) * i / (n0 - 1); li = []
        for w in (-1, -.86, 0, .86, 1):
            xx, yy = q + t_ * w; zz = surface(xx, yy, avant); li.append([xx, yy, zz + (ep if abs(w) < .9 else -.002) * (1 if avant else -1)])
        G.append(li)
    G = np.array(G)
    for k in range(5):
        zz = G[:, k, 2]; ok = np.isfinite(zz); zz = np.interp(np.arange(n0), np.arange(n0)[ok], zz[ok])
        for _ in range(passes): zz = np.convolve(np.pad(zz, 1, 'edge'), [.25, .5, .25], 'valid')
        G[:, k, 2] = zz
    return G


patte = bande([[.006, 1.392], [.006, .985]], .0185, .0034); P, F = nappe(patte)
poser('Vareuse', P, F, DRAP * (np.tile([.62, .93, .97, .97, .55], len(patte)) * (1 + .05 * bruit(P, 50, 21)))[:, None], *poids_proches(P, corps))
for y in np.linspace(1.360, 1.010, 7):
    P = (bouton[0] - centre) * 1.25; k = np.argmin(np.abs(patte[:, 2, 1] - y))
    P += [.004, y, patte[k, 2, 2] + .0018]; poser('Metal', P, bouton[1], OR * lum(bouton[2])[:, None], *poids_proches(P, corps))

def piece(contour_haut, contour_bas, ep, c, avant=True, nu=11, nv=7):
    """Pièce cousue sur la vareuse : grille entre deux courbes (x, y)."""
    G = np.zeros((nv, nu, 3)); C = np.zeros((nv, nu, 3))
    for i in range(nv):
        for k in range(nu):
            a, b_ = i / (nv - 1), k / (nu - 1); q = np.array(contour_haut(b_)) * (1 - a) + np.array(contour_bas(b_)) * a
            b0 = i in (0, nv - 1) or k in (0, nu - 1); G[i, k] = [*q, surface(*q) + (-.001 if b0 else ep)]
            b1 = i in (1, nv - 2) or k in (1, nu - 2); C[i, k] = c * (.55 if b0 else (.90 if b1 else 1.02))
    for _ in range(3): G[1:-1, 1:-1, 2] = .5 * G[1:-1, 1:-1, 2] + .125 * (G[:-2, 1:-1, 2] + G[2:, 1:-1, 2] + G[1:-1, :-2, 2] + G[1:-1, 2:, 2])
    P, F = nappe(G); F = F if np.cross(P[F[len(F) // 2, 1]] - P[F[len(F) // 2, 0]], P[F[len(F) // 2, 2]] - P[F[len(F) // 2, 0]])[2] > 0 else F[:, ::-1]
    poser('Vareuse', P, F, C.reshape(-1, 3) * (1 + .05 * bruit(P, 70, 31))[:, None], *poids_proches(P, corps))


def petit_bouton(x, y, dz=.004, k=1.15):
    P = (bouton[0] - centre) * k + [x, y, surface(x, y) + dz]; poser('Metal', P, bouton[1], OR * lum(bouton[2])[:, None], *poids_proches(P, corps))


for sg in (1, -1):
    X = lambda u, sg=sg: sg * (.088 + (u - .5) * .098)
    piece(lambda u: (X(u), 1.262), lambda u: (X(u), 1.128), .0026, DRAP)
    piece(lambda u: (X(u) * 1.0, 1.272), lambda u: (X(u), 1.236 - .020 * (1 - abs(2 * u - 1))), .0060, DRAP * 1.02)
    petit_bouton(sg * .088, 1.231, .0075)
for k, c in enumerate([(.55, .13, .12), (.80, .74, .62), (.16, .20, .36), (.55, .13, .12), (.80, .74, .62)]):   # rubans de campagne
    x = .066 + .0088 * k; piece(lambda u, x=x: (x + .0088 * u, 1.291), lambda u, x=x: (x + .0088 * u, 1.281), .0040, np.array(c), nu=5, nv=5)
# Pattes d'épaule rouges, bordées d'or
manches = np.concatenate([extraire('tunique', CT[1][1])[0], extraire('tunique', CT[2][1])[0], corps[0]])
for sg in (1, -1):
    G = np.zeros((14, 9, 3)); C = np.zeros((14, 9, 3))
    for i in range(14):
        t = i / 13; x = sg * (.080 + .122 * t); large = .0235 + .006 * t
        for k in range(9):
            w = k / 4 - 1; z = .012 + w * large; q = (np.abs(manches[:, 0] - x) < .013) & (np.abs(manches[:, 2] - z) < .013); G[i, k] = [x, manches[q][:, 1].max() if q.any() else np.nan, z]
            bord_ = abs(w) > .7 or i in (0, 13); C[i, k] = OR * .95 if bord_ else ROUGE * 1.1
            if not bord_ and (i in (4, 9)) and k in (3, 4, 5): C[i, k] = OR
    yy = G[:, :, 1]; med = np.nanmedian(yy, 1); yy = np.where(np.isfinite(yy), yy, med[:, None])
    for _ in range(4): yy[1:-1] = .25 * yy[:-2] + .5 * yy[1:-1] + .25 * yy[2:]; yy[:, 1:-1] = .25 * yy[:, :-2] + .5 * yy[:, 1:-1] + .25 * yy[:, 2:]
    G[:, :, 1] = yy + .0055 - .006 * (np.abs(np.arange(9) / 4 - 1) > .9)
    P, F = nappe(G); poser('Vareuse', P, F if sg < 0 else F[:, ::-1], C.reshape(-1, 3), *poids_proches(P, corps))
    P = (bouton[0] - centre) * 1.1 + [sg * .092, yy[1, 4] + .008, .012]; poser('Metal', P, bouton[1], OR * lum(bouton[2])[:, None], *poids_proches(P, corps))
    # Insigne doré au col
    col_ = extraire('tunique', CT[6][1]); q = (np.abs(col_[0][:, 0] - sg * .034) < .008) & (np.abs(col_[0][:, 1] - 1.398) < .012) & (col_[0][:, 2] > .02)
    if q.any():
        P = (bouton[0] - centre) * 1.0 + [sg * .034, 1.400, col_[0][q][:, 2].max() + .002]; poser('Metal', P, bouton[1], OR * lum(bouton[2])[:, None], *poids_proches(P, corps))

# --- Ceinturon et baudrier
V = corps[0]; k = np.abs(V[:, 1] - .966) < .026; q = V[k] - [0, 0, .015]; an = np.arctan2(q[:, 0], q[:, 2]); rr = np.hypot(q[:, 0], q[:, 2])
aa = np.linspace(-np.pi, np.pi, 73); ray = np.array([rr[np.abs(np.angle(np.exp(1j * (an - a)))) < .11].max() for a in aa[:-1]])
for _ in range(5): ray = .25 * np.roll(ray, 1) + .5 * ray + .25 * np.roll(ray, -1)
ray = np.append(ray, ray[0]); G, C = [], []
for h, e, c in [(-.024, -.003, .6), (-.0225, .0042, .72), (-.017, .0056, 1.1), (-.015, .0050, .8), (0, .0056, 1), (.015, .0050, .8), (.017, .0056, 1.12), (.0225, .0042, .8), (.024, -.003, .6)]:
    G.append(np.stack([(ray + e) * np.sin(aa), .966 + h + .004 * np.cos(aa), .015 + (ray + e) * np.cos(aa)], 1)); C += [CUIR * c] * 73
P, F = nappe(np.array(G)); poser('Cuir', P, F[:, ::-1], np.array(C) * (1 + .09 * bruit(P, 80, 6))[:, None], *poids_proches(P, corps))
zb = P[np.abs(P[:, 0]) < .03][:, 2].max() - .0005


def plaque(cx, cy, z, l, h, ep, c, os='spine_01'):
    t = np.linspace(0, 2 * np.pi, 33)[:-1]; e = lambda v: np.sign(v) * np.abs(v) ** .45
    G = np.zeros((4, 33, 3))
    for i, (k, zz) in enumerate([(1, 0), (1, ep), (.86, ep * 1.5), (0, ep * 1.7)]):
        tt = np.append(t, 0); G[i] = np.stack([cx + k * l * e(np.cos(tt)), cy + k * h * e(np.sin(tt)), np.full(33, z + zz)], 1)
    P, F = nappe(G); poser('Metal', P, F[:, ::-1], np.tile(c, (len(P), 1)) * (1 + .1 * bruit(P, 200, 8))[:, None], *rigide(len(P), os))


plaque(0, .970, zb, .026, .023, .004, OR)
av = bande([[-.088, 1.402], [.168, .980]], .0165, .0050); ar = bande([[-.088, 1.402], [.168, .980]], .0165, .0050, False)
haut = np.array([[av[0, k] * (1 - t) + ar[0, k] * t + np.array([0, .008 * np.sin(np.pi * t), 0]) for k in range(5)] for t in np.linspace(0, 1, 9)])
G = np.concatenate([av[::-1], haut[1:-1], ar]); P, F = nappe(G)
bord = np.tile([.72, 1.05, 1., 1.05, .72], len(G)); poser('Cuir', P, F, CUIR * (bord * (1 + .1 * bruit(P, 80, 9)))[:, None], *poids_proches(P, corps))

# --- Culotte blanche et bottes noires
CB = composants(S['bas'][0], S['bas'][1])
for k in (0, 1):
    m = extraire('bas', CB[k][1]); P = m[0]; sg = np.sign(P[:, 0].mean()); y = P[:, 1]
    ge = np.array([.143, .474, .037]); ch = np.array([.181, .069, .022]); t = np.clip((ge[1] - y) / (ge[1] - ch[1]), 0, 1.0)
    axe = ge + t[:, None] * (ch - ge); axe[:, 0] *= sg; axe[:, 2] -= .012 * np.sin(np.pi * t)
    d = P - axe; d[:, 1] = 0; ray = np.hypot(d[:, 0], d[:, 2]); mol = .044 + .020 * np.exp(-((y - .335) / .10) ** 2) + .006 * lisse(.33, .42, y)
    f = 1 - lisse(.405, .47, y); cible = np.minimum(ray, mol * (1 + .03 * np.sin(5 * np.arctan2(d[:, 2], d[:, 0]))))
    g = np.where(ray > 1e-4, (ray * (1 - f) + cible * f) / np.maximum(ray, 1e-4), 1)
    aire = np.where(y > .47, 1 - .06 * lisse(.47, .55, y) * (1 - lisse(.72, .82, y)), 1)
    P[:, 0] = axe[:, 0] + d[:, 0] * g * aire; P[:, 2] = axe[:, 2] + d[:, 2] * g * aire
    l = lum(m[2]); botte = 1 - lisse(.416, .424, y); pou = .20 * (1 - lisse(.10, .24, y)) + .05 * bruit(P, 40, 11)
    noir = NOIR * (1 + .5 * (l - 1))[:, None]; noir = noir + (np.array([.42, .33, .25]) - noir) * np.clip(pou, 0, 1)[:, None]
    blanc = TOILE * (1 + .50 * (l - 1) + .025 * bruit(P, 30, 12))[:, None]
    poser('Bas', P, m[1], noir * botte[:, None] + blanc * (1 - botte)[:, None], *m[3:])
    G = np.zeros((25, 9, 3))   # haut de tige roulé
    for i in range(25):
        th = 2 * np.pi * i / 24; w = np.array([np.cos(th), 0, np.sin(th)]); c = np.array([sg * .148, .418, .031])
        for h in range(9): ph = 2 * np.pi * h / 8; G[i, h] = c + w * (.0685 + .0045 * np.cos(ph)) + [0, .007 * np.sin(ph), 0]
    P, F = nappe(G); poser('Bas', P, F, np.tile(NOIR * 1.5, (len(P), 1)), *rigide(len(P), 'calf_l' if sg > 0 else 'calf_r'))
for k in (2, 3):
    m = extraire('bas', CB[k][1]); l = lum(m[2]); c = NOIR * (1 + .8 * (l - 1))[:, None]
    p = np.clip(.30 * (1 - lisse(.0, .06, m[0][:, 1])) + .10 * bruit(m[0], 50, 13), 0, 1)[:, None]
    poser('Bas', *m[:2], c * (1 - p) + np.array([.45, .36, .27]) * p, *m[3:])

# --- Tête : la quarantaine, menton fort, nez busqué, joues creusées, peau brûlée par le soleil


def visage(P):
    P = P.copy(); x, y, z = P.T; ax = np.abs(x)
    face = lisse(.045, .10, z)
    bas = lisse(1.535, 1.485, y) * face
    P[:, 1] -= .0085 * bas; P[:, 2] += .0050 * bas * np.exp(-(ax / .022) ** 2)
    P[:, 0] *= 1 + .055 * np.exp(-((y - 1.492) / .016) ** 2) * lisse(.02, .08, z) - .055 * np.exp(-((y - 1.517) / .013) ** 2) * lisse(.030, .045, ax) * face
    nez = np.exp(-(ax / .0105) ** 2) * lisse(.132, .146, z)
    P[:, 2] += nez * (.0060 * np.exp(-((y - 1.541) / .010) ** 2) + .0048 * np.exp(-((y - 1.524) / .010) ** 2)); P[:, 1] -= nez * .0030 * np.exp(-((y - 1.520) / .009) ** 2)
    P[:, 2] += .0034 * np.exp(-((y - 1.572) / .007) ** 2) * face * (1 - lisse(.03, .055, ax))   # arcade
    P[:, 2] -= .0030 * np.exp(-((y - 1.512) / .011) ** 2) * np.exp(-((ax - .038) / .012) ** 2) * face
    return P


tete = extraire('humain', CH[0][1]); P0 = tete[0].copy(); tete[0][:] = visage(P0); P = tete[0]; ax = np.abs(P[:, 0]); y = P0[:, 1]; z = P0[:, 2]
c = tete[2] * np.array([1.02, .945, .90])
feu = np.exp(-((y - 1.525) / .017) ** 2) * lisse(.09, .13, z) * .8 + np.exp(-((y - 1.40) / .04) ** 2) * .4
feu = .55 * np.clip(feu + .12 * bruit(P0, 120, 14), 0, 1)[:, None]; c = c * (1 - feu * [.0, .17, .19])
rides = np.exp(-((ax - .026 - .9 * (1.522 - y)) / .0022) ** 2) * lisse(1.490, 1.500, y) * (1 - lisse(1.518, 1.526, y)) * lisse(.10, .13, z)
rides += .7 * np.exp(-((ax - .054) / .006) ** 2) * (.5 + .5 * np.sin((y - 1.55) * 1500)) * np.exp(-((y - 1.553) / .009) ** 2)
c *= (1 - .20 * rides)[:, None]
barbe = lisse(1.52, 1.50, y) * lisse(.06, .10, z); c = c * (1 - .10 * barbe)[:, None]
fav = lisse(1.478, 1.488, y) * (1 - lisse(1.570, 1.580, y)) * lisse(.044, .054, z) * (1 - lisse(-.004, .006, z - (.080 + .020 * lisse(1.545, 1.500, y)))) * lisse(.036, .046, ax)
fav = np.clip(fav * (.80 + .35 * bruit(P0, 330, 22)), 0, 1)[:, None]; c = c * (1 - fav) + np.array([.36, .225, .135]) * fav
P[:, 0] += np.sign(P[:, 0]) * .0030 * fav[:, 0]
poser('Peau', P, tete[1], c, *tete[3:])
for k in (1, 2):   # mains, sans l'avant-bras caché par la manche
    m = extraire('humain', CH[k][1]); g = np.abs(m[0][:, 0]) > .425; f = m[1][g[m[1]].all(1)]
    c = m[2] * np.array([1.0, .93, .88]); poser('Peau', m[0], f, c, *m[3:])
for k in (3, 4):
    m = extraire('humain', CH[k][1]); L_ = m[2] @ [.3, .59, .11]; iris = (L_ < .62) & (L_ > .17); m[2][iris] = L_[iris][:, None] * np.array([.92, 1.12, 1.30]); poser('Peau', visage(m[0]), m[1], m[2] * .96, *m[3:])
V = S['portrait'][0]; m = extraire('portrait', np.ones(len(V), bool)); sour = m[0][:, 1] > 1.5612
c = m[2].copy(); c[sour] = c[sour] * .7 + np.array([.36, .235, .13]) * .55
poser('Peau', visage(m[0]), m[1], c, *m[3:])

ROUX = np.array([.46, .29, .165]); GRIS = np.array([.54, .47, .39])


def meches(racines, dirs, longueurs, epaisseur, chute, segments=5, gris=.25):
    VV, FF, CC, k0 = [], [], [], 0
    for p, d, l in zip(racines, dirs, longueurs):
        d = d / np.linalg.norm(d); e = np.cross(d, [0.03, .2, 1]); e /= np.linalg.norm(e); h = np.cross(d, e)
        ton = ROUX * rng.uniform(.70, 1.22) if rng.random() > gris else GRIS * rng.uniform(.75, 1.1)
        for i in range(segments):
            t = i / (segments - 1); q = p + d * l * t + chute * l * t * t; w = epaisseur * (1 - .86 * t ** 1.6) * (.75 + .5 * np.sin(np.pi * min(1, t + .25)))
            for a in (0, 2.094, 4.189): VV.append(q + w * (np.cos(a) * e + np.sin(a) * h)); CC.append(ton * (.72 + .36 * t))
            if i:
                for a in range(3):
                    A, B_ = k0 + (i - 1) * 3 + a, k0 + (i - 1) * 3 + (a + 1) % 3; FF += [[A, B_, A + 3], [B_, B_ + 3, A + 3]]
        k0 += 3 * segments
    return np.array(VV), np.array(FF), np.array(CC)


HP = tete[0]
def peau_z(x, y):
    k = np.hypot(HP[:, 0] - x, HP[:, 1] - y) < .0065; k &= HP[:, 2] > .06; return HP[k][:, 2].max() if k.any() else .13


# Grands favoris roux et bouclés, comme sur son portrait.
R, D, Lg = [], [], []
devant = lambda y: .080 + .020 * lisse(1.545, 1.500, y)
cand = HP[(np.abs(HP[:, 0]) > .040) & (P0[:, 1] > 1.482) & (P0[:, 1] < 1.572) & (P0[:, 2] > .050) & (P0[:, 2] < devant(P0[:, 1]))]
for i in range(1500):
    p = cand[rng.integers(len(cand))] + rng.normal(0, .0022, 3) * [0, 1, 1]; sg = np.sign(p[0]); k = np.argmin(((HP - p) ** 2).sum(1)); p = np.array([HP[k][0] - sg * .0004, p[1], p[2]])
    bas = lisse(1.565, 1.500, p[1]); R.append(p); D.append([sg * (.45 + .5 * bas), -.75 + rng.normal(0, .35), .05 + rng.normal(0, .4)]); Lg.append(rng.uniform(.006, .010) * (1 + .75 * bas))
P, F, C = meches(np.array(R), np.array(D), Lg, .00125, np.array([0, -.45, .1]), 4, .12); poser('Poils', P, F, C, *rigide(len(P), 'head'))
CC_ = composants(S['cheveux'][0], S['cheveux'][1]); m = extraire('cheveux', CC_[0][1]); f = m[1][(m[0][m[1]][:, :, 1] < 1.632).all(1)]
C = ROUX * .62 * (1 + .9 * (lum(m[2]) - 1))[:, None]; g = np.clip(.5 + .5 * bruit(m[0], 160, 15), 0, 1)[:, None] * .35
poser('Poils', visage(m[0]), f, C * (1 - g) + GRIS * .8 * g, *m[3:])

# --- Casque colonial modèle 1877 : liège, toile blanche, six coutures, turban plissé
nu = 96; th = np.linspace(0, 2 * np.pi, nu + 1); av_ = np.cos(th)   # 0 = devant
A, Bz, y0, zc, H = .0870, .1100, 1.6130, .0450, .1220


def ell(k, dy, plus=0.):
    rx, rz = A * k + plus, Bz * k + plus; return np.stack([rx * np.sin(th), np.full(nu + 1, y0 + dy), zc + rz * np.cos(th)], 1)


face, dos, cote = np.clip(av_, 0, 1) ** 1.5, np.clip(-av_, 0, 1) ** 1.3, np.abs(np.sin(th)) ** 2
sail = .023 + .037 * face + .040 * dos; tomb = .019 + .006 * face + .060 * dos
cout = np.exp(-(np.abs(np.angle(np.exp(1j * (6 * th)))) / 6 / .020) ** 2)
G, C = [], []
toile = lambda k: np.array([.80, .70, .54]) * k
for i in range(22):
    ph = np.pi / 2 * (1 - i / 21); k = np.cos(ph) ** .72 if ph < np.pi / 2 - 1e-6 else 0
    r_ = ell(k, H * np.sin(ph) ** 1.12); r_ += (r_ - [0, y0, zc]) * (.012 * cout * min(1, 3 * k))[:, None]
    G.append(r_); C.append(np.array([toile(1 - .10 * q * min(1, 3 * k) - .06 * (1 - np.sin(ph))) for q in cout]))
def bord(t, ep):
    r_ = ell(1, 0); w = np.stack([np.sin(th), 0 * th, np.cos(th)], 1)
    return r_ + w * (sail * t)[:, None] + np.stack([0 * th, -tomb * t ** 1.55 + ep, 0 * th], 1)
for t in np.linspace(.12, 1, 9): G.append(bord(t, 0)); C.append(np.array([toile((1 - .07 * q) * (.93 if t > .93 else 1)) for q in cout]))
w = np.stack([np.sin(th), 0 * th, np.cos(th)], 1)
G.append(bord(1, -.0025) + w * .0018); C.append(np.tile(toile(.88), (nu + 1, 1)))
G.append(bord(1, -.0055)); C.append(np.tile(toile(.80), (nu + 1, 1)))
VERT = np.array([.24, .31, .235])
for t in np.linspace(.96, 0, 8): G.append(bord(t, -.006)); C.append(np.tile(VERT * (.55 + .45 * t), (nu + 1, 1)))
G.append(ell(.93, .004)); C.append(np.tile(VERT * .4, (nu + 1, 1)))
def tourner(P, a=.035):   # légèrement baissé sur les yeux
    P = P - [0, y0, zc]; c_, s_ = np.cos(a), np.sin(a); q = P.copy(); q[:, 1] = P[:, 1] * c_ + P[:, 2] * s_; q[:, 2] = P[:, 2] * c_ - P[:, 1] * s_; return q + [0, y0 + .001, zc]
P, F = nappe(np.array(G)); poser('Casque', tourner(P), F, np.concatenate(C), *rigide(len(P), 'head'))
G, C = [], []
for h, e, c in [(.002, -.001, .5), (.0035, .0040, .8), (.010, .0050, 1.1), (.018, .0050, 1.0), (.0245, .0040, .85), (.026, -.001, .5)]:
    ph = np.arcsin((h / H) ** (1 / 1.12)); r_ = ell(np.cos(ph) ** .72, h); r_ += w * e; G.append(r_); C.append(np.tile(CUIR * c, (nu + 1, 1)))
P, F = nappe(np.array(G)); poser('Cuir', tourner(P), F[:, ::-1], np.concatenate(C) * (1 + .08 * bruit(P, 90, 41))[:, None], *rigide(len(P), 'head'))
G = []
for i in range(9): ph = np.pi / 2 * i / 8; G.append(np.stack([.0125 * np.cos(ph) * np.sin(th[::4]), np.full(25, y0 + H - .002 + .0095 * np.sin(ph)), zc + .0125 * np.cos(ph) * np.cos(th[::4])], 1))
P, F = nappe(np.array(G)); poser('Casque', tourner(P), F[:, ::-1], np.tile(toile(.93), (len(P), 1)), *rigide(len(P), 'head'))

# --- Sabre d'infanterie au côté gauche, fourreau d'acier
def tube(pts, rx, rz, c, os, seg=12):
    pts = np.array(pts, float); G = []
    for i, p in enumerate(pts):
        d = pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]; d /= np.linalg.norm(d); e = np.cross(d, [1, 0, 0]); e /= np.linalg.norm(e); h = np.cross(d, e)
        a = np.linspace(0, 2 * np.pi, seg + 1); G.append(p + np.outer(np.cos(a), e) * (rx[i] if np.ndim(rx) else rx) + np.outer(np.sin(a), h) * (rz[i] if np.ndim(rz) else rz))
    P, F = nappe(np.array(G)); poser('Metal' if c is not CUIR else 'Cuir', P, F, np.tile(c, (len(P), 1)) * (1 + .12 * bruit(P, 70, 17))[:, None], *rigide(len(P), os))


t = np.linspace(0, 1, 18)[:, None]; h0, h1 = np.array([.232, .900, .070]), np.array([.300, .150, -.235])
axe = h0 + (h1 - h0) * t + np.array([0, 0, -.022]) * np.sin(np.pi * t)
tube(axe, .0145 - .004 * t[:, 0], .0075, ACIER, 'pelvis')
for k in (1, 6): tube([axe[k] + (h0 - h1) * .012, axe[k] - (h0 - h1) * .012], .017, .010, OR * .9, 'pelvis')
u = (h0 - h1) / np.linalg.norm(h0 - h1); av2 = np.array([0, .33, .94])
tube([h0 + u * s for s in np.linspace(.004, .125, 8)], [.013, .0125, .014, .0145, .014, .0125, .012, .013], .0115, NOIR * 1.4, 'pelvis')
tube([h0 + u * .125, h0 + u * .140], [.014, .009], [.013, .008], OR, 'pelvis')
for dx in (-.022, 0, .022):
    tube([h0 + u * (.002 + .130 * s) + av2 * .052 * np.sin(np.pi * s) ** .8 + np.array([dx, 0, 0]) * np.sin(np.pi * s) for s in np.linspace(0, 1, 14)], .0032, .0026, OR, 'pelvis', 8)
tube([np.array([.196, .955, .070]), np.array([.226, .925, .072]), axe[1]], .010, .0025, CUIR, 'pelvis')
tube([np.array([.190, .950, -.050]), np.array([.235, .80, -.075]), axe[6]], .010, .0025, CUIR, 'pelvis')

# --- Écriture : une surface par famille, sommets recollés, normales refaites
noms = []; vues = []; data = bytearray(); acces = []


def ecrire(a, typ, comp, cible=None, borne=False):
    while len(data) % 4: data.append(0)
    o = len(data); data.extend(a.tobytes()); v = {'buffer': 0, 'byteOffset': o, 'byteLength': a.nbytes}
    if cible: v['target'] = cible
    vues.append(v); d = {'bufferView': len(vues) - 1, 'componentType': comp, 'count': len(a), 'type': typ}
    if borne: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
    acces.append(d); return len(acces) - 1


def copier(i):
    a = J['accessors'][i]; v = J['bufferViews'][a['bufferView']]; t = np.dtype('<' + T[a['componentType']])
    r = np.frombuffer(B, t, a['count'] * N[a['type']], v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, N[a['type']])
    return ecrire(r, a['type'], a['componentType'], None, 'min' in a) if a['type'] != 'SCALAR' else ecrire(r.reshape(-1), a['type'], a['componentType'], None, False)


animations = []
for a in J['animations'][:1]:
    a = json.loads(json.dumps(a))
    for s in a['samplers']:
        e = s['input']; s['input'] = copier(e); acces[s['input']]['min'] = J['accessors'][e]['min']; acces[s['input']]['max'] = J['accessors'][e]['max']; s['output'] = copier(s['output'])
    animations.append(a)
peau = dict(J['skins'][0]); peau['inverseBindMatrices'] = copier(peau['inverseBindMatrices'])
maillages = []; total = 0
for nom in dict.fromkeys(x[0] for x in SORTIE):
    V, F, C, Jn, W = [], [], [], [], []; k = 0
    for s in SORTIE:
        if s[0] != nom: continue
        g, r_ = np.unique(s[2], return_inverse=True); f = r_.reshape(-1, 3); P = s[1][g]
        q, prem, inv = np.unique(np.round(P * 50000).astype(np.int64), axis=0, return_index=True, return_inverse=True); inv = inv.ravel()
        c = np.zeros((len(q), 3)); n_ = np.zeros(len(q)); np.add.at(c, inv, s[3][g]); np.add.at(n_, inv, 1)
        f = inv[f]; f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
        V.append(P[prem]); F.append(f + k); C.append(c / n_[:, None]); Jn.append(np.asarray(s[4])[g][prem]); W.append(np.asarray(s[5])[g][prem]); k += len(q)
    V, F, C, Jn, W = map(np.concatenate, (V, F, C, Jn, W)); nn = np.zeros_like(V); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    for i in range(3): np.add.at(nn, F[:, i], fn)
    nn /= np.maximum(np.linalg.norm(nn, axis=1), 1e-12)[:, None]; total += len(F); print(nom, len(V), 'points', len(F), 'triangles')
    maillages.append({'name': nom, 'primitives': [{'attributes': {'POSITION': ecrire(V.astype('<f4'), 'VEC3', 5126, 34962, True), 'NORMAL': ecrire(nn.astype('<f4'), 'VEC3', 5126, 34962),
        'COLOR_0': ecrire(np.clip(C, 0, 1).__pow__(2.2).astype('<f4'), 'VEC3', 5126, 34962), 'JOINTS_0': ecrire(Jn.astype('u1'), 'VEC4', 5121, 34962), 'WEIGHTS_0': ecrire(W.astype('<f4'), 'VEC4', 5126, 34962)},
        'indices': ecrire(F.astype('<u4').reshape(-1), 'SCALAR', 5125, 34963), 'mode': 4}]})
print('total', total)
noeuds = json.loads(json.dumps(J['nodes'])); visibles = [i for i, x in enumerate(noeuds) if 'mesh' in x]; libres = visibles[:]
for i in visibles: noeuds[i].pop('mesh'); noeuds[i].pop('skin', None); noeuds[i].pop('weights', None)
assert len(maillages) <= len(libres), (len(maillages), len(libres))
for k, m in enumerate(maillages): noeuds[libres[k]].update({'mesh': k, 'skin': 0, 'name': m['name']})
for k in libres[len(maillages):]: noeuds[k]['name'] = 'Vide%d' % k
g = {'asset': {'version': '2.0', 'generator': 'Rimbaud, atelier officier'}, 'scene': 0, 'scenes': J['scenes'], 'nodes': noeuds, 'meshes': maillages, 'skins': [peau], 'animations': animations, 'accessors': acces, 'bufferViews': vues, 'buffers': [{'byteLength': len(data)}]}
t = json.dumps(g, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4)
while len(data) % 4: data.append(0)
open(sys.argv[2], 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(data)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(data), 0x4E4942) + data)

# --- Silhouette pour l'ombre au sol : debout de trois quarts, bras le long du corps
from PIL import Image, ImageDraw, ImageFilter
im = Image.new('L', (256, 1024), 0); d = ImageDraw.Draw(im); a = .7
for s in SORTIE:
    P = s[1].copy(); loin = np.maximum(np.abs(P[:, 0]) - .235, 0); est = (np.abs(P[:, 0]) > .22) & (P[:, 1] > .85) & (s[0] in ('Vareuse', 'Peau'))
    P[est, 0] = np.sign(P[est, 0]) * (.235 + loin[est] * .25)
    u = (P[:, 0] * np.cos(a) + P[:, 2] * np.sin(a)) / 1.2 * 256 + 128; v = P[:, 1] / 1.8 * 1024
    for f in s[2]: d.polygon([(u[k], v[k]) for k in f], fill=255)
A_ = np.zeros((1024, 256)); flous = [np.asarray(im.filter(ImageFilter.GaussianBlur(r))).astype(float) for r in (2, 5, 10, 16)]
for y in range(1024):
    q = y / 1023 * 3; k = min(int(q), 2); A_[y] = flous[k][y] * (1 - q + k) + flous[k + 1][y] * (q - k)
Image.fromarray(A_.astype(np.uint8)).resize((128, 512), Image.LANCZOS).save(sys.argv[2].replace('officier_residence.glb', 'ombre.png'))
