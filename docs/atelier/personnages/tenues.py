"""Étoffes, coiffures et accessoires communs. Chaque fonction ajoute ses pièces à une Personne."""
import numpy as np
from atelier import adoucir, bruit, couper, creux, lisse, normales, pli, trancher
from scipy.ndimage import minimum_filter1d
from scipy.spatial import cKDTree

COTON = np.array([.84, .79, .69]); ECRU = np.array([.76, .69, .56]); INDIGO = np.array([.17, .20, .31]); CUIR = np.array([.36, .22, .14]); BOIS = np.array([.38, .25, .15]); FER = np.array([.42, .41, .40]); NOIR = np.array([.105, .085, .080])


def partie(p, *mots, sauf=()):
    """Sommets et triangles du corps tenus par ces os."""
    ok = np.array([any(k.startswith(m) for m in mots) and not any(k.startswith(m) for m in sauf) for k in p.sq.noms]); q = (ok[p.os] * p.w).sum(1) > .5; q[13380:] = False
    F = p.F[q[p.F].all(1)]; g, r = np.unique(F, return_inverse=True); return p.V[g], r.reshape(-1, 3)


def sommets(p, *mots):
    ok = np.array([any(k.startswith(m) for m in mots) for k in p.sq.noms]); return (ok[p.os] * p.w).sum(1) > .5


def etoffe(P, F, h, teinte, sale=None, graine=0, usure=.05):
    """Couleur d'une étoffe : claire sur les crêtes, sombre dans les creux, un peu inégale."""
    c = teinte * (.80 + .22 * np.clip(h * .5 + .5, 0, 1) - .26 * np.clip(creux(P, F, 2), 0, 1) + usure * bruit(P, 17, graine) + .03 * bruit(P, 70, graine + 1))[:, None]
    if sale is not None: s = np.clip(sale + .15 * bruit(P, 14, graine + 2), 0, 1)[:, None]; c = c * (1 - s) + np.array([.50, .39, .28]) * s
    return c


def nappe(G):
    a, c = G.shape[:2]; i, j = np.meshgrid(np.arange(a - 1), np.arange(c - 1), indexing='ij'); p = (i * c + j).ravel(); q = p + c
    return G.reshape(-1, 3), np.concatenate([np.stack([p, q, p + 1], 1), np.stack([p + 1, q, q + 1], 1)])


def tube(pts, rayon, seg=8, ferme=False, aplati=1., haut=(0, 1, 0)):
    """Boudin le long d'une ligne. `rayon` peut varier ; `aplati` écrase la section."""
    P = np.asarray(pts, float); n = len(P); r = np.broadcast_to(rayon, n)
    d = (np.roll(P, -1, 0) - np.roll(P, 1, 0)) if ferme else np.gradient(P, axis=0); d /= np.maximum(np.linalg.norm(d, axis=1), 1e-9)[:, None]
    u = np.cross(d, haut); u /= np.maximum(np.linalg.norm(u, axis=1), 1e-6)[:, None]; v = np.cross(u, d); a = np.linspace(0, 2 * np.pi, seg + 1)
    G = P[:, None] + r[:, None, None] * (np.cos(a)[None, :, None] * u[:, None] + aplati * np.sin(a)[None, :, None] * v[:, None])
    if ferme: G = np.concatenate([G, G[:1]])
    return nappe(G)


def dehors(V, F, centre=None):
    """Oriente une pièce fermée vers l'extérieur."""
    c = V.mean(0) if centre is None else centre; f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    return F if (f * (V[F].mean(1) - c)).sum() > 0 else F[:, ::-1]


def rayon_polaire(Q, an):
    """Contour convexe d'une tranche du corps, vu de l'axe : une étoffe tendue autour des deux jambes."""
    t = np.linspace(-np.pi, np.pi, 181)[:-1]; h = (Q @ np.stack([np.sin(t), np.cos(t)])).max(0); c = np.cos(an[:, None] - t[None]); return np.where(c > .05, h / np.maximum(c, .05), 9).min(1)


def jupe(p, haut=.985, bas=.27, teinte=COTON, evase=.045, nom='Etoffe', bandes=(), pan=.55, plis=1., graine=1, carreaux=None, ecart=.010, nu=220, nv=74, croise=True):
    """Étoffe nouée à la taille, un pan croisé devant. Elle tombe droit depuis les hanches."""
    V = p.V[:13380][sommets(p, 'pelvis', 'spine_01', 'spine_02', 'thigh', 'calf')[:13380]]; an = np.linspace(-np.pi, np.pi, nu + 1); Y = np.linspace(haut, bas, nv); R = []
    for y in Y: q = np.abs(V[:, 1] - y) < .022; R.append(rayon_polaire(V[q][:, [0, 2]] - [0, .012], an) + ecart)
    for i in range(1, nv): R[i] = np.maximum(R[i], R[i - 1] - .10 * (Y[i - 1] - Y[i]))
    R = np.array(R)
    for _ in range(6): R[:, :-1] = .25 * np.roll(R[:, :-1], 1, 1) + .5 * R[:, :-1] + .25 * np.roll(R[:, :-1], -1, 1); R[:, -1] = R[:, 0]; R[1:-1] = .25 * R[:-2] + .5 * R[1:-1] + .25 * R[2:]
    AN, YY = np.meshgrid(an, Y); t = lisse(haut, bas, YY); r = np.random.default_rng(graine); B = lambda f, g: bruit(np.stack([np.sin(AN), YY * 1.3, np.cos(AN)], -1).reshape(-1, 3), f, g).reshape(AN.shape)
    x = AN * 7 + 1.5 * B(2.2, graine) * (1 - .3 * t); h = .60 * pli(x) + .40 * pli(AN * 15 + 1.8 * B(3, graine + 4)); devant = np.exp(-(AN / 1.0) ** 2)
    d = plis * h * (.0020 + .0125 * t) * (.70 + .5 * devant) + evase * t ** 1.3 * (1 + .35 * np.cos(2 * AN)); e = np.angle(np.exp(1j * (AN - pan - .10 * np.sin(4 * YY))))
    if croise: d += .0075 * lisse(-.016, .016, e) * lisse(1.5, .5, e)
    R = R + d; YY = YY + (.010 * np.sin(3 * AN + 1) - .012 * lisse(-.016, .016, e) * lisse(1.5, .5, e)) * t; y = YY - bas
    G = np.stack([R * np.sin(AN), YY, .012 + R * np.cos(AN)], -1); G = np.concatenate([G, (G[-1] * [.97, 1, .97] + [0, .006, 0])[None]]); h, e, y, AN = (np.concatenate([z, z[-1:]]).ravel() for z in (h, e, y, AN)); P, F = nappe(G); F = F[:, ::-1]
    c = etoffe(P, F, h, teinte, .30 * lisse(.22, 0, y) ** 1.5, graine); 
    if croise: c *= (1 - .34 * np.exp(-((e + .012) / .012) ** 2) * lisse(.0, .05, haut - P[:, 1]))[:, None]
    if carreaux is not None:   # futa tissée : quadrillage sombre sur fond clair
        q = AN * .19; g = np.maximum(lisse(.0045, .0025, np.abs((q / .030) % 1 - .5) * .030), lisse(.0045, .0025, np.abs((y / .030) % 1 - .5) * .030)); c = c * (1 - .6 * g[:, None]) + np.asarray(carreaux) * .6 * g[:, None]
    for y0, l, q in bandes: w = (lisse(l / 2 + .003, l / 2 - .003, np.abs(y - y0)))[:, None]; c = c * (1 - w) + np.asarray(q) * (.85 + .2 * h)[:, None] * w
    p.poser(nom, P, F, c); return P, F


def ceinture(p, P, y=.985, rayon=.013, teinte=ECRU, tours=2, nom='Etoffe', graine=5, torsade=True):
    """Bourrelet de l'étoffe roulée à la taille."""
    k = np.abs(P[:, 1] - y) < .03; an = np.arctan2(P[k, 0], P[k, 2] - .012); r = np.hypot(P[k, 0], P[k, 2] - .012); a = np.linspace(-np.pi, np.pi, 97)[:-1]
    R = np.array([np.median(np.sort(r[np.abs(np.angle(np.exp(1j * (an - q)))) < .12])[-6:]) for q in a])
    for _ in range(4): R = .25 * np.roll(R, 1) + .5 * R + .25 * np.roll(R, -1)
    for i in range(tours):
        rr = rayon * (1 + .14 * np.sin(5 * a + i) + .10 * np.sin(11 * a + 2 * i)); h = y + (i - (tours - 1) / 2) * rayon * 1.25 + .004 * np.sin(2 * a + 1.7 * i)
        V, F = tube(np.stack([(R + rayon * .25) * np.sin(a), h, .012 + (R + rayon * .25) * np.cos(a)], 1), rr, 10, True); F = dehors_axe(V, F, p)
        th = np.tile(np.linspace(0, 2 * np.pi, 11), 97); q = pli(np.repeat(np.append(a, a[0]), 11) * 24 + th * 1.5) if torsade else 0 * th
        p.poser(nom, V, F, etoffe(V, F, q, teinte, None, graine + i))


def dehors_axe(V, F, p):
    f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); c = V[F].mean(1); k = c[:, 1] > np.median(V[:, 1]); return F if f[k][:, 1].sum() > 0 else F[:, ::-1]


def drap(p, teinte=COTON, raies=(), haut=(.055, 1.418), pente=1.12, tombe=.30, bas=.93, nom='Etoffe', graine=11, plis=1., cote=1, epaules=False, arriere=.0):
    """Grand drap jeté sur l'épaule gauche : il barre la poitrine, couvre le bras et retombe sous l'avant-bras.
    epaules=True : châle posé sur les deux épaules."""
    s_ = 'l' if cote > 0 else 'r'; pas = .009; tronc = sommets(p, 'spine', 'clavicle', 'pelvis', 'neck_01', 'thigh', *(('upperarm',) if epaules else ('upperarm_' + s_,))); bras = sommets(p, 'upperarm_' + s_, 'lowerarm_' + s_) if not epaules else sommets(p, 'upperarm')
    ch = p.champ(tronc | bras, pas); cb = p.champ(bras, pas)
    k = max(1, int(tombe / pas)); ext = minimum_filter1d(cb.d, k, axis=1, origin=-(k // 2) if k % 2 else -(k // 2)); ch.d = np.minimum(ch.d, ext + .004)
    f = ch.tendre(.075, .013, 1.4); P, F = ch.surface(f); P = adoucir(P, F, 5)
    x, y = cote * P[:, 0], P[:, 1]; ligne = haut[1] + pente * (x - haut[0])
    if epaules: ligne = np.full(len(P), 9.)
    s = ligne - y + .010 * np.sin(9 * x + 2 * P[:, 2] * 8)
    # Bas : rentré dans la taille à droite, libre et en pointe à gauche.
    libre = lisse(.10, .20, x); yb = bas * (1 - libre) + (bas - tombe) * libre + .03 * np.sin(14 * P[:, 2] + 2) * libre
    P, F, s, yb = couper(P, F, s, s, yb); x = cote * P[:, 0]; P, F, s, yb = couper(P, F, P[:, 1] - yb, s, yb); P, F, s, yb = couper(P, F, 1.47 - P[:, 1] - 0 * s, s, yb)
    x = cote * P[:, 0]; N = normales(P, F); epaule = np.array([.150, 1.375]); a = np.arctan2(P[:, 1] - epaule[1], x - epaule[0]); r = np.hypot(P[:, 1] - epaule[1], x - epaule[0]); face = np.sign(P[:, 2] - .01)
    q = a * 13 + .9 * bruit(P, 6, graine) + .8 * face; h1 = .65 * pli(q) + .35 * pli(q * 1.9 + 1.1 * bruit(P, 9, graine + 1)); v = P[:, 2] * 62 + 26 * x + 1.2 * bruit(P, 6, graine + 2); h2 = .7 * pli(v) + .3 * pli(v * 2.1)
    m = lisse(.13, .20, x) * lisse(1.30, 1.18, P[:, 1]); h = h1 * (1 - m) + h2 * m; amp = (.0035 + .0065 * lisse(.03, .22, r)) * plis
    b = lisse(.030, 0, s); P = P + N * (h * amp * (1 - .6 * b) + .004 * np.exp(-((s - .013) / .007) ** 2) - .008 * b * (s < .012))[:, None]
    c = etoffe(P, F, h, teinte, .20 * lisse(.10, 0, P[:, 1] - yb), graine)
    if raies:
        niv = [s0 + k * l / 2 for s0, l, t in raies for k in (-1, 1)]; P, F, bande, s, h, yb, c = trancher(P, F, s, niv, h, yb, c)
        for s0, l, t in raies: w = bande == sorted(niv).index(s0 - l / 2) + 1; c[w] = np.asarray(t) * (.82 + .2 * h[w])[:, None]
    c *= (1 - .22 * np.exp(-(s / .004) ** 2) - .15 * np.exp(-((P[:, 1] - yb) / .005) ** 2))[:, None]
    p.poser(nom, P, F, c); return P, F


# --- Cheveux -----------------------------------------------------------------------------------------

def crane(p):
    """Rayon de la tête posée autour de son centre, dans toutes les directions."""
    q = sommets(p, 'head') & (np.arange(len(p.V)) < 13380) & ~p.zones['ears']; M = p.sq.M[p.sq.id['head']]; return p.repos[q], np.array([0, 1.578, .046]), M


def cheveux(p, epais=(.030, .024), front=1.617, teinte=None, reflet=None, gris=0., boucle=.010, relief=.0060, meches=560, rang=(150, 78), graine=3, nuque=1.492, oreille=1.574, creux_front=.010):
    """Calotte de cheveux crépus : la forme générale, des boucles serrées en relief, puis des mèches libres au bord."""
    m_ = p.modele is not None; teinte = teinte or ((.175, .125, .098) if m_ else NOIR); reflet = reflet or ((.42, .31, .24) if m_ else (.34, .27, .24))   # noir pur : une découpe ; brun sombre : un volume
    R, c, M = crane(p); D = R - c; rr = np.linalg.norm(D, axis=1); A = cKDTree(D / rr[:, None]); nu, nv = rang; th = np.linspace(0, 2 * np.pi, nu + 1); ph = np.linspace(.0, 2.45, nv)
    PH, TH = np.meshgrid(ph, th, indexing='ij'); U = np.stack([np.sin(PH) * np.sin(TH), np.cos(PH), np.sin(PH) * np.cos(TH)], -1).reshape(-1, 3)
    d, i = A.query(U, k=5); w = 1 / (d + .02) ** 2; rayon = (rr[i] * w).sum(1) / w.sum(1); S = c + U * rayon[:, None]
    al = np.abs(np.arctan2(S[:, 0], S[:, 2] - .040))   # 0 devant, pi derrière
    H = np.interp(al, [0, .45, .80, 1.05, 1.28, 1.42, 1.60, 1.85, 2.05, 2.5, np.pi], [front, front + .002, front - creux_front * .3, front - .020, 1.560, 1.548, oreille, oreille - .004, 1.535, nuque + .010, nuque])
    H0 = H; H = H + .0025 * np.sin(23 * al) + .003 * bruit(S, 160, graine); large = .020 + .018 * lisse(1.3, .9, al); k = lisse(0, .012, S[:, 1] - H) * lisse(-.012, large, S[:, 1] - H0)
    haut = lisse(1.56, 1.65, S[:, 1]); e = (epais[1] * (1 - haut) + epais[0] * haut) * k ** .75
    # Boucles : cellules de tailles inégales, chacune bombée.
    g = np.random.default_rng(graine); base = S + U * e[:, None] * .7; n = int(4 * np.pi * .11 ** 2 / boucle ** 2 * .9); Q = g.normal(size=(n, 3)); Q[:, 1] = np.abs(Q[:, 1]) * 1.1 - .45; Q = c + Q / np.linalg.norm(Q, axis=1)[:, None] * (.098 + g.uniform(0, .01, n))[:, None]
    dq, iq = cKDTree(Q).query(base + .0022 * np.stack([bruit(S, 300, 7), bruit(S, 300, 8), bruit(S, 300, 9)], 1), k=2); f1, f2 = dq.T; b = np.clip((f2 - f1) / boucle * 1.1, 0, 1) ** .7; spire = .5 + .5 * np.sin(f1 / boucle * 11 + iq[:, 0])
    P = S + U * ((-.0035 * (1 - k)) + e * (.80 + .12 * bruit(S, 34, graine + 1)) + relief * k ** .4 * (b - .45) * (1 + .5 * g.normal(size=n)[iq[:, 0]] * .5) + .0011 * k * b * spire)[:, None]
    t = (.42 + .95 * b * (.65 + .35 * spire)) * (.85 + .3 * g.random(n)[iq[:, 0]]); C = np.asarray(teinte) * t[:, None] + np.asarray(reflet) * (.34 * (b ** 3) * spire * lisse(-.2, .9, U[:, 1]))[:, None]
    if gris: q = gris * lisse(1.62, 1.56, S[:, 1]) * lisse(.6, 1.2, al); q = np.clip(q * (.5 + g.random(n)[iq[:, 0]]), 0, .9)[:, None]; C = C * (1 - q) + np.array([.55, .53, .50]) * (t * .8)[:, None] * q
    F = nappe(P.reshape(nv, nu + 1, 3))[1]; F = F[k[F].max(1) > .02]; p.poser('Cheveux', P @ M[:3, :3].T + M[:3, 3], dehors(P, F, c), C, rigide='head')
    # Mèches libres en ressort : elles cassent le contour.
    q = np.flatnonzero((k > .12) & (g.random(len(k)) < 1)); q = g.choice(q, min(meches, len(q)), replace=False); VV, FF, CC, n0 = [], [], [], 0
    for j in q:
        o = P[j] - U[j] * .003; e1 = np.cross(U[j], g.normal(size=3)); e1 /= np.linalg.norm(e1); e2 = np.cross(U[j], e1); r = g.uniform(.28, .52) * boucle; L = g.uniform(.6, 1.5) * boucle; tt = np.linspace(0, 1, 6); w = tt * g.uniform(4.5, 8.5)
        L_ = o + np.outer(tt, U[j]) * L + r * (np.outer(np.cos(w) - 1, e1) + np.outer(np.sin(w), e2)); V_, F_ = tube(L_, .0013 * (1 - .75 * tt), 3, haut=e1); VV.append(V_); FF.append(F_ + n0); n0 += len(V_)
        CC.append(np.tile(C[j] * .7 + np.asarray(teinte) * .45, (len(V_), 1)) * np.repeat(.7 + .7 * tt, 4)[:, None])
    P = np.concatenate(VV); p.poser('Cheveux', P @ M[:3, :3].T + M[:3, 3], np.concatenate(FF), np.concatenate(CC), rigide='head')


def barbe(p, zone, n=500, long=.010, teinte=None, gris=0., epais=.0009, graine=9, frise=.5, fond=.55):
    """Poils courts plantés dans la peau, là où `zone(x, y, z)` dépasse un tirage au sort."""
    teinte = teinte or (p.modele or {}).get('poil', NOIR)
    q = sommets(p, 'head', 'neck_01') & (np.arange(len(p.V)) < 13380) & ~p.zones['lips']; R = p.repos; N = normales(R, p.F); F = p.F[q[p.F].all(1)]; F = F[N[F].mean(1)[:, 2] > -.35]; g = np.random.default_rng(graine)
    a, b, c = R[F[:, 0]], R[F[:, 1]], R[F[:, 2]]; air = np.linalg.norm(np.cross(b - a, c - a), axis=1); m = (a + b + c) / 3; w = air * zone(m[:, 0], m[:, 1], m[:, 2]); i = g.choice(len(F), n, p=w / w.sum()); u = g.dirichlet([1, 1, 1], n)
    if p.modele is not None and fond:   # la peau prend le ton du poil sous la barbe : on ne voit plus de vides entre les poils
        a = np.clip(zone(R[:, 0], R[:, 1], R[:, 2]), 0, 1) * q * fond; t = (np.array([.40, .385, .365]) * gris + np.asarray(teinte) * (1 - gris))
        for n_, V_, F_, C_, *_ in p.pieces:
            if n_ == 'Peau': C_[:] = C_ * (1 - a[:, None]) + t * a[:, None]
    P = (R[F[i]] * u[..., None]).sum(1); D = (N[F[i]] * u[..., None]).sum(1); M = p.sq.M[p.sq.id['head']]; VV, FF, CC, n0 = [], [], [], 0
    vieux = lisse(.55, .85, gris)   # barbe presque blanche : ses poils sombres sont gris, sinon elle fourmille de points noirs à deux mètres
    for k in range(n):
        d = D[k] * .75 + np.array([0, -.75, .10]) + g.normal(size=3) * .28; d /= np.linalg.norm(d); l = long * g.uniform(.6, 1.25); t = np.linspace(0, 1, 3 if long < .005 else 4 if long < .012 else 5); e = g.normal(size=3); e -= (e @ d) * d; e /= np.linalg.norm(e)
        L = P[k] - D[k] * .0008 + np.outer(t, d) * l + np.outer(np.sin(t * g.uniform(2, 5)) * l * .28 * frise, e); V_, F_ = tube(L, epais * (1 - .8 * t ** 1.5), 3, haut=e); VV.append(V_); FF.append(F_ + n0); n0 += len(V_)
        blanc = g.random() < gris; q = np.array([.62, .60, .57]) if blanc else np.asarray(teinte) * 1.25 * (1 - vieux) + np.array([.36, .34, .32]) * vieux; CC.append(np.tile(q * g.uniform(.7 + .15 * vieux, 1.25 - .10 * vieux), (len(V_), 1)) * np.repeat(.75 + .15 * vieux + (.5 - .3 * vieux) * t, 4)[:, None])
    P = np.concatenate(VV); p.poser('Cheveux', P @ M[:3, :3].T + M[:3, 3], np.concatenate(FF), np.concatenate(CC), rigide='head')


# --- Accessoires -------------------------------------------------------------------------------------

def tour(profil, centre, axe=(0, 1, 0), seg=40):
    """Pièce tournée : profil (rayon, hauteur) autour d'un axe."""
    a = np.asarray(axe, float); a /= np.linalg.norm(a); u = np.cross(a, [.3, .1, 1]); u /= np.linalg.norm(u); v = np.cross(a, u); th = np.linspace(0, 2 * np.pi, seg + 1); G = np.stack([np.asarray(centre) + h * a + r * (np.outer(np.cos(th), u) + np.outer(np.sin(th), v)) for r, h in profil]); return nappe(G)


def sandales(p, teinte=CUIR):
    """Semelle de cuir au contour du pied, deux lanières."""
    for s in 'lr':
        q = sommets(p, 'foot_' + s, 'ball_' + s); X = p.V[q]; X = X[X[:, 1] < .05]; c = X[:, [0, 2]].mean(0); an = np.arctan2(X[:, 0] - c[0], X[:, 2] - c[1]); r = np.hypot(X[:, 0] - c[0], X[:, 2] - c[1]); a = np.linspace(-np.pi, np.pi, 49)[:-1]
        R = np.array([(r[np.abs(np.angle(np.exp(1j * (an - k)))) < .22]).max() for k in a])
        for _ in range(3): R = .25 * np.roll(R, 1) + .5 * R + .25 * np.roll(R, -1)
        R += .005; y0 = X[:, 1].min(); a, R = np.append(a, a[0]), np.append(R, R[0]); G = np.stack([np.stack([c[0] + R * k * np.sin(a), np.full(49, h), c[1] + R * k * np.cos(a)], 1) for k, h in [(0, y0 + .003), (.97, y0 + .003), (1, y0 + .001), (1, y0 - .010), (.98, y0 - .012), (0, y0 - .012)]])
        V, F = nappe(G); F = dehors(V, F); C = np.repeat([1.15, 1.05, .8, .55, .45, .4], 49)[:, None] * teinte * (1 + .1 * bruit(V, 60, 4))[:, None]; p.poser('Cuir', V, F, C, rigide='foot_' + s)
        Y = p.V[q]
        for z, l in ((.62, .009), (.36, .007)):   # lanières posées sur le dessus du pied
            zz = Y[:, 2].min() + z * np.ptp(Y[:, 2]); k = np.abs(Y[:, 2] - zz) < .012; B = Y[k]; cx = B[:, 0].mean(); t = np.linspace(0, np.pi, 13); L = np.stack([cx + np.cos(t) * (np.ptp(B[:, 0]) / 2 + .003), y0 + np.sin(t) ** .7 * (B[:, 1].max() - y0 + .003), np.full(13, zz) - .012 * np.sin(t)], 1)
            V, F = tube(L, l, 6, aplati=.25, haut=(0, 0, 1)); p.poser('Cuir', V, dehors(V, F, np.array([cx, y0, zz])), teinte * 1.05 * (1 + .1 * bruit(V, 90, 6))[:, None], rigide='foot_' + s)


def tunique(p, teinte, galon=None, boutons=(.55, .42, .25), sangle=None, plis=.8, source=None):
    """Tunique de l'humain générique de Codex, reteinte : ses plis sont les siens, l'étoffe change."""
    sq = p.sq; J = sq.J; n = next(n for n in J['nodes'] if n['name'] == 'Tunique'); q = J['meshes'][n['mesh']]['primitives'][0]; A = q['attributes']; V = sq.acc(A['POSITION']).astype(float); F = sq.acc(q['indices']).reshape(-1, 3).astype(int)
    K = np.clip(sq.acc(A['COLOR_0'])[:, :3].astype(float), 0, 1) ** (1 / 2.2); o = sq.acc(A['JOINTS_0']).astype(int); w = sq.acc(A['WEIGHTS_0']).astype(float); P = sq.poser(V, o, w); R, G, B = K.T; L = K @ [.3, .59, .11]
    chaud = R > B * 1.15; ceint = chaud & (V[:, 1] < 1.02) & (V[:, 1] > .84) & (np.abs(V[:, 0]) < .30) & (R > G * 1.5); or_ = chaud & ~ceint; fonce = ~chaud & (L < .42) & (B > R * 1.3)
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    _, lot = np.unique(np.round(V * 1e5), axis=0, return_inverse=True); lot = lot.ravel(); m = lot.max() + 1; c0 = coo_matrix((np.ones(len(F) * 2), (np.r_[lot[F[:, 0]], lot[F[:, 1]]], np.r_[lot[F[:, 1]], lot[F[:, 2]]])), (m, m)); comp = connected_components(c0, False)[1][lot]
    if sangle is None:   # ceinture retirée si elle est une pièce à part
        ote = np.zeros(len(V), bool)
        for c in np.unique(comp[ceint]):
            s = comp == c
            if ceint[s].mean() > .55: ote |= s
        F = F[~ote[F].any(1)]
    ref = np.median(L[~chaud & ~fonce]); h = np.clip((L / ref - 1) * 2.2, -1, 1); C = etoffe(P, F, h * plis, np.asarray(teinte), .25 * lisse(.82, .71, V[:, 1]), 7)
    if galon is not None: C[fonce | or_] = np.asarray(galon) * (.8 + .3 * np.clip(L[fonce | or_] / .5, 0, 1))[:, None]
    petit = np.array([np.ptp(V[comp == c], axis=0).max() < .02 for c in range(comp.max() + 1)])[comp] if comp.max() < 400 else np.zeros(len(V), bool); C[petit] = np.asarray(boutons) * (.7 + .5 * L[petit])[:, None]
    if sangle is not None: C[ceint] = np.asarray(sangle) * (.7 + .5 * L[ceint] / max(np.median(L[ceint]), .1))[:, None]
    p.poser('Tunique', P, F, C, (o, w)); return P, F


def robe_assise(p, teinte, haut=.66, bas=.11, large=.11, nom='Etoffe', graine=91, plis=1.):
    """Bas d'une longue robe, assis : l'étoffe se tend d'un genou à l'autre puis tombe jusqu'aux chevilles."""
    ch = p.champ(sommets(p, 'pelvis', 'spine_01', 'thigh', 'calf', 'foot')); A = lambda k: p.sq.G[p.sq.id[k]][:3, 3]; a, b = np.meshgrid(np.linspace(0, 1, 26), np.linspace(-.05, 1.25, 60)); a, b = a.ravel()[:, None], b.ravel()[:, None]
    voile = (A('calf_l') * (1 - a) + A('calf_r') * a) * (1 - b) + (A('foot_l') * (1 - a) + A('foot_r') * a) * b   # entre les deux jambes : l'étoffe ne s'y ouvre pas
    ch.d = np.minimum(ch.d, (cKDTree(voile).query(ch.G, workers=-1)[0] - .015).reshape(ch.n)); P, F = ch.surface(ch.tendre(large, .022, 1.7)); P = adoucir(P, F, 8)
    P, F = couper(P, F, P[:, 1] - bas - .012 * np.sin(P[:, 0] * 31 + 1)); P, F = couper(P, F, haut - P[:, 1]); N = normales(P, F)
    tombe = lisse(.50, .36, P[:, 1]); x = P[:, 0] * 48 + 1.7 * bruit(P, 4, graine) + 5 * P[:, 2] * (1 - tombe); h = .65 * pli(x) + .35 * pli(x * 2.1 + 1.3 * bruit(P, 7, graine + 1))
    P = P + N * (plis * h * (.0035 + .0085 * tombe))[:, None]; c = etoffe(P, F, h, np.asarray(teinte), None, graine); c *= (1 - .25 * np.exp(-((P[:, 1] - bas) / .012) ** 2))[:, None]
    p.poser(nom, P, F, c, rigide='pelvis'); return P, F


def encolure(p, dy, chemise, or_, ouverture=.036, bas=1.02):
    """Tunique ouverte en pointe sur une chemise claire, bordée de deux galons. `dy` : de combien le buste est descendu."""
    i = next(k for k, q in enumerate(p.pieces) if q[0] == 'Tunique'); nom, V, F, C = p.pieces.pop(i)[:4]; N = normales(V, F); y = V[:, 1] + dy
    s = np.abs(V[:, 0]) - ouverture * lisse(bas - .02, 1.40, y) - .004 + .2 * lisse(bas, bas - .02, y) + .3 * lisse(.03, -.03, V[:, 2])
    niv = [0, .010, .0135, .018]; V, F, b, s, C = trancher(V, F, s, niv, C); L = (C @ [.3, .59, .11])[:, None]; L = L / np.median(L)
    sombre = .55 * np.asarray(or_) + .45 * np.median(C[b == 4], axis=0)   # entre les deux galons : un creux, pas la nuit, sinon ils deviennent des pointillés à deux mètres
    for k, q in ((0, chemise), (1, or_), (2, sombre), (3, or_)): w = b == k; C[w] = np.asarray(q) * (.35 + .65 * np.clip(L[w], .5, 1.3))
    p.poser(nom, V, F, C, rigide='spine_03')


def pan_de_turban(p, points, teinte=COTON, large=.042, graine=6):
    """Bout du turban qui retombe devant l'épaule."""
    Q = np.array(points, float); t = np.linspace(0, len(Q) - 1, 26); from_ = np.arange(len(Q)); from scipy.interpolate import CubicSpline
    L = CubicSpline(from_, Q)(t); u = np.linspace(0, 1, 26); V, F = tube(L, large * (.45 + .55 * lisse(0, .35, u)) * (1 - .15 * u), 30, aplati=.34, haut=(1, 0, .4)); a = np.tile(np.linspace(0, 2 * np.pi, 31), 26); h = pli(3 * np.cos(a) * 2.6 + .8 * bruit(V, 9, graine)); V = V + normales(V, dehors_axe(V, F, p)) * (.0032 * h)[:, None]
    F = dehors(V, F); p.poser('Coiffe', V, F, etoffe(V, F, h, np.asarray(teinte), None, graine), rigide='spine_03')


def tete_vers_monde(p, P):
    M = p.sq.M[p.sq.id['head']]; return P @ M[:3, :3].T + M[:3, 3]


def turban(p, teinte=COTON, graine=4, rayons=(.101, .090, .116), centre=(0, 1.648, .038), nu=200, nv=84, tours=13):
    """Longue étoffe enroulée : des bandes obliques qui se recouvrent, un bout rentré sur le côté."""
    g = np.random.default_rng(graine); c = np.array(centre); an = np.linspace(-np.pi, np.pi, nu + 1); ph = np.linspace(.02, 2.42, nv); PH, AN = np.meshgrid(ph, an, indexing='ij'); U = np.stack([np.sin(PH) * np.sin(AN), np.cos(PH), np.sin(PH) * np.cos(AN)], -1); S = np.sign(U) * np.abs(U) ** .88 * np.array(rayons)
    d = np.full(AN.shape, -9.); fin = np.zeros(AN.shape); qui = np.zeros(AN.shape, int)
    for i in range(tours):
        s = 1 if i % 2 else -1; inc = np.deg2rad(g.uniform(14, 40)) * s; tour_ = g.uniform(-.5, .5); n = np.array([np.sin(inc) * np.cos(tour_), np.cos(inc), np.sin(inc) * np.sin(tour_) + .20]); n /= np.linalg.norm(n); o = -.062 + .125 * i / (tours - 1); u = (S @ n - o) / g.uniform(.024, .032)
        q = np.where(np.abs(u) < 1, 1 - .9 * u * u, -9) * g.uniform(.8, 1.15); k = q > d; d = np.where(k, q, d); lg = np.arctan2(S[..., 0], S[..., 2]); fin = np.where(k, np.sin(u * 7 + 1.5 * np.sin(lg * 2 + i) + i), fin); qui = np.where(k, i, qui)
    d = np.clip(d, -.2, 1.2); P = S + U * (.0125 * d + .0011 * fin)[..., None]; al = np.abs(AN); bas = np.interp(al, [0, .8, 1.5, 2.2, np.pi], [1.613, 1.600, 1.578, 1.562, 1.556]) - c[1]
    dessous = P[..., 1] < bas; r = np.clip((bas - P[..., 1]) / .03, 0, 1); P[..., 1] = np.where(dessous, bas + .3 * (P[..., 1] - bas) * (1 - r), P[..., 1]); P[..., [0, 2]] *= (1 - .30 * r * dessous)[..., None]
    P = (P + c).reshape(-1, 3); F = nappe(P.reshape(nv, nu + 1, 3))[1]; F = dehors(P, F, c); h = np.clip(d * 1.1 - .35 + .30 * fin, -1, 1).ravel(); C = etoffe(P, F, h, np.asarray(teinte), None, graine) * (.94 + .10 * (np.sin(qui * 2.4) * .5 + .5)).ravel()[:, None] * (1 - .35 * r.ravel())[:, None]
    p.poser('Coiffe', tete_vers_monde(p, P), F, C, rigide='head')
    t = np.linspace(0, 1, 10); L = np.array([.098, 1.640, .050]) + np.stack([.010 * np.sin(t * 3), -.075 * t, -.018 * t], 1); V, F = tube(L, .013 * (1 - .35 * t), 10, aplati=.45, haut=(0, 0, 1)); p.poser('Coiffe', tete_vers_monde(p, V), dehors(V, F), etoffe(V, F, pli(V[:, 2] * 900), np.asarray(teinte), None, 8), rigide='head')


def bandeau(p, teinte=(.62, .20, .15), bas=1.594, tours=4, pas=.0105, graine=15):
    """Étoffe roulée autour du front, nouée sur le côté droit ; les deux bouts retombent sur l'épaule."""
    R, c, M = crane(p); an = np.linspace(-np.pi, np.pi, 129)[:-1]; Z = R[:, [0, 2]] - [0, .046]
    for i in range(tours):
        y = bas + pas * i; r = rayon_polaire(Z[np.abs(R[:, 1] - y) < .009], an)
        for _ in range(6): r = .25 * np.roll(r, 1) + .5 * r + .25 * np.roll(r, -1)
        h = y + .014 * np.cos(an) + .0035 * np.sin(2 * an + 1.9 * i); rr = .0085 * (1 + .16 * np.sin(4 * an + 2 * i)); L = np.stack([(r + .012) * np.sin(an), h, .046 + (r + .012) * np.cos(an)], 1)
        V, F = tube(L, rr, 10, True, aplati=1.15); q = pli(np.repeat(np.append(an, an[0]), 11) * 11 + np.tile(np.linspace(0, 2 * np.pi, 11), 129) * 1.5 + i); F = dehors_axe(V, F, p); p.poser('Coiffe', tete_vers_monde(p, V), F, etoffe(V, F, q, np.asarray(teinte), None, graine + i), rigide='head')
    for k, (dx, dz, l) in enumerate(((-.006, -.004, .150), (.004, -.022, .115))):
        t = np.linspace(0, 1, 14); L = np.array([-.079 + dx, bas + .012, .012 + dz]) + np.stack([-.013 * np.sin(t * 2.4), -l * t, -.030 * t ** 1.5], 1); V, F = tube(L, .009 + .013 * np.sin(np.clip(t * 1.25, 0, 1) * np.pi * .62), 14, aplati=.35, haut=(1, 0, .3)); q = pli(np.tile(np.linspace(0, 2 * np.pi, 15), 14) * 3 + k)
        p.poser('Coiffe', tete_vers_monde(p, V), dehors(V, F), etoffe(V, F, q, np.asarray(teinte), None, graine + 8 + k), rigide='head')


def bonnet(p, teinte=(.80, .74, .62), brode=(.42, .16, .12), haut=1.672, bas=1.612, nu=120):
    """Calotte brodée, portée droite."""
    R, c, M = crane(p); an = np.linspace(-np.pi, np.pi, nu + 1); Y = np.concatenate([np.linspace(bas, haut - .008, 22), haut - .008 + .008 * np.sin(np.linspace(.2, np.pi / 2, 6))]); G = []; Z = R[:, [0, 2]] - [0, .046]
    base = [rayon_polaire(Z[np.abs(R[:, 1] - (y - .02 * lisse(1.62, 1.66, y))) < .008], an) for y in Y[:8]]; r0 = np.mean(base, 0)
    for _ in range(8): r0[:-1] = .25 * np.roll(r0[:-1], 1) + .5 * r0[:-1] + .25 * np.roll(r0[:-1], -1)
    r0[-1] = r0[0]; av = .010 * np.cos(an)
    for y in Y: t = (y - bas) / (haut - bas); q = lisse(haut - .010, haut, y); r = (r0 + .0055) * (1 - .05 * t - .13 * q); G.append(np.stack([r * np.sin(an), np.full(nu + 1, y) + av * (1 - .3 * t), .046 + r * np.cos(an)], 1))
    e = G[-1].mean(0)
    for f in (.6, .25, 0): G.append(e + (G[-1] - e) * (f if f == 0 else f) + [0, .0015, 0])
    G.insert(0, G[0] * [.96, 1, .96] + [0, .003, 0.0018]); G = np.array(G); V, F = nappe(G); F = dehors(V, F, np.array([0, 1.63, .046])); AN = np.tile(an, len(G)); t = (V[:, 1] - bas - .010 * np.cos(AN) * .85) / (haut - bas)
    z = np.abs(((AN * 11 / np.pi) % 1) - .5) * 2; m = lisse(.10, .04, np.abs(t - (.30 + .25 * z))) + lisse(.05, .02, np.abs(t - .12)) + lisse(.05, .02, np.abs(t - .74)); m = np.clip(m, 0, 1)[:, None]; C = etoffe(V, F, .3 * np.sin(V[:, 1] * 2500), np.asarray(teinte), None, 3) * (1 - .85 * m) + np.asarray(brode) * .85 * m
    p.poser('Coiffe', tete_vers_monde(p, V), F, C, rigide='head')


def pantalon(p, teinte, bas=.15, haut=.95, ample=.022, graine=111):
    """Pantalon droit de drap : chaque jambe a son fourreau, plissé au genou et sur le pied."""
    for i, s_ in enumerate('lr'):
        ch = p.champ(sommets(p, 'thigh_' + s_, 'calf_' + s_, 'pelvis')); P, F = ch.surface(ch.tendre(.060, ample, 1.6)); P = adoucir(P, F, 6); P, F = couper(P, F, P[:, 1] - bas - .004 * np.sin(P[:, 0] * 60)); P, F = couper(P, F, haut - P[:, 1]); N = normales(P, F)
        a = np.arctan2(P[:, 0] - (.09 if i == 0 else -.09), P[:, 2]); y = P[:, 1]; genou = np.exp(-((y - .50) / .09) ** 2) + .9 * np.exp(-((y - bas - .03) / .07) ** 2); long_ = pli(a * 5 + 1.2 * bruit(P, 4, graine + i)); casse = pli(y * 75 + 2.2 * np.sin(a) + 1.5 * bruit(P, 6, graine + 3 + i))
        h = long_ * (1 - .6 * np.clip(genou, 0, 1)) + casse * np.clip(genou, 0, 1); P = P + N * (.0042 * h)[:, None]; p.poser('Etoffe', P, F, etoffe(P, F, h, np.asarray(teinte), .35 * lisse(bas + .14, bas, y), graine + i), rigide='calf_' + s_)


def tarbouche(p, teinte=(.56, .085, .075), haut=1.722, bas=1.604):
    """Fez de feutre rouge, un peu penché, gland de soie noire."""
    R, c, M = crane(p); an = np.linspace(-np.pi, np.pi, 97); Z = R[:, [0, 2]] - [0, .046]; r0 = rayon_polaire(Z[np.abs(R[:, 1] - bas - .006) < .010], an) + .0055
    for _ in range(12): r0[:-1] = .25 * np.roll(r0[:-1], 1) + .5 * r0[:-1] + .25 * np.roll(r0[:-1], -1)
    r0[-1] = r0[0]; G = []; av = .012 * np.cos(an)
    for t, k in [(0, .985), (.01, 1.), *[(q, 1 - .17 * q) for q in np.linspace(.04, .965, 18)], (.985, .822), (1., .79), (1.002, .4), (1.002, 0)]: r = r0 * k; G.append(np.stack([r * np.sin(an), bas + (haut - bas) * t + av * (1 - .5 * t), .046 - .006 * t + r * np.cos(an)], 1))
    V, F = nappe(np.array(G)); F = dehors(V, F, np.array([0, 1.66, .046])); p.poser('Coiffe', tete_vers_monde(p, V), F, etoffe(V, F, .25 * bruit(V, 60, 5), np.asarray(teinte), None, 6), rigide='head'); g = np.random.default_rng(4)
    for k in range(26):
        t = np.linspace(0, 1, 8); L = np.array([-.012, haut + .004, .030]) + np.stack([-.085 * lisse(0, .5, t) - .004 * g.random(), .006 * np.sin(t * 3) - .105 * np.clip(t - .42, 0, 1) / .58 * (.9 + .2 * g.random()), -.022 * t + .010 * g.normal() * t], 1); V, F = tube(L, .0016, 4); p.poser('Coiffe', tete_vers_monde(p, V), dehors(V, F), NOIR * (.8 + .5 * g.random()), rigide='head')


def fusil(p, main='r', sol=.012):
    """Fusil Remington tenu crosse au sol contre la jambe : canon, fût de noyer, bagues de laiton."""
    m = p.sq.G[p.sq.id['middle_01_' + main]][:3, 3]; k = p.sq.G[p.sq.id['index_02_' + main]][:3, 3]; c = (m + k) / 2 + p.sq.G[p.sq.id['hand_' + main]][:3, 1] * 0; x, z = c[0] + .012 * (1 if main == 'r' else -1), c[2] + .012
    def piece(nom, pts, r, seg, q, **o): V, F = tube(pts, r, seg, haut=(0, 0, 1), **o); p.poser(nom, V, dehors_ligne(V, F, np.asarray(pts, float)), np.asarray(q) * (1 + .10 * bruit(V * [1, .2, 1], 60, 12))[:, None], rigide='hand_' + main)
    y = np.array([0, .004, .10, .20, .28, .33, .37, .42]); piece('Cuir', np.stack([x + 0 * y, sol + y, z + np.interp(y, [0, .28, .42], [.030, .004, 0])], 1), np.interp(y, [0, .004, .10, .20, .28, .33, .37, .42], [.040, .046, .042, .033, .023, .021, .024, .023]), 14, BOIS * .95, aplati=.48)
    y = np.linspace(.41, 1.12, 12); piece('Cuir', np.stack([x + 0 * y, sol + y, z + 0 * y], 1), np.interp(y, [.41, 1.09, 1.12], [.0185, .0145, .010]), 12, BOIS)
    y = np.linspace(.40, 1.30, 8); piece('Cuir', np.stack([x + 0 * y, sol + y, z + .013 + 0 * y], 1), .0085, 10, FER * .62)
    for h in (.62, .88, 1.09): piece('Cuir', [(x, sol + h, z + .003), (x, sol + h + .016, z + .003)], .0215, 14, (.62, .47, .22))
    piece('Cuir', [(x, sol + .36, z + .012), (x, sol + .45, z + .012)], .021, 10, FER * .55, aplati=.8)


def lance(p, main='r', haut=2.10, pied=.0, fer=True):
    """Lance de l'abban : hampe de bois un peu irrégulière, longue pointe de fer à nervure."""
    G = p.sq.G; k = lambda n: G[p.sq.id[n + '_' + main]][:3, 3]; c = (k('middle_01') + k('middle_03')) / 2; c = (k('index_02') + k('ring_02') + k('hand') * .7 + k('middle_01') * 1.3) / 4; a = np.array([c[0] - .02, pied, c[2] + .06]); d = (c - a) / np.linalg.norm(c - a); L = (haut - .30 - pied) / d[1]; t = np.linspace(0, 1, 40); H = a + np.outer(t * L, d); H += .0025 * np.stack([np.sin(t * 9), 0 * t, np.cos(t * 7)], 1)
    V, F = tube(H, .0115 * (1 - .15 * t) + .0006 * np.sin(t * 60), 10, haut=(0, 0, 1)); q = .5 + .5 * bruit(V * [1, .10, 1], 260, 2); p.poser('Bois', V, dehors_ligne(V, F, H), BOIS * (.62 + .6 * q)[:, None], rigide='hand_' + main)
    if not fer:   # bâton de berger, fourche en haut
        for x in (-1, 1): t = np.linspace(0, 1, 9); L_ = H[-1] - d * .01 + np.outer(t * .11, d) + np.outer(x * .045 * t ** .7, [.8, 0, .6]); V, F = tube(L_, .0095 * (1 - .45 * t), 8, haut=(0, 0, 1)); p.poser('Bois', V, dehors_ligne(V, F, L_), BOIS * .8, rigide='hand_' + main)
        return
    s = H[-1]; t = np.linspace(0, 1, 26); lar = np.interp(t, [0, .10, .22, .30, .48, .75, 1], [.014, .013, .010, .018, .029, .018, .0006]); ep = np.interp(t, [0, .10, .22, .30, 1], [.014, .013, .010, .0065, .0006]); th = np.linspace(0, 2 * np.pi, 9); e1 = np.array([1., 0, 0]); e2 = np.cross(d, e1); A = s - d * .05 + np.outer(t * .35, d); G_ = A[:, None] + lar[:, None, None] * np.cos(th)[None, :, None] * e1 + ep[:, None, None] * np.sin(th)[None, :, None] * e2
    V, F = nappe(G_); q = np.abs(np.cos(np.tile(th, 26))); p.poser('Fer', V, dehors_ligne(V, F, A), FER * (.55 + .75 * q ** 3 + .12 * bruit(V, 120, 3))[:, None], rigide='hand_' + main)
    for y0 in (.052, .040, .028): V, F = tube(np.stack([.0125 * np.cos(th[:-1]) + (s - d * y0)[0], np.full(8, (s - d * y0)[1]), .0125 * np.sin(th[:-1]) + (s - d * y0)[2]], 1), .0035, 6, True); p.poser('Fer', V, F, FER * .7, rigide='hand_' + main)


def dehors_ligne(V, F, L):
    """Oriente une pièce longue vers l'extérieur de sa ligne."""
    m = V[F].mean(1); i = cKDTree(L).query(m)[1]; f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); return F if (f * (m - L[i])).sum() > 0 else F[:, ::-1]


def bouclier(p, centre, axe, r=.185, os='lowerarm_l'):
    """Petit bouclier rond de cuir épais, bosse au milieu, rebord relevé."""
    prof = [(0, .040), (.012, .046), (.030, .044), (.042, .030), (.060, .026), (.10, .024), (.14, .016), (.168, .004), (.178, .002), (r, .008), (r, .001), (.176, -.006), (.14, .006), (.09, .014), (0, .018)]; prof = [(a * r / .185, h) for a, h in prof]; V, F = tour(prof, centre, axe, 56); F = dehors(V, F, np.asarray(centre) + .01 * np.asarray(axe)); a = np.asarray(axe, float) / np.linalg.norm(axe); D = V - centre; h = D @ a; q = D - np.outer(h, a); rr = np.linalg.norm(q, axis=1) / r
    t = np.array([.44, .31, .20]) * (.80 + .22 * np.sin(rr * 40) * (rr > .30) * (rr < .85) + .22 * bruit(V, 38, 5) + .10 * bruit(V, 120, 6))[:, None]; t *= (1 - .35 * np.exp(-((rr - .235) / .03) ** 2) - .30 * np.exp(-((rr - .93) / .02) ** 2))[:, None]; t[h < .0] *= .6; p.poser('Cuir', V, F, t, rigide=os)
    u = np.cross(a, [0, 1, .2]); u /= np.linalg.norm(u); v = np.cross(a, u)
    for k in range(10):
        an = k * 2 * np.pi / 10; c = np.asarray(centre) + r * .72 * (np.cos(an) * u + np.sin(an) * v) + a * .0185; V, F = tour([(0, .005), (.004, .0045), (.0075, .001), (.0075, -.004)], c, a, 8); p.poser('Fer', V, dehors(V, F), np.array([.60, .47, .28]) * (.8 + .3 * (np.arange(len(V)) % 3 == 0))[:, None], rigide=os)


def registre(p, centre, droite, haut, taille=(.175, .235, .040), cuir=(.42, .10, .09), os='hand_l'):
    """Livre de comptes relié : plats de cuir rouge, dos à nerfs, tranche de papier."""
    u = np.asarray(droite, float); u /= np.linalg.norm(u); v = np.asarray(haut, float); v = v - (v @ u) * u; v /= np.linalg.norm(v); n = np.cross(u, v); c = np.asarray(centre, float); a, b, e = np.array(taille) / 2

    def bloc(x0, x1, y0, y1, z0, z1, t, arr=.0015):
        g = [(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]; Q = np.array(g); F = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]); V = (Q[F].reshape(-1, 3)); F = np.arange(36).reshape(-1, 3); W = c + V @ np.stack([u, v, n]); m = V.mean(0); p.poser('Livre', W, dehors(W, F), np.asarray(t) * (1 + .10 * bruit(W, 90, 3))[:, None], rigide=os)
    ep = .0035; bloc(-a, a, -b, b, e - ep, e, cuir); bloc(-a, a, -b, b, -e, -e + ep, cuir)
    bloc(-a + .004, a - .006, -b + .005, b - .005, -e + ep, e - ep, (.80, .73, .58))
    y = np.linspace(-b, b, 48); th = np.linspace(-np.pi / 2, np.pi / 2, 10); nerf = sum(np.exp(-((y - k * b) / .005) ** 2) for k in (-.7, -.25, .25, .7)); G = np.array([[c + u * (-a - (.007 + .0035 * nerf[i]) * np.cos(t)) + v * y[i] + n * e * np.sin(t) for t in th] for i in range(48)]); V, F = nappe(G); p.poser('Livre', V, dehors(V, F, c), np.asarray(cuir) * (.85 + .35 * np.repeat(nerf, 10))[:, None], rigide=os)
    for s in (-.7, -.25, .25, .7): bloc(-a + .012, a - .012, s * b - .0008, s * b + .0008, e, e + .0004, np.array([.62, .45, .22]))
