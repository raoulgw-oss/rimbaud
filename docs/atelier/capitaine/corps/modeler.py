"""Le capitaine sur l'humain de Codex, modelé fin dans la pose de liaison du squelette commun.
usage : python3 modeler.py generique_v38.glb corps.npz capitaine.npz
Le modèle fin ne va pas dans le jeu : alleger.py en tire un corps léger et une image qui porte les plis."""
import os, sys
ICI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(ICI, '..', '..', 'personnages'))
import numpy as np
import atelier, tenues as T
from atelier import Personne, Squelette, adoucir, bruit, couper, lisse, pli, trancher
from galerie import MOUSTACHE, RIDES, TRAITS
from tete import LISTE, ORDRE, Tete
from tenues import dehors, etoffe, nappe, rayon_polaire, sommets, tube
from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree

GLB, CORPS, DEST = sys.argv[1:4]
CREME = np.array([.86, .79, .64]); BLEU = np.array([.110, .225, .315]); OR = np.array([.78, .60, .30]); LIN = np.array([.90, .86, .77]); ROUGE = np.array([.66, .175, .110])
OCRE = np.array([.63, .46, .27]); BRUN = np.array([.29, .150, .090]); INDIGO = np.array([.330, .400, .500]); CUIR = np.array([.44, .235, .115]); SOULIER = np.array([.31, .165, .095]); LAITON = np.array([.80, .62, .30])
TAU = 2 * np.pi

# Visage : la quarantaine, nez busqué, pommettes hautes, yeux plissés par le soleil, barbe courte et serrée.
VISAGE = dict(poil=(.120, .086, .068), fard=.80, ton=(1., 1., 1.), oeil=.80, sourcils=2.3, fronce=.0018, bas=.0012, paupiere=.0027, oreilles=1.04,
              relief=TRAITS(arcade=.0038, pommette=.0032, joue=-.0050, machoire=.0042, menton=.0034, aile=.0016, arete=.0024, coin=-.0052, levre=.0014, sillon=-.0026), ombres=RIDES(.65, .10))


class Libre(Tete):
    """Proportions choisies à la main : ce visage n'a pas de portrait peint."""
    def __init__(self, nom, V, oeil=1.):
        from scipy.interpolate import RBFInterpolator
        c = LISTE.copy(); d = dict(nez=(0, -.0030), aileR=(.0006, -.0022), aileL=(-.0006, -.0022), nez_bas=(0, -.0026), boucheR=(-.0010, -.0016), boucheL=(.0010, -.0016), bouche=(0, -.0016), levre_haut=(0, -.0022), levre_bas=(0, -.0012), menton=(0, -.0030),
                                   tempeR=(.0020, 0), tempeL=(-.0020, 0), joueR=(.0030, 0), joueL=(-.0030, 0), machoireR=(.0012, -.001), machoireL=(-.0012, -.001), angleR=(-.0015, -.0025), angleL=(.0015, -.0025), sourcilR_mil=(0, -.0018), sourcilL_mil=(0, -.0018), sourcilR_ext=(0, -.0016), sourcilL_ext=(0, -.0010))
        for k, v in d.items(): c[ORDRE.index(k)] += v
        for h, b in ((2, 3), (6, 7)): m = (c[h] + c[b]) / 2; c[h] = m + (c[h] - m) * oeil; c[b] = m + (c[b] - m) * oeil
        self.cible = c; self.champ = RBFInterpolator(LISTE, c - LISTE, kernel='thin_plate_spline', smoothing=2e-6, degree=1); self.peau = np.array([.585, .385, .272])

    def texture(self): return None


atelier.Tete = Libre
sq = Squelette(GLB); B = np.linalg.inv(sq.IB); sq.L = [np.linalg.inv(B[q]) @ B[i] if q >= 0 else B[i] for i, q in enumerate(sq.parent)]; sq.calculer()   # pose de liaison
p = Personne(sq, CORPS, 'capitaine', mince=.30, muscle=.30, age=.10, modele=VISAGE)
A = lambda k: sq.G[sq.id[k]][:3, 3].copy()
V0 = p.V[:13380]; PIECES = []   # (nom, sources fines, groupe)


def garder(nom, V, F, C, groupe=255, os=None, rigide=None, sur=None):
    """Range une pièce. `sur` : pièce fine dessinée sur cette autre pièce, jamais allégée à part."""
    n = len(p.pieces); p.poser(nom, V, F, C, os=os, rigide=rigide); PIECES.append((n, nom, groupe, sur or nom))


def bords(F):
    """Boucles de bord d'une surface ouverte."""
    E = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, n = np.unique(E, axis=0, return_counts=True); u = u[n == 1]; v = {}
    for a, b in u: v.setdefault(a, []).append(b); v.setdefault(b, []).append(a)
    L = []
    while v:
        a = next(iter(v)); l = [a]
        while True:
            b = next((x for x in v.get(l[-1], ()) if x not in l[-2:-1]), None)
            if b is None or b not in v: v.pop(l[-1], None); break
            v[l[-1]].remove(b); v[b].remove(l[-1])
            if not v[l[-1]]: v.pop(l[-1])
            if b == l[0]: v.pop(b, None); break
            l.append(b)
        if len(l) > 12: L.append(np.array(l))
    return L


def ligne(P, pas, ferme=True):
    """Même ligne, points réguliers et adoucis."""
    for _ in range(12): Q = .25 * np.roll(P, 1, 0) + .5 * P + .25 * np.roll(P, -1, 0); Q[[0, -1]] = Q[[0, -1]] if ferme else P[[0, -1]]; P = Q
    R = np.concatenate([P, P[:1]]) if ferme else P; s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(R, axis=0), axis=1))]; t = np.linspace(0, s[-1], max(12, int(s[-1] / pas)) + 1); t = t[:-1] if ferme else t
    return np.stack([np.interp(t, s, R[:, k]) for k in range(3)], 1)


# --- Gilet -------------------------------------------------------------------------------------------
tronc = sommets(p, 'spine', 'clavicle', 'pelvis', 'neck_01') | (sommets(p, 'upperarm') & (np.abs(p.V[:, 0]) < .205)); CH = p.champ(tronc, .007)


def ouverture(P):
    """Échancrure : en pointe sur la poitrine, presque fermée à la taille."""
    return .010 + .058 * lisse(1.21, 1.40, P[:, 1]) ** 1.15


def bord_gilet(P):
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]; m = np.hypot((y - 1.316) / .092, (z - .010) / .080) - 1; m = np.where(x > .10, m * .085, 9.)
    col = np.where(y > 1.33, (np.hypot(x / .076, (z - .000) / .072) - 1) * .07, 9.); d = np.where(z > .03, x - ouverture(P), 9.)
    return np.minimum(np.minimum(m, col), np.minimum(d, y - .925))


P, F = CH.surface(CH.tendre(.110, .017, 2.2)); P = adoucir(P, F, 10); P, F = couper(P, F, 1.47 - P[:, 1])
for _ in range(1): P, F, s = couper(P, F, bord_gilet(P), bord_gilet(P))
N = T.normales(P, F); x, y, z = P.T; an = np.arctan2(x, z - .0)
dos = lisse(.02, -.05, z); taille = lisse(1.13, .98, y)
h = .55 * pli(y * 92 + 2.6 * np.sin(2 * an + .6) + 1.7 * bruit(P, 7, 3)) * taille + .60 * pli(x * 34 * (1 - .4 * taille) + 9 * (y - 1.2) * np.sign(x) + 1.6 * bruit(P, 5, 5)) * (.35 + .65 * dos) * lisse(1.38, 1.24, y) + .35 * bruit(P, 9, 8)
couture = np.minimum(np.where(z < 0, np.abs(x), 9), np.abs(np.abs(x) - .155 + .10 * (y - 1.2)) + 9 * (y > 1.22))   # milieu du dos et côtés
P = P + N * (.0042 * h * lisse(.0, .020, s) - .0022 * np.exp(-(couture / .0035) ** 2))[:, None]
C = etoffe(P, F, h, BLEU, None, 21, .07); C *= (1 - .30 * np.exp(-(couture / .0022) ** 2))[:, None]; C = C * (1 - .16 * lisse(1.30, 1.42, y)[:, None]) + np.array([.42, .40, .36]) * .16 * lisse(1.30, 1.42, y)[:, None]   # épaules passées au soleil
P, F, b, s, C = trancher(P, F, s, [.0, .0085, .0125, .0165], C); haut = P[:, 1] > .96
for k, q in ((1, OR), (2, BLEU * .55), (3, OR * .92)): w = (b == k) & haut; C[w] = q * (.80 + .22 * np.sin(P[w].sum(1) * 900) ** 2)[:, None]
garder('Gilet', P, F, C); GILET = P
for l in bords(F):
    L = ligne(P[l], .008); L = L if L[:, 1].min() > .94 else L[L[:, 1] > .94]
    if np.ptp(L[:, 1]) < .02 or len(L) < 12: continue
    V, G = tube(L, .0036, 6, ferme=np.linalg.norm(L[0] - L[-1]) < .02, haut=(.3, .2, 1)); garder('Gilet', V, G, OR * (.80 + .28 * np.sin(np.arange(len(V)) // 7 * 1.9) ** 2)[:, None], sur='Gilet')

# --- Chemise : plastron, col droit ouvert, manches roulées -------------------------------------------
P, F = CH.surface(CH.tendre(.060, .008, 1.6)); P = adoucir(P, F, 6); x, y, z = P.T
P, F = couper(P, F, np.minimum(np.minimum(y - .95, 1.418 - y + .10 * lisse(.0, -.05, z) * 0), np.maximum(.105 - np.abs(x) - 9 * (z < .02), y - 1.335)))
x, y, z = P.T; fente = np.where((z > 0) & (y > 1.31), np.abs(x) - .55 * np.maximum(y - 1.325, 0), 9.); P, F = couper(P, F, fente); N = T.normales(P, F); x, y, z = P.T
h = pli(x * 95 + 1.4 * bruit(P, 6, 31)) * lisse(1.36, 1.25, y) * .8 + .5 * bruit(P, 14, 33); P = P + N * (.0020 * h)[:, None]; C = etoffe(P, F, h, LIN, None, 34)
C *= (1 - .30 * np.exp(-((np.abs(x) - .0) / .0018) ** 2) * (z > 0) * (y < 1.325))[:, None]; garder('Chemise', P, F, C)
for yb in (1.285, 1.225, 1.165, 1.105):
    k = np.argmin(np.abs(P[:, 1] - yb) + np.abs(P[:, 0]) * 2 + 9 * (P[:, 2] < 0)); V, G = T.tour([(0, .0022), (.0040, .0018), (.0052, 0), (.0052, -.003)], P[k] + [.004, 0, .001], (0, .1, 1), 10); garder('Chemise', V, dehors(V, G), np.array([.46, .33, .20]), sur='Chemise')
an = np.linspace(-np.pi, np.pi, 145); q = V0[(np.abs(V0[:, 0]) < .09) & (np.abs(V0[:, 1] - 1.425) < .018)]; r0 = rayon_polaire(q[:, [0, 2]] - [0, .004], an); G = []
for _ in range(8): r0[:-1] = .25 * np.roll(r0[:-1], 1) + .5 * r0[:-1] + .25 * np.roll(r0[:-1], -1)
r0[-1] = r0[0]; ouvre = lisse(.42, .10, np.abs(an))
for t, e in [(0, .0105), (.25, .0115), (.6, .0105), (.93, .0095), (1.0, .0070), (.95, .0040), (.5, .0035)]:
    r = r0 + e + .006 * t * np.abs(np.sin(an / 2)) * 0; G.append(np.stack([r * np.sin(an), 1.402 + .038 * t - .010 * np.cos(an) - .052 * ouvre * (.4 + .6 * t), .004 + r * np.cos(an) + .010 * ouvre], 1))
G = np.array(G); G = G[:, np.abs(an) > .20]; P, F = nappe(G); F = dehors(P, F, np.array([0, 1.41, .0])); garder('Chemise', P, F, etoffe(P, F, .3 * bruit(P, 60, 3), LIN * 1.02, None, 35))


def polaire(V, a, d, e1, e2, S, an, large=.018, lim=.12):
    """Rayon du corps autour d'un axe, pour chaque station et chaque angle."""
    s = (V - a) @ d; X = np.stack([(V - a) @ e1, (V - a) @ e2], 1); R = []
    for t in S: k = (np.abs(s - t) < large) & (np.hypot(*X.T) < lim); R.append(rayon_polaire(X[k], an))
    R = np.array(R)
    for _ in range(6): R[:, :-1] = .25 * np.roll(R[:, :-1], 1, 1) + .5 * R[:, :-1] + .25 * np.roll(R[:, :-1], -1, 1); R[:, -1] = R[:, 0]; R[1:-1] = .25 * R[:-2] + .5 * R[1:-1] + .25 * R[2:]
    return R


for c, sg in (('l', 1), ('r', -1)):
    a, b = A('upperarm_' + c), A('lowerarm_' + c); d = b - a; L = np.linalg.norm(d); d /= L; e2 = np.array([0, 0, 1.]); e2 -= (e2 @ d) * d; e2 /= np.linalg.norm(e2); e1 = np.cross(e2, d) * sg; bas = -np.sign(e1[1])   # e1 : dessous ou dessus du bras
    M = V0[sommets(p, 'upperarm_' + c, 'lowerarm_' + c, 'clavicle_' + c)[:13380]]; an = np.linspace(-np.pi, np.pi, 161); fin = L * .93; roul = L * .72; S = np.linspace(-.045, roul + .004, 66)
    R = polaire(M, a, d, e1, e2, S, an, lim=.085); SS, AN = np.meshgrid(S, an, indexing='ij'); u = lisse(-.02, roul, SS); des = .5 + .5 * np.cos(AN) * bas   # 1 sous le bras : l'étoffe pend
    g = np.stack([np.cos(AN) * .06, SS * 1.0, np.sin(AN) * .06], -1).reshape(-1, 3); br = lambda f, k: bruit(g, f, k + (sg > 0) * 7).reshape(AN.shape)
    serre = lisse(roul - .045, roul, SS); tete_ = lisse(.045, -.01, SS)
    h = .60 * pli(SS * 105 + 1.8 * np.sin(AN + .8) + 2.2 * br(9, 41)) * (.35 + .65 * serre) + .55 * pli(AN * 4 + SS * 26 * sg + 1.8 * br(8, 43)) * (1 - .5 * serre) + .45 * pli(AN * 7 + 1.2 * br(9, 45)) * tete_
    R = R + .0075 + .016 * np.sin(np.clip(u, 0, 1) * np.pi * .60) ** .8 + .012 * u * des + .0062 * h * lisse(-.045, .01, SS); G = a + SS[..., None] * d + R[..., None] * (np.cos(AN)[..., None] * e1 + np.sin(AN)[..., None] * e2)
    P, F = nappe(G); F = dehors(P, F); garder('Manche_' + c, P, F, etoffe(P, F, h.ravel(), LIN, .22 * lisse(.0, .2, SS.ravel()), 47))
    # Le revers : trois tours d'étoffe roulée, puis le bord rentre jusqu'à la peau.
    v = np.linspace(0, 1, 46); Sv = roul - .004 + (fin - roul + .004) * v; r1 = polaire(M, a, d, e1, e2, Sv, an, lim=.075); VV, AN = np.meshgrid(v, an, indexing='ij')
    bour = np.abs(np.sin(VV * np.pi * 2.6 + .25 * np.sin(AN * 2 + sg))) ** .6; ferme = lisse(1.0, .90, VV) * lisse(-.02, .06, VV); h = pli(AN * 9 + VV * 9 * sg + 1.4 * np.sin(AN * 2.3)) * .6 + bour * .8 - .4
    R = r1 + .003 + (.0165 + .0095 * bour + .0022 * h + .006 * (.5 + .5 * np.cos(AN) * bas)) * ferme; G = a + (Sv[:, None] + .004 * np.sin(AN * 2 + 1))[..., None] * d + R[..., None] * (np.cos(AN)[..., None] * e1 + np.sin(AN)[..., None] * e2)
    P, F = nappe(G); F = dehors(P, F); garder('Manche_' + c, P, F, etoffe(P, F, h.ravel(), LIN * [.97, .95, .91], .30, 49))

# --- Futa, ceinture ----------------------------------------------------------------------------------
n0 = len(p.pieces); P, F = T.jupe(p, haut=.965, bas=.535, teinte=OCRE, evase=.022, pan=-.55, plis=1.15, graine=61, nu=360, nv=120, nom='Futa', bandes=[(.018, .014, BRUN), (.034, .006, (.86, .74, .50)), (.046, .010, BRUN), (.066, .004, (.86, .74, .50))]); PIECES.append((n0, 'Futa', 127, 'Futa'))
C = p.pieces[n0][3]; y = P[:, 1] - .535; q = bruit(P * [1, .06, 1], 420, 7) * .5 + bruit(P * [.06, 1, .06], 420, 9) * .5; C *= (1 + .10 * q)[:, None]; w = np.exp(-((P[:, 1] - .78) / .10) ** 2) * .12; C[:] = C * (1 - w[:, None]) + OCRE * 1.25 * w[:, None]   # fil teint, usé sur les cuisses
an = np.linspace(-np.pi, np.pi, 241); v = np.linspace(0, 1, 60); AN, VV = np.meshgrid(an, v); y = .912 + .118 * VV; X = np.concatenate([GILET, V0[sommets(p, 'pelvis', 'spine_01', 'spine_02', 'thigh')[:13380]], P[P[:, 1] > .90]]); R = []
for yy in y[:, 0]: k = np.abs(X[:, 1] - yy) < .02; R.append(rayon_polaire(X[k][:, [0, 2]], an))
R = np.array(R); 
for _ in range(10): R[:, :-1] = .25 * np.roll(R[:, :-1], 1, 1) + .5 * R[:, :-1] + .25 * np.roll(R[:, :-1], -1, 1); R[:, -1] = R[:, 0]; R[1:-1] = .25 * R[:-2] + .5 * R[1:-1] + .25 * R[2:]
g = np.random.default_rng(63); d = np.full(AN.shape, -1.); fin = np.zeros(AN.shape); qui = np.zeros(AN.shape)
for i, c in enumerate((.10, .92, .34, .74, .54)):   # cinq tours qui se recouvrent
    u = (VV - c - .055 * np.sin(AN + g.uniform(0, TAU)) - .02 * np.sin(2 * AN + i)) / g.uniform(.15, .19); q = np.where(np.abs(u) < 1, 1 - .75 * np.abs(u) ** 2.4, -1) + .22 * i / 5; k = q > d; d = np.where(k, q, d); fin = np.where(k, np.sin(u * 6.5 + 1.2 * np.sin(AN * 1.5 + i) + i), fin); qui = np.where(k, i, qui)
d = np.clip(d, 0, 1.3); bout = lisse(0, .06, VV) * lisse(1, .94, VV); R = R + .0025 + (.0135 * d + .0017 * fin) * bout; P, F = nappe(np.stack([R * np.sin(AN), y, R * np.cos(AN)], -1)); F = dehors(P, F, np.array([0, .97, 0])); h = np.clip(d - .55 + .42 * fin, -1, 1).ravel()
garder('Ceinture', P, F, etoffe(P, F, h, ROUGE, None, 65) * (.90 + .05 * qui.ravel())[:, None])
# Le nœud, à gauche derrière la hanche, et ses deux bouts frangés qui dansent avec la futa.
k = np.argmin(np.hypot(P[:, 0] - .30, P[:, 2] + .13) + np.abs(P[:, 1] - .965)); K = P[k] + [.006, 0, -.004]; n = np.array([.80, 0, -.60]); lat = np.array([.60, 0, .80])
t = np.linspace(-1, 1, 40); V, F = tube(K + np.outer(t * .034, [0, 1, 0]) + np.outer(.010 * np.cos(t * 1.4), n), .021 * np.sqrt(1 - .93 * t ** 2), 26, aplati=.75, haut=n); h = pli(np.tile(np.linspace(0, TAU, 27), 40) * 4 + np.repeat(t, 27) * 3); V = V + T.normales(V, dehors(V, F)) * (.0025 * h)[:, None]; garder('Bouts', V, dehors(V, F), etoffe(V, F, h, ROUGE, None, 66), 127)
for i, (lg, dx, ph) in enumerate(((.255, .016, 0.), (.200, -.022, 1.3))):
    t = np.linspace(0, 1, 60); w = np.linspace(-1, 1, 34); TT, WW = np.meshgrid(t, w, indexing='ij'); large = .016 + .030 * lisse(0, .55, TT); sag = pli(WW * 5.2 + ph + 1.1 * np.sin(TT * 3 + ph)) * .0065 * lisse(0, .25, TT)
    fut = p.pieces[n0][1]; axe = K + np.outer(t, [0, -lg, 0]) + np.outer(dx * lisse(0, .6, t), lat); G = axe[:, None] + (WW * large)[..., None] * lat
    rr = np.hypot(fut[:, 0], fut[:, 2]); D = cKDTree(np.c_[np.arctan2(fut[:, 0], fut[:, 2]) * .22, fut[:, 1]]); q = np.c_[np.arctan2(G[..., 0].ravel(), G[..., 2].ravel()) * .22, G[..., 1].ravel()]; rf = np.maximum(rr[D.query(q, k=12)[1]].max(1).reshape(TT.shape), (np.hypot(K[0], K[2]) + .006) * lisse(.22, .0, TT)); cap = np.stack([np.sin(q[:, 0] / .22), 0 * q[:, 0], np.cos(q[:, 0] / .22)], 1).reshape(*TT.shape, 3)
    G = cap * (rf + .010 + .008 * i + sag)[..., None] + G * [0, 1, 0]; V, F = nappe(G); W, H = nappe(G - cap * .0035); C = etoffe(V, F, sag.ravel() / .0065, ROUGE, None, 67 + i); y = np.tile(t[:, None], 34).ravel(); l = (np.abs(y - .80) < .012) | (np.abs(y - .855) < .010); C[l] = (.86, .70, .42) * (.8 + .2 * sag.ravel()[l, None] / .0065); fr = y > .90; C[fr] *= (.55 + .55 * (np.sin(np.tile(w, 60)[fr] * 46) > -.2))[:, None]
    F = F if (np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]).sum(0) @ n) > 0 else F[:, ::-1]; garder('Bouts', np.concatenate([V, W]), np.concatenate([F, F[:, ::-1] + len(V)]), np.concatenate([C, C * .55]), 127)

# --- Pantalon resserré à la cheville, souliers -------------------------------------------------------
for c, sg in (('l', 1), ('r', -1)):
    J = [A(k + c) for k in ('thigh_', 'calf_', 'foot_')]; Y = np.linspace(.80, .098, 120); ax = np.stack([np.interp(Y, [J[2][1], J[1][1], J[0][1]], [J[2][k], J[1][k], J[0][k]]) for k in (0, 2)], 1); an = np.linspace(-np.pi, np.pi, 161); M = V0[(sommets(p, 'thigh_' + c, 'calf_' + c, 'foot_' + c)[:13380]) & (V0[:, 1] > .075)]; M = np.r_[M, M[M[:, 1] > .84] + [0, .0, 0]]; haut_ = M[:, 1].max()
    R = []
    for y, o in zip(Y, ax): k = np.abs(M[:, 1] - min(y, haut_ - .02)) < .020; R.append(rayon_polaire(M[k][:, [0, 2]] - o, an))
    R = np.array(R)
    for _ in range(8): R[:, :-1] = .25 * np.roll(R[:, :-1], 1, 1) + .5 * R[:, :-1] + .25 * np.roll(R[:, :-1], -1, 1); R[:, -1] = R[:, 0]; R[1:-1] = .25 * R[:-2] + .5 * R[1:-1] + .25 * R[2:]
    YY, AN = np.meshgrid(Y, an, indexing='ij'); g = np.stack([np.sin(AN) * .08, YY, np.cos(AN) * .08], -1).reshape(-1, 3); br = lambda f, k: bruit(g, f, k + (sg > 0) * 5).reshape(AN.shape)
    pied = lisse(.30, .135, YY) * lisse(.112, .132, YY); genou = np.exp(-((YY - .47) / .07) ** 2) * (.5 - .5 * np.cos(AN)); poignet = lisse(.134, .124, YY)
    h = .60 * pli(YY * 118 + 2.4 * np.sin(AN * 1.0 + .5 * sg) + 2.0 * br(8, 71)) * np.clip(pied + .75 * genou, 0, 1) + .55 * pli(AN * 4 + 2.0 * br(5, 73) + 6 * YY) * (1 - .55 * pied) * (1 - poignet)
    R = R + .006 + .016 * lisse(.098, .22, YY) + .013 * pied + .0055 * h * (1 - poignet) + .0012 * pli(AN * 26) * poignet; P, F = nappe(np.stack([ax[:, :1] + R * np.sin(AN), YY, ax[:, 1:] + R * np.cos(AN)], -1)); F = dehors(P, F)
    C = etoffe(P, F, h.ravel(), INDIGO, .34 * lisse(.30, .10, P[:, 1]), 75, .08); u = (np.exp(-((P[:, 1] - .50) / .075) ** 2) * (.5 + .5 * np.cos(AN.ravel())) ** 2 * .35)[:, None]; C = C * (1 - u) + INDIGO * 1.35 * u; garder('Pantalon_' + c, P, F, C, 204)
    m = sommets(p, 'foot_' + c, 'ball_' + c) | (sommets(p, 'calf_' + c) & (p.V[:, 1] < .16)); ch = p.champ(m, .005); P, F = ch.surface(ch.tendre(.040, .0065, 1.6)); P = adoucir(P, F, 14); y0 = P[:, 1].min(); semelle = y0 + .013; bas_ = P[:, 1] < semelle; P[bas_, 1] = y0 + .4 * (P[bas_, 1] - y0)
    x, y, z = (P - A('foot_' + c)).T; haut = .112 + .016 * lisse(-.02, -.06, z) - .012 * lisse(.03, .07, z); P, F, y, z, x = couper(P, F, haut - P[:, 1], y, z, x); N = T.normales(P, F)
    cout = np.minimum(np.abs(z - .060 - .25 * np.abs(x)) + 9 * (P[:, 1] < semelle + .004), np.abs(P[:, 1] - semelle - .012) * 1.0); pls = pli(z * 160 + 1.5 * bruit(P, 20, 77)) * np.exp(-((z - .095) / .020) ** 2) * lisse(semelle + .01, semelle + .03, P[:, 1])
    P = P + N * (.0016 * pls - .0014 * np.exp(-(cout / .0022) ** 2))[:, None]; C = SOULIER * (1 + .16 * bruit(P, 34, 78) + .22 * pls)[:, None]; use = lisse(.115, .16, z)[:, None] * .45; C = C * (1 - use) + SOULIER * [1.55, 1.5, 1.4] * use; C *= (1 - .45 * np.exp(-(cout / .0024) ** 2))[:, None]
    k = P[:, 1] < semelle; C[k] = np.array([.15, .095, .065]) * (1 + .3 * bruit(P[k], 60, 79))[:, None]; pou = lisse(semelle + .03, semelle, P[:, 1])[:, None] * .35; C = C * (1 - pou) + np.array([.50, .40, .29]) * pou; garder('Soulier_' + c, P, F, C)
    l = max(bords(F), key=len); L = ligne(P[l], .006); V, G = tube(L, .0042, 6, True, haut=(0, 1, 0)); garder('Soulier_' + c, V, G, SOULIER * .75, sur='Soulier_' + c)

# --- Besace et bandoulière ---------------------------------------------------------------------------
O = np.array([-.262, .772, -.030]); n = np.array([-.985, .05, -.12]); n /= np.linalg.norm(n); u = np.cross([0, 1, 0], n); u /= np.linalg.norm(u); v = np.cross(n, u); LG, HT, EP = .092, .098, .030
th = np.linspace(0, TAU, 129); f = np.linspace(-1, 1, 41); FF, TH = np.meshgrid(f, th, indexing='ij'); se = lambda x, e: np.sign(x) * np.abs(x) ** e; prof = (1 - np.abs(FF) ** 5) ** .30; bosse = 1 - .10 * (np.sin(TH) > 0) * np.abs(np.sin(TH))
G = O + (LG * se(np.cos(TH), .42) * (.80 + .20 * prof) * prof)[..., None] * u + (HT * se(np.sin(TH), .42) * bosse * (.82 + .18 * prof) * prof)[..., None] * v + (EP * FF * (1.05 - .20 * np.sin(TH)))[..., None] * n; P, F = nappe(G); F = dehors(P, F, O); D = P - O; a, b, e = D @ u, D @ v, D @ n
P = P + n * (.004 * bruit(P, 22, 81) * (e > 0))[:, None]; C = CUIR * (.86 + .15 * bruit(P, 26, 82) + .06 * bruit(P, 130, 83))[:, None] * (1 - .35 * lisse(-.055, -.10, b))[:, None]; q = np.abs(np.abs(e) - EP * .80); C *= (1 - .40 * np.exp(-(q / .0020) ** 2))[:, None]; garder('Besace', P, F, C, 76)
a, t = np.meshgrid(np.linspace(-1, 1, 70), np.linspace(0, 1, 70)); bas_ = -.052 * (1 - .35 * a ** 4); bb = np.where(t < .35, .101 + .004 * np.sin(t / .35 * np.pi), .101 + (bas_ - .101) * (t - .35) / .65); ee = np.where(t < .35, -EP * .75 + EP * 1.95 * t / .35, EP * 1.20 + .006 * np.sin((t - .35) / .65 * np.pi)); G = O + (a * .094 * (1 - .05 * t))[..., None] * u + bb[..., None] * v + ee[..., None] * n; bord = np.minimum((1 - np.abs(a)) * .094, (bb - bas_)); P, F = nappe(G); Q, H = nappe(G - ((n + [0, .3, 0]) * .0042))
F = F if (np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]).sum(0) @ n) > 0 else F[:, ::-1]; C = CUIR * 1.10 * (.92 + .16 * bruit(P, 24, 84) + .06 * bruit(P, 140, 85))[:, None]; bo = bord.ravel(); C *= (1 - .45 * np.exp(-((bo - .008) / .0016) ** 2) * (np.sin((P @ u + P @ v) * 900) > -.4))[:, None]; C[bo < .003] *= .6
garder('Besace', np.concatenate([P, Q]), np.concatenate([F, F[:, ::-1] + len(P)]), np.concatenate([C, C * .5]), 76, sur=None)
for q, r, e in (((0, -.030), .0135, .0085), ((0, -.030), .0060, .0115)): V, G = T.tour([(0, e), (r * .7, e), (r, e - .003), (r, -.004)], O + q[1] * v + n * EP * 1.24, n, 18); garder('Besace', V, dehors(V, G), LAITON * (1.0 if r > .01 else .72), 76, sur='Besace')
# Bandoulière : de l'épaule gauche à la besace, tendue sur le gilet et la ceinture.
h1, h2 = np.array([.098, 1.425, .005]), O + v * .085 + n * .006; ax = h1 - h2; LL = np.linalg.norm(ax); ax /= LL; no = np.array([ax[1], -ax[0], 0]); no /= np.linalg.norm(no); av = np.cross(ax, no); av *= np.sign(av[2]); m = (h1 + h2) / 2
X = np.concatenate([GILET, p.pieces[[k for k, q in enumerate(p.pieces) if q[0] == 'Ceinture'][0]][1], p.pieces[n0][1][p.pieces[n0][1][:, 1] > .85], h1[None], h2[None]]); X = X[np.abs((X - m) @ no) < .019]; X2 = np.stack([(X - m) @ ax, (X - m) @ av], 1); an = np.linspace(-np.pi, np.pi, 241)[:-1]; r = rayon_polaire(X2, an)
for _ in range(5): r = .25 * np.roll(r, 1) + .5 * r + .25 * np.roll(r, -1)
L = m + np.outer((r + .0045) * np.sin(an), ax) + np.outer((r + .0045) * np.cos(an), av); w = np.linspace(-1, 1, 14); tg = np.roll(L, -1, 0) - np.roll(L, 1, 0); tg /= np.linalg.norm(tg, axis=1)[:, None]; de = np.cross(tg, no); de *= np.sign((de * (L - m)).sum(1))[:, None]
prof = np.array([-.0035, -.0005, .0026, .0030, .0024, .0028, .0030, .0030, .0028, .0024, .0030, .0026, -.0005, -.0035]); G = L[:, None] + (w * .0175)[None, :, None] * no + prof[None, :, None] * de[:, None]; G = np.concatenate([G, G[:1]]); P, F = nappe(G); F = F if (np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]) * (P[F].mean(1) - m)).sum() > 0 else F[:, ::-1]
W = np.tile(w, len(G)); s = np.repeat(np.arange(len(G)), 14); C = CUIR * .92 * (.92 + .14 * bruit(P, 22, 87) + .05 * bruit(P, 120, 88))[:, None] * (1 - .35 * (np.abs(np.abs(W) - .72) < .10) * (s % 3 > 0))[:, None] * (1 - .4 * (np.abs(W) > .93))[:, None]; garder('Bandouliere', P, F, C)
k = np.argmin(np.linalg.norm(L - np.array([.05, 1.33, -.13]), axis=1)); t = np.linspace(0, TAU, 25)[:-1]; V, G = tube(L[k] + np.outer(.024 * se(np.cos(t), .5), no) + np.outer(.017 * se(np.sin(t), .5), tg[k]) + de[k] * .006, .0032, 6, True, haut=de[k]); garder('Bandouliere', V, G, LAITON, sur='Bandouliere')

# --- Tête : peau, barbe, regard ; avant-bras et mains ------------------------------------------------
n1 = len(p.pieces); p.peau(teinte=1.)
zone = lambda x, y, z: np.maximum(lisse(1.474, 1.467, y) * lisse(.074, .062, np.abs(x)), lisse(.043, .052, np.abs(x)) * lisse(1.540, 1.520, y) * lisse(.012, .028, z)) * lisse(1.418, 1.434, y) * (z > .012)
i = next(k for k in range(n1, len(p.pieces)) if p.pieces[k][0] == 'Peau'); PE = p.pieces[i]; R = p.repos; q = np.clip(zone(*R.T), 0, 1) * (np.arange(len(R)) < 13380) * ~p.zones['lips']; NN = T.normales(R, p.F); PE[1][:] = PE[1] + NN * (q * (.0052 + .0012 * bruit(R, 170, 91)))[:, None]   # la barbe a son épaisseur
p.repos = PE[1].copy()
T.barbe(p, zone, n=2600, long=.0085, epais=.0011, gris=.10, graine=92, fond=.75); MOUSTACHE(p, VISAGE['poil'], n=760, long=.0078, large=.0034, creuse=.75, bout=.034, gris=.06)
T.cheveux(p, epais=(.004, .008), boucle=.0055, relief=.0025, graine=93, meches=60, front=1.60)
for k in range(n1, len(p.pieces)):
    nom, V, F, C, o, w, uv, al = p.pieces[k]
    if nom != 'Peau': PIECES.append((k, nom, 255, 'Tete')); continue
    m = V[F].mean(1); oeil = (F >= 13380).all(1); tete = (m[:, 1] > 1.335) & (np.abs(m[:, 0]) < .13) & ~oeil & ~((m[:, 1] < 1.36) & (m[:, 2] < -.02)); bras = {c: (sg * m[:, 0] > .285) for c, sg in (('l', 1), ('r', -1))}
    p.pieces[k] = (nom, V, F[tete], C, o, w, uv, al); PIECES.append((k, 'Tete', 255, 'Tete')); reste = (V, C, o, w)
    for c in 'lr': p.pieces.append(('Peau', V, F[bras[c]], C, o, w, None, None)); PIECES.append((len(p.pieces) - 1, 'Main_' + c, 255, 'Main_' + c))
    for c, sg in (('l', 1), ('r', -1)): p.pieces.append(('Peau', V, F[oeil & (sg * m[:, 0] > 0)], C, o, w, None, None)); PIECES.append((len(p.pieces) - 1, 'Oeil_' + c, 25, 'Oeil_' + c))

# --- Turban ------------------------------------------------------------------------------------------
g = np.random.default_rng(97); c = np.array([0, 1.645, .034]); an = np.linspace(-np.pi, np.pi, 361); ph = np.linspace(.02, 2.42, 170); PH, AN = np.meshgrid(ph, an, indexing='ij'); U = np.stack([np.sin(PH) * np.sin(AN), np.cos(PH), np.sin(PH) * np.cos(AN)], -1); S = np.sign(U) * np.abs(U) ** .80 * [.116, .086, .128]; S[..., 0] *= 1 + .03 * np.sin(AN * 2 + .5)
d = np.full(AN.shape, -9.); fin = np.zeros(AN.shape); qui = np.zeros(AN.shape)
for i in range(11):
    s = 1 if i % 2 else -1; inc = np.deg2rad(g.uniform(9, 30)) * s; ta = g.uniform(-.6, .6); no = np.array([np.sin(inc) * np.cos(ta), np.cos(inc), np.sin(inc) * np.sin(ta) + .16]); no /= np.linalg.norm(no); o = -.066 + .134 * i / 10; uu = (S @ no - o) / g.uniform(.030, .040)
    q = np.where(np.abs(uu) < 1, 1 - .85 * np.abs(uu) ** 2.2, -9) * g.uniform(.85, 1.15); k = q > d; d = np.where(k, q, d); lg = np.arctan2(S[..., 0], S[..., 2]); fin = np.where(k, np.sin(uu * 7.5 + 1.6 * np.sin(lg * 1.7 + i) + i), fin); qui = np.where(k, i, qui)
d = np.clip(d, -.2, 1.2); P = S + U * (.0165 * d + .0017 * fin)[..., None]; al = np.abs(AN); bas = np.interp(al, [0, .8, 1.5, 2.2, np.pi], [1.606, 1.596, 1.576, 1.556, 1.550]) - c[1]; des = P[..., 1] < bas; r = np.clip((bas - P[..., 1]) / .03, 0, 1); P[..., 1] = np.where(des, bas + .3 * (P[..., 1] - bas) * (1 - r), P[..., 1]); P[..., [0, 2]] *= (1 - .30 * r * des)[..., None]
P = (P + c).reshape(-1, 3); F = nappe(P.reshape(170, 361, 3))[1]; F = dehors(P, F, c); h = np.clip(d * 1.1 - .35 + .34 * fin, -1, 1).ravel(); C = etoffe(P, F, h, CREME, None, 98) * (.93 + .12 * (np.sin(qui * 2.4) * .5 + .5)).ravel()[:, None] * (1 - .35 * r.ravel())[:, None]; ray = (np.abs(np.sin(np.arccos(np.clip(P[:, 1] - c[1], -.1, .1) / .1) * 0 + fin.ravel() * 1.5)) > .985) * (qui.ravel() % 4 == 1); C[ray] = C[ray] * [.80, .62, .42]; garder('Turban', P, F, C, rigide='head')
# Le pan : une étoffe plate et souple, du bas du turban jusqu'entre les omoplates, bout rayé et frangé.
Q = np.array([[.050, 1.612, -.088], [.056, 1.575, -.112], [.050, 1.520, -.108], [.040, 1.455, -.098], [.034, 1.385, -.130], [.032, 1.310, -.158], [.030, 1.215, -.166]]); t = np.linspace(0, 1, 110); L = CubicSpline(np.linspace(0, 1, 7), Q)(t); w = np.linspace(-1, 1, 44); TT, WW = np.meshgrid(t, w, indexing='ij'); large = .019 + .021 * lisse(.05, .70, TT); on = pli(WW * 4.4 + .9 * np.sin(TT * 4) + .5) * (.0062 + .0018 * TT)
tg = np.gradient(L, axis=0); tg /= np.linalg.norm(tg, axis=1)[:, None]; la = np.array([.97, .08, -.10]); la = la - (tg @ la)[:, None] * tg; la /= np.linalg.norm(la, axis=1)[:, None]; de = np.cross(la, tg); de *= np.sign(-de[:, 2])[:, None]; G = L[:, None] + (WW * large)[..., None] * la[:, None] + (on - .006 * WW ** 2)[..., None] * de[:, None]; G[-1, :, 1] += .004 * np.sin(w * 40); V, F = nappe(G); W_, H = nappe(G - de[:, None] * .0035)
F = F if np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]).sum(0)[2] < 0 else F[:, ::-1]; C = etoffe(V, F, on.ravel() / .008, CREME, None, 99); y = TT.ravel(); C *= (.80 + .20 * lisse(0, .12, y))[:, None]
for a, b, q in ((.83, .855, BRUN * 1.6), (.868, .880, OR), (.893, .918, BRUN * 1.6)): k = (y > a) & (y < b); C[k] = q * (.85 + .2 * on.ravel()[k, None] / .008)
k = y > .945; C[k] *= (.60 + .45 * (np.sin(WW.ravel()[k] * 44) > -.2))[:, None]; pt = np.concatenate([V, W_]); part = lisse(1.40, 1.55, pt[:, 1]); o = np.zeros((len(pt), 4), int); o[:, 0] = sq.id['head']; o[:, 1] = sq.id['spine_03']; o[:, 2] = sq.id['neck_01']; milieu = 4 * part * (1 - part) * .5; w4 = np.stack([part * (1 - milieu), (1 - part) * (1 - milieu), milieu, 0 * part], 1)
garder('Pan', pt, np.concatenate([F, F[:, ::-1] + len(V)]), np.concatenate([C, C * .62]), 102, os=(o, w4 / w4.sum(1, keepdims=True)))

p.fondre(); S = {}; k = 0
for i, nom, groupe, sur in PIECES:
    _, V, F, C, o, w, *_ = p.pieces[i]; g, r = np.unique(F, return_inverse=True); S.update({'V%d' % k: V[g].astype('f4'), 'F%d' % k: r.reshape(-1, 3).astype('i4'), 'C%d' % k: np.clip(C[g], .004, 1).astype('f4'), 'O%d' % k: o[g].astype('u1'), 'W%d' % k: w[g].astype('f4'), 'I%d' % k: np.array([nom, str(groupe), sur, str(nom == sur)])}); k += 1
    print('%-12s sur %-12s %7d points %7d triangles' % (nom, sur, len(g), len(F)))
np.savez(DEST, n=k, **S)
