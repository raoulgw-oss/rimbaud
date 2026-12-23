"""La chevelure plantée : des racines sur tout le crâne, un sens du poil, deux tailles de mèches, puis quelques touffes relevées sur la photo.

Rien ne part d'un même point : chaque ruban a sa racine. Le sens du poil vient de lignes guides (photo devant, crâne derrière) ;
la hauteur monte depuis la racine et se couche à mesure ; les rubans voisins se rejoignent vers la pointe.
planter(C, X) -> liste de rubans (ligne, normales, largeur, couche, touffe, relief)."""
from cheveux import *

GAUCHE = PHOTO[:14]                       # tout ce qui part de la raie vers sa droite (gauche de l'image)
DROITE = PHOTO[-13:-9] + PHOTO[-9:]       # l'autre côté de la raie
# touffes relevées sur la photo : ligne (pixels), hauteurs (mm), demi-largeur du pied (mm), nombre de rubans
TOUFFES = [
 ([(300,104),(250,116),(200,131),(136,143)], [20,27,31,38], 7, 15), ([(290,128),(240,138),(195,146),(150,150)], [16,20,24,33], 6, 12), ([(222,176),(190,184),(168,198),(143,222)], [12,20,26,33], 5, 8),
 ([(392,128),(384,104),(378,80),(372,52)], [4,17,30,42], 9, 24), ([(404,134),(406,108),(412,86),(420,66)], [4,17,28,38], 9, 24), ([(416,134),(430,112),(444,96),(462,80)], [3,13,23,32], 8, 20), ([(384,122),(366,104),(352,92),(332,84)], [6,16,22,28], 7, 12), ([(422,136),(440,122),(456,110),(476,102)], [3,10,16,20], 6, 11), ([(396,126),(394,100),(396,78),(392,60)], [5,17,30,40], 9, 20),
 ([(330,108),(310,86),(300,66),(296,44)], [13,28,42,54], 11, 17), ([(296,108),(276,90),(258,74),(240,60)], [16,30,42,52], 11, 17), ([(352,104),(338,82),(326,62),(318,36)], [13,28,43,56], 10, 16), ([(270,112),(246,100),(226,94),(200,96)], [18,30,39,46], 10, 15),
 ([(480,190),(496,178),(512,164),(528,140)], [5,16,26,36], 8, 22), ([(492,196),(508,184),(520,172),(532,158)], [6,16,25,32], 8, 18), ([(500,214),(520,204),(532,192),(541,180)], [7,16,23,28], 7, 15),
]
bruit3 = lambda g, n=10: [(g.normal(size=3), g.uniform(0, 6.28)) for _ in range(n)]


def onde(K, X, taille):
    """Bruit doux dans l'espace, partagé par les voisins."""
    return sum(np.sin(X @ (k / np.linalg.norm(k)) * 6.28 / taille + p) for k, p in K) / np.sqrt(len(K) / 2)


def planter(C, X, graine=5, ecart=3.35):
    g = np.random.default_rng(graine)
    # ---- lignes guides : sens et hauteur
    def ligne(P_, h): return souple(P_, 20), np.interp(np.linspace(0, 1, 20), np.linspace(0, 1, len(h)), h)
    photo = lambda S: [ligne([C.rayon(u, v, a) for (u, v), a in zip(p, h)], h) for p, h, _ in S]
    def dessus(xs, zs, hs): return ligne([(lambda q: q + C.pres(q)[1] * h)(np.array(C.b.ray_cast(Vector((x_, 1900, z_)), Vector((0, -1, 0)))[0])) for x_, z_, h in zip(xs, zs, hs)], hs)
    G = photo(GAUCHE) + [dessus((28, 5, -20, -45, -66, -78), (z, z + 4, z + 4, z + 1, z - 5, z - 12), (5, 14, 20, 23, 23, 20)) for z in (58, 34, 10, -16)]
    D = photo(DROITE) + [dessus((38, 52, 64, 74, 82), (z, z - 1, z - 3, z - 6, z - 10), (4, 9, 13, 16, 17)) for z in (52, 28, 4, -18)]
    B = []
    for az in range(66, 300, 13):
        nuque = 100 < az < 260; e = np.linspace(66, -36 if nuque else 0, 6); t = np.array([0, 8, 13, 15, 14, 12]) * (1 if az < 200 else -.3); h = [8, 15, 17, 14, 9, 4] if nuque else [8, 16, 19, 18, 14, 9]
        B.append(ligne([C.boule(az + a, b, c) for a, b, c in zip(t, e, h)], h))
    def table(L): p = np.concatenate([l for l, _ in L]); t = np.concatenate([np.gradient(l, axis=0) for l, _ in L]); return KD(p), t / np.linalg.norm(t, axis=1, keepdims=True), np.concatenate([h for _, h in L])
    T = {-1: table(G + B), 1: table(D + B)}
    def sens(p, cote, larg=9.):
        kd, t, h = T[cote]; d, i = kd.query(p, k=40); w = np.exp(-(d / (d[0] * .8 + larg)) ** 2); w /= w.sum(); return w @ t[i], w @ h[i]
    C.champ = lambda p, larg=9.: (*sens(p, -1 if p[0] < 40 else 1, larg), 0.)
    # la raie : une limite irrégulière du front à la couronne
    K1, K2, K3, K4 = (bruit3(g) for _ in range(4))
    def raie(p): return np.interp(p[2], [-60, -20, 40, 95, 120], [8, 20, 36, 50, 54]) + 5 * onde(K1, p, 24)
    # ---- racines
    n = C.n[C.u]; pts = X[C.u]; ok = (pts[:, 1] > 1450) & (np.abs(pts[:, 0]) < 100); I = g.permutation(np.flatnonzero(ok)); R = []; grille = {}
    for i in I:
        p = pts[i]; c = tuple((p // ecart).astype(int)); vois = [grille[k] for k in ((c[0] + a, c[1] + b, c[2] + d) for a in (-1, 0, 1) for b in (-1, 0, 1) for d in (-1, 0, 1)) if k in grille]
        if any(((p - v) ** 2).sum() < ecart ** 2 for v in vois) or not cuir(C, p, n[i]): continue
        grille[c] = p; R.append(p)
    R = np.array(R); print('racines', len(R))
    # ---- mèches : grandes (17 mm) et petites (7 mm), chacune avec son caprice
    def semer(d):
        S = []
        for p in R[g.permutation(len(R))]:
            if all(((p - q) ** 2).sum() > d * d for q in S): S.append(p)
        return np.array(S)
    A, a = semer(17.), semer(7.); kA, ka = KD(A), KD(a)
    calme = lambda P_: .40 + .60 * lisse(1600, 1658, np.asarray(P_)[..., 1])          # les côtés restent plus sages que le dessus
    gA = g.normal(size=(len(A), 4)); ga = g.normal(size=(len(a), 4))
    def longueur(p):
        haut = float(lisse(1600, 1650, p[1])); l = 50 + 16 * haut; l = l - 27 * float(lisse(1545, 1480, p[1])); l = l * (1 - .22 * float(lisse(40, 66, p[0]))); return l * (1 - .25 * float(lisse(30, 60, p[2]) * lisse(1600, 1570, p[1])))
    def pousse(p, cote, dev, H, th, lg, tors, ph, lever, m=12):
        L = []; N_ = []; h0 = 0.; s = 0.; ds = lg / (m - 1); q = np.array(p)
        for k in range(m):
            a_, n_, _ = C.pres(q); t, h = sens(a_ + n_ * 8, cote); t = t - n_ * (t @ n_); t /= max(np.linalg.norm(t), 1e-6); c_ = np.cross(n_, t); u = k / (m - 1); an = dev * lisse(-.2, .6, u) + tors * np.sin(ph + 2.6 * u)
            t = t * np.cos(an) + c_ * np.sin(an); hh = max(h * H * (1 + .80 * float(lisse(52, 78, abs(q[0])) * lisse(1540, 1575, q[1]))), 2.); h1 = hh * (1 - np.exp(-s * np.tan(th) / hh)) + lever * u ** 2.2; dh = np.clip(h1 - h0, -.8 * ds, .92 * ds) if k else 0.; h0 = h0 + dh; L.append(a_ + n_ * (h0 - .6)); N_.append(n_); q = a_ + t * np.sqrt(ds * ds - dh * dh); s += ds
        return np.array(L), np.array(N_)
    def caprice(i, v, S, forte): c = calme(S[i]) * (1 - .55 * float(lisse(78, 98, S[i][2]))) * (1 - .55 * float(lisse(42, 66, S[i][0]))); return dict(dev=v[0] * (.42, .22)[forte] * c, H=v[1] * (.20, .12)[forte], tors=(.10 + .16 * abs(v[2])) * c * (1, .5)[forte], ph=v[3] * 3, lever=max(0, v[2]) * (6., 3.)[forte] * c * c)
    cA = [caprice(i, v, A, 0) for i, v in enumerate(gA)]; ca = [caprice(i, v, a, 1) for i, v in enumerate(ga)]
    cote_ = lambda p: -1 if p[0] < raie(p) else 1
    def reglage(i, j, p, fact): x, y = cA[i], ca[j]; return dict(dev=x['dev'] + y['dev'], H=np.clip(1 + x['H'] + y['H'], .55, 1.5) * fact, th=np.radians(30 + 14 * calme(p) + 8 * float(lisse(1640, 1610, p[1])) - 9 * float(np.exp(-((p[0] - raie(p)) / 12) ** 2) * lisse(1640, 1655, p[1]))), tors=x['tors'] + y['tors'], ph=x['ph'], lever=x['lever'] + y['lever'])
    axes = {}; SORTIE = []
    dessous = g.random(len(R)) < .34 + .22 * np.array([float(np.exp(-((p[0] - raie(p)) / 16) ** 2) * lisse(1640, 1655, p[1])) for p in R])
    for r, p in enumerate(R):
        i = int(kA.query(p)[1]); d, j = ka.query(p); j = int(j); sous = dessous[r]; ct = cote_(a[j]); cl = calme(p); fact = (.50 if sous else 1. + (g.uniform(.76, 1.10) - 1.) * (.45 + .55 * cl) + .04); lg = longueur(p) * (.72 if sous else 1.) * g.uniform(.82, 1.16) * (1 + .12 * gA[i, 1])
        if p[1] < 1548 and p[2] > 12: continue   # devant l'oreille : seulement les cheveux courts de jeu.py
        k = reglage(i, j, p, fact); k['dev'] += g.normal(0, .07); L, N_ = pousse(p, ct, lg=lg, **k)
        if (j, sous) not in axes: axes[j, sous] = pousse(a[j], ct, lg=longueur(a[j]) * (.72 if sous else 1.), **reglage(i, j, a[j], .5 if sous else .95))[0]
        u = np.linspace(0, 1, len(L))[:, None]; L = L + (axes[j, sous] - L) * lisse(.10, 1., u) * (.78 - .18 * cl)
        # au bord du visage, la mèche s'arrête là où la photo montre la peau
        dedans_ = [cuir(C, *C.pres(q)[:2]) for q in L]; bad = [x for x, v in enumerate(dedans_) if not v and x > 1]
        if bad:
            f = (bad[0] - .5) / (len(L) - 1) * g.uniform(.9, 1.4)
            if f < .22 or f < .5 and p[1] < 1590: continue
            L = souple(L, 40)[:max(8, int(40 * min(f, 1)))]
        SORTIE.append([lisser_ligne(souple(L, 12), 2), N_, g.uniform(3.6, 6.4) * (1.3 if sous else 1.), 0 if sous else 1, i * 100 + j % 7, float(k['H'])])
    for num, (p, h, l, nb) in enumerate(TOUFFES):
        L0 = souple([C.rayon(u, v, a_) for (u, v), a_ in zip(p, h)], 12); courbure = g.normal(0, 5.)
        for b in range(nb):
            N_ = np.array([C.pres(q)[1] for q in L0]); droit = L0[-1, 1] - L0[0, 1] > 12
            if droit: N_ = np.tile([g.normal(0, .55), .15, 1.], (12, 1)); N_ /= np.linalg.norm(N_, axis=1, keepdims=True)
            T_ = np.gradient(L0, axis=0); T_ /= np.linalg.norm(T_, axis=1, keepdims=True); S = np.cross(T_, N_); S /= np.maximum(np.linalg.norm(S, axis=1, keepdims=True), 1e-6); u = np.linspace(0, 1, 12)[:, None]; e = g.normal(0, 1.05 if droit else .62) * l; z = np.array([0, 0, -1.]) * g.gamma(1.6, 8.) * (1 if L0[-1, 1] > 1640 else .25)
            pli = g.normal(0, 5.) + courbure; L = L0 + S * pli * u ** 2.2 * droit - np.array([0, 1., 0]) * abs(pli) * .5 * u ** 2.5 * droit + S * e * (1 - .62 * u) + z * (1 - .55 * u) + S * (g.normal(0, 5.5 if droit else 4.) + .5 * e) * u ** 1.7 + np.array([0, 0, g.normal(0, 9.) * droit]) * u ** 1.5 + N_ * g.normal(0, 2.2) * u ** 1.4 + S * 1.8 * np.sin(g.uniform(0, 6.28) + u * 3.2) * u; pied = C.pres(L[0])[0]; L = L + (pied - L[0]) * (1 - u) ** 1.6; L = souple(L, 30)[:int(30 * (.52 + .5 * g.beta(2, 1.6)))]
            if not cuir(C, *C.pres(L[0])[:2]): continue
            SORTIE.append([souple(L, 12), N_, g.uniform(3., 5.4) * (1. if L0[-1, 0] < 60 else .6), 2, 90000 + num, 1.15])
    return SORTIE


if __name__ == '__main__':
    import time
    P = preparer(); X = np.load(ranger('tete_finale.npz'))['X']; C = Crane(X, P); t = time.time(); S = planter(C, X); print('rubans', len(S), round(time.time() - t, 1), 's')
