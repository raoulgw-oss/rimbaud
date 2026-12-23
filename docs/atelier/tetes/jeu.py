"""La tête du jeu, tirée du buste : peau, yeux, poil, et la lumière douce calculée d'avance.

Chaque point garde « ce qu'il voit autour de lui » (16 nombres) : le jeu y pose n'importe quelle lumière, qui passe
derrière le nez, sous les mèches et sous le menton quand la tête tourne. Aucune ombre n'est peinte.
blender-py jeu.py  ->  TRAVAIL/tete_jeu.npz, puis poser.gd en fait la ressource du jeu."""
from chemins import *
from cheveux import *
import cheveux as CH
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
TRI = int(os.environ.get('TRI', '20000')); RAYONS = int(os.environ.get('RAYONS', '640'))
MEL = lambda a, b, t: a + (b - a) * t[:, None]


# ---------- peau
def tache(X, c, r, sym=True):
    s = 0
    for k in ((1, -1) if sym and abs(c[0]) > .01 else (1,)): s = s + np.exp(-(((X - np.array(c) * [k, 1, 1]) / np.array(r)) ** 2).sum(1))
    return np.minimum(s, 1)


def bruit(X, taille, graine, n=12):
    g = np.random.default_rng(graine); h = np.zeros(len(X))
    for _ in range(n): k = g.normal(size=3); k *= 2 * np.pi / taille / np.linalg.norm(k) * g.uniform(.6, 1.6); h += np.sin(X @ k + g.uniform(0, 6.28))
    return h / np.sqrt(n / 2)


def peindre(X, P, C):
    """Teintes de la peau, sans lumière : pâle, un peu rosie par le soleil sur ce qui dépasse."""
    x, y, z = X.T; c = np.tile(np.array([.850, .706, .618]), (len(X), 1)); rho, col = P['rho'], P['col']; r_b, _ = P['bouche']
    rose = lambda t, f: c * (1 + (np.array(f) - 1) * t[:, None])
    c = rose(tache(X, (0, 1600, 140), (60, 32, 50)), (1.03, 1.035, 1.03))                       # front clair
    c = rose(tache(X, (38, 1518, 120), (20, 17, 24)), (1.02, .950, .928))                      # joues
    c = rose(tache(X, (0, 1514, 160), (13, 13, 14)), (1.03, .905, .865))                        # bout du nez
    c = rose(np.clip(ear_(P), 0, 1), (1.02, .925, .895)); c = rose(tache(X, (0, 1444, 148), (17, 12, 14)), (1.02, .95, .925))
    c = rose(tache(X, (30, 1538.5, 131), (13, 3.2, 10)), (.95, .90, .91)); c = rose(tache(X, (17, 1552, 132), (7, 9, 12)), (.92, .87, .87)); c = rose(tache(X, (33, 1541, 131), (15, 5, 10)), (.955, .90, .905))   # creux de l'œil
    c = rose(tache(X, (34, 1561, 134), (17, 5, 12)), (.98, .94, .93))
    for a, b, k in (((21, 1504), (27.5, 1490), .8), ((27.5, 1490), (31, 1479), .55)):
        a, b = np.array(a), np.array(b); xy = np.stack([np.abs(x), y], 1); s = np.clip(((xy - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); d = np.linalg.norm(xy - a - s[:, None] * (b - a), axis=1); c = rose(np.exp(-(d / 2.6) ** 2) * k * (z > 100), (.97, .945, .94))
    # barbe rasée du matin : à peine plus froide
    barbe = np.clip(tache(X, (0, 1488, 152), (22, 6.5, 14)) * .9 + lisse(1486, 1470, y) * lisse(1408, 1424, y) * lisse(35, 60, z) * (.65 + .35 * lisse(8, 40, np.abs(x))), 0, 1) * (1 - np.clip(1.4 - .22 * r_b, 0, 1) * (r_b < 50))
    c = rose(barbe, (.905, .905, .920))
    # lèvres : le rouge s'éteint avant l'ourlet
    l = np.where(r_b < 50, 1 - lisse(4.6, 6.6, r_b), 0); haut = y > 1477.3; l = l * lisse(29, 22, np.abs(x))
    c = MEL(c, np.where(haut[:, None], [.800, .548, .490], [.820, .590, .530]), l * .82); f_ = np.where(r_b < 50, 1 - lisse(.4, 1.7, r_b), 0); c = MEL(c, np.array([.30, .165, .145]), f_ * .85)
    c = MEL(c, np.array([.40, .235, .20]), tache(X, (7.3, 1508.6, 152), (3.2, 2.4, 5)) * .8)
    # paupière du haut : fine et un peu plus sombre ; fond du coin de l'œil : rose
    c = rose(np.where((rho < 50) & (col <= 14), lisse(6.4, 4.8, rho), 0), (.96, .90, .885)); c = MEL(c, np.array([.50, .33, .30]), np.clip(P['cup'] * 2, 0, 1) * (np.abs(x) > 40)); c = MEL(c, np.array([.52, .35, .315]), np.where(rho < 1.25, 1., 0.))
    # bord des paupières : trait des cils en haut, liseré rose en bas
    up = (col <= 14) & (rho < 50); t = np.where(rho < 50, np.exp(-((rho - 1.75) / .85) ** 2), 0)
    c = MEL(c, np.array([.215, .140, .110]), t * up * .62); c = MEL(c, np.array([.56, .375, .335]), t * (~up) * .62); c = MEL(c, np.array([.50, .34, .30]), np.where(up, np.exp(-((rho - 5.05) / .42) ** 2), 0) * (rho < 50) * .10)
    c *= (1 + .010 * bruit(X, 26, 1) + .007 * bruit(X, 9, 2))[:, None] * (1 + np.array([.004, -.006, -.010]) * bruit(X, 15, 3)[:, None])
    # cuir chevelu : la racine des cheveux commence en clair puis devient pleine
    I = np.flatnonzero((y > 1448) & ((z < 95) | (y > 1590)) & P['use']); m = np.zeros(len(X)); m[I] = [cuir(C, X[i], C.n[i]) for i in I]; A = P['A']
    for _ in range(26): m = m + .6 * (A @ m - m)
    P['barbe'] = barbe; m = np.clip(m * 1.25 - .18 + .10 * bruit(X, 4, 8) * (m > .05) * (m < .95), 0, 1); return MEL(np.clip(c, 0, 1), np.array([.150, .110, .084]), m), m


# ---------- maillage léger
def alleger(X, q, garde, n):
    """Réduit la peau en gardant serrés les paupières, les lèvres, les narines et les oreilles."""
    use, inv = np.unique(q, return_inverse=True); me = bpy.data.meshes.new('p'); me.from_pydata((X[use]).tolist(), [], inv.reshape(-1, 4).tolist()); o = bpy.data.objects.new('p', me); bpy.context.scene.collection.objects.link(o)
    t = o.modifiers.new('t', 'TRIANGULATE'); g = o.vertex_groups.new(name='g')
    for k in np.unique(np.round(garde[use], 2)): g.add(np.flatnonzero(np.round(garde[use], 2) == k).tolist(), float(k), 'REPLACE')
    d = o.modifiers.new('d', 'DECIMATE'); d.ratio = n / (2 * len(q)); d.vertex_group = 'g'; d.invert_vertex_group = True; d.vertex_group_factor = 3.
    dg = bpy.context.evaluated_depsgraph_get(); m = o.evaluated_get(dg).to_mesh(); V = np.empty(len(m.vertices) * 3); m.vertices.foreach_get('co', V); m.calc_loop_triangles(); F = np.empty(len(m.loop_triangles) * 3, int); m.loop_triangles.foreach_get('vertices', F); return V.reshape(-1, 3), F.reshape(-1, 3)


def reporter(V, X, q, champs):
    """Valeurs du buste fin au point le plus proche (barycentrique)."""
    T = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); b = BVHTree.FromPolygons(X.tolist(), T.tolist()); R = [np.zeros((len(V),) + c.shape[1:]) for c in champs]
    for i, v in enumerate(V):
        p, _, k, _ = b.find_nearest(Vector(v)); a, b_, c_ = X[T[k]]; M = np.stack([a, b_, c_], 1); w = np.linalg.lstsq(np.vstack([M, np.ones(3) * 100]), np.append(np.array(p), 100), rcond=None)[0]; w = np.clip(w, 0, 1); w /= w.sum()
        for r, c in zip(R, champs): r[i] = w @ c[T[k]]
    return R


# ---------- lumière calculée d'avance
def sphere(n): i = np.arange(n) + .5; y = 1 - 2 * i / n; f = np.pi * (1 + 5 ** .5) * i; r = np.sqrt(1 - y * y); return np.stack([r * np.cos(f), y, r * np.sin(f)], 1)


def harmoniques(d):
    x, y, z = d.T; return np.stack([.282095 + 0 * x, .488603 * y, .488603 * z, .488603 * x, 1.092548 * x * y, 1.092548 * y * z, .315392 * (3 * z * z - 1), 1.092548 * x * z, .546274 * (x * x - y * y),
        .590044 * y * (3 * x * x - y * y), 2.890611 * x * y * z, .457046 * y * (5 * z * z - 1), .373176 * z * (5 * z * z - 3), .457046 * x * (5 * z * z - 1), 1.445306 * z * (x * x - y * y), .590044 * x * (x * x - 3 * y * y)], 1)


def transfert(V, Nn, occ, eps=.35, dos=0.):
    """T = ce que le point reçoit de chaque harmonique, cosinus et masquage compris. dos : part de lumière qui traverse (cheveux)."""
    D_ = sphere(RAYONS); H = harmoniques(D_); s = rtcs.EmbreeScene(); TriangleMesh(s, occ.astype('f4')); T = np.zeros((len(V), 16)); O = (V + Nn * eps).astype('f4')
    for k, d in enumerate(D_):
        c = Nn @ d; c = np.maximum(c, 0) * (1 - dos) + dos * .5; I = np.flatnonzero(c > .001)
        libre = s.run(O[I], np.tile(d, (len(I), 1)).astype('f4'), query='OCCLUDED') == -1 if True else 0; T[I] += (c[I] * libre)[:, None] * H[k]
    return T * 4 * np.pi / RAYONS / np.pi


# ---------- poil
def ruban(L, N_, larg, ep, rangs, arc=True, u0=0., pointe=.08, rac=.22):
    """Mèche du jeu : un toit de trois points de large, arrondi par ses normales. UV : u en travers, v de la racine à la pointe."""
    L = souple(L, rangs); N_ = np.stack([np.interp(np.linspace(0, 1, rangs), np.linspace(0, 1, len(N_)), N_[:, k]) for k in range(3)], 1); T = np.gradient(L, axis=0); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9); S = np.cross(T, N_); S /= np.maximum(np.linalg.norm(S, axis=1, keepdims=True), 1e-9); U = np.cross(S, T); u = np.linspace(0, 1, rangs)
    w = larg * np.where(u < .3, rac + (1 - rac) * lisse(0, .3, u), 1 - (1 - pointe) * lisse(.55, 1., u) ** 1.4); cs = np.array([-1, 0, 1.]) if arc else np.array([-1, 1.]); m = len(cs)
    P_ = (L[:, None] + S[:, None] * (cs[None] * w[:, None] / 2)[..., None] + U[:, None] * (((1 - cs ** 2)[None] * ep * .5 * (w / larg)[:, None]) if arc else 0 * cs[None] * w[:, None])[..., None]).reshape(-1, 3)
    n = (U[:, None] + S[:, None] * (cs * .85)[None, :, None]).reshape(-1, 3); n /= np.linalg.norm(n, axis=1, keepdims=True); uv = np.stack([np.tile(u0 + (cs + 1) / 2 * larg / 24., rangs), np.repeat(u, m)], 1)
    F = [[i * m + k, i * m + k + 1, (i + 1) * m + k] for i in range(rangs - 1) for k in range(m - 1)] + [[i * m + k + 1, (i + 1) * m + k + 1, (i + 1) * m + k] for i in range(rangs - 1) for k in range(m - 1)]
    return P_, n, np.repeat(T, m, 0), uv, np.array(F)


class Poil:
    def __init__(s): s.l = [[] for _ in range(6)]; s.o = 0
    def ajouter(s, r, coul, opaque):
        V, n, T, uv, F = r; c = np.tile(coul, (len(V), 1)) if np.ndim(coul) == 1 else coul
        for a, b in zip(s.l, (V, n, T, uv, F + s.o, np.c_[c, np.broadcast_to(opaque, len(V))])): a.append(b)
        s.o += len(V)
    def fin(s): return [np.concatenate(a) for a in s.l]


def poils(X, P, C):
    g = np.random.default_rng(12); K = Poil(); CH.MECHES.clear(); CH.BRINS.clear(); coiffer(C, X, P); sourcils(C)
    masse = bruit(np.array([L[len(L) // 2] for _, L, _, _, _ in CH.MECHES]), 46, 21); numero = -1
    mi = np.array([L[len(L) * 2 // 3] for _, L, _, _, _ in CH.MECHES]); tg = np.array([L[-1] - L[len(L) // 3] for _, L, _, _, _ in CH.MECHES]); tg /= np.linalg.norm(tg, axis=1, keepdims=True); vo = tg[KD(mi).query(mi, k=14)[1]].mean(1); vo /= np.linalg.norm(vo, axis=1, keepdims=True); accord = (tg * vo).sum(1)   # mèche à contre-sens : écartée
    for genre, L, N_, l, e in CH.MECHES:
        numero += 1
        if genre == 0 and g.random() > .45 or L[0, 1] < 1550 and L[0, 2] > 25 or accord[numero] < (.72 if L[-1, 2] > 60 else .45): continue
        l = l * (1 - .45 * lisse(1572, 1552, L[-1, 1]) * (L[-1, 2] > 20)); t = g.beta(2., 2.4); rg = 9 if genre >= 2 else 6; u = np.repeat(np.linspace(0, 1, rg), 3); hale = lisse(1560, 1665, L[len(L) // 2, 1]); ton = np.clip(.02 + .38 * t + .30 * hale + .20 * masse[numero] + .16 * lisse(.45, 1, u), 0, 1); c = np.stack([ton, .62 + .38 * lisse(0, .35, u), 0 * u], 1); a = np.tile([.55, 1., .55], rg)
        K.ajouter(ruban(L, N_, l * (1.55 if genre < 3 else 1.35), e, rg, u0=g.uniform(0, 1), pointe=.30), c, a)
    n_ch = K.o
    for s, L, N_, u in CH.BRINS:
        if s > 0 and g.random() < .75 * lisse(.22, .60, u): continue   # sur la photo, ce sourcil s'efface vite vers la tempe
        K.ajouter(ruban(L, N_, g.uniform(.30, .52), .2, 4, arc=False), np.array([.22 * g.uniform(.3, 1.8), .92, .34]), .1)
    # cils
    R2 = sorted(P['anneaux'][2], key=lambda i: P['colonnes'][i]); A = P['Lin']  # colonnes 0..27
    for s in (1, -1):
        up = (P['cote'] == s) & (np.abs(P['rho'] - 2) < .01); i = np.flatnonzero(up); o = i[np.argsort(P['col'][i])]; co = P['col'][o]
        for haut, n in ((True, 44), (False, 17)):
            m = (co >= .6) & (co <= 13.4) if haut else (co >= 15.2) & (co <= 27.2); E_ = X[o[m]]; E_ = E_[np.argsort(E_[:, 0] * s)]; tt = np.r_[0, np.cumsum(np.linalg.norm(np.diff(E_, axis=0), axis=1))]; f = Pc(tt, E_)
            for k in range(n):
                v = (k + g.uniform(.1, .9)) / n; p = f(v * tt[-1]); cen = C_G * [s, 1, 1]; d = p - cen; d /= np.linalg.norm(d); cote = np.array([s, 0, 0]) * (v - .40) * 1.15; lg = (3.9 + 2.9 * v) * g.uniform(.8, 1.12) if haut else g.uniform(1.6, 2.6)
                d0 = d * [.8, .3, 1] + cote * .55 + (np.array([0, -.22, 0]) if haut else np.array([0, -.35, 0])); d0 /= np.linalg.norm(d0); vers = np.array([0, .95, 0]) if haut else np.array([0, -.55, 0]); q = np.linspace(0, 1, 5)[:, None]; L = p + d0 * .15 + (d0 * q + vers * q ** 2 * .55 + cote * .35 * q ** 2) * lg * .8
                N_ = np.tile(np.cross(np.gradient(L, axis=0)[2], [0, 1, 0.]) * 0 + [0, .8, .6], (5, 1)); K.ajouter(ruban(L, N_, .42 if haut else .30, .1, 4, arc=False, rac=1.), np.array([0, .72, .6]) if haut else np.array([.45, 1., .3]), .1)
    print('mèches', n_ch, 'poil en tout', K.o); return K.fin()


# ---------- yeux
def oeil(s, X, P, peau):
    """Calotte avant du globe ; l'iris est dessiné par la matière, il peut donc bouger."""
    th = np.r_[0, np.linspace(.06, 1.72, 20)]; m = 32; f = 2 * np.pi * np.arange(m) / m; V = [[0, 0, 1.]]; F = []
    for t in th[1:]: V += [[np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), np.cos(t)] for a in f]
    for k in range(m): F.append([0, 1 + k, 1 + (k + 1) % m])
    for i in range(len(th) - 2):
        for k in range(m): a, b = 1 + i * m + k, 1 + i * m + (k + 1) % m; F += [[a, a + m, b], [b, a + m, b + m]]
    n = np.array(V); V = n * R_G; a = V[:, 0] * s   # vers la tempe, le blanc s'étire jusqu'au coin de l'œil
    V[:, 0] += s * 3.4 * lisse(6.5, 13, a) * np.exp(-((V[:, 1] + 1.6) / 4.2) ** 4); V = V + C_G * [s, 1, 1]
    for i in np.flatnonzero(a > 5):   # et reste sous la paupière
        h = peau.ray_cast(Vector((V[i, 0], V[i, 1], 200)), Vector((0, 0, -1)))[0]
        if h and V[i, 2] - 7 < h.z < V[i, 2] + .8: V[i, 2] = h.z - .8
    return V, n, np.array(F)


# ---------- images communes à tous les visages, et passage à Godot
def boucle(n, forme, g):
    """Bruit qui se raccorde sur ses bords ; forme(fx, fy) = filtre."""
    f = np.fft.fft2(g.normal(size=n)); y, x = np.meshgrid(np.fft.fftfreq(n[0]) * n[0], np.fft.fftfreq(n[1]) * n[1], indexing='ij'); h = np.fft.ifft2(f * forme(x, y)).real; return (h - h.mean()) / h.std()


def images():
    from PIL import Image
    d = os.path.join(ICI, '../../../art/bibliotheque/personnages/visage/'); g = np.random.default_rng(5)
    # grain de peau : 24 mm de côté ; pores, petits losanges, marbrure
    n = (256, 256); r = lambda x, y: np.hypot(x, y); los = sum(np.abs(boucle(n, lambda x, y, a=a: np.exp(-((x * np.cos(a) + y * np.sin(a)) / 34 - 1) ** 2 * 9 - ((y * np.cos(a) - x * np.sin(a)) / 9) ** 2), g)) for a in (.6, -.65)); fin = boucle(n, lambda x, y: np.exp(-((r(x, y) - 46) / 22) ** 2), g)
    pores = np.zeros(n); yy, xx = np.mgrid[0:256, 0:256]
    for _ in range(330): c = g.uniform(0, 256, 2); s = g.uniform(1.0, 1.9); dx = (xx - c[0] + 128) % 256 - 128; dy = (yy - c[1] + 128) % 256 - 128; pores = np.maximum(pores, g.uniform(.4, 1) * np.exp(-(dx * dx + dy * dy) / s ** 2))
    h = .5 * los / los.std() + .35 * fin - 2.2 * pores; gx, gy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2; m = boucle(n, lambda x, y: np.exp(-(r(x, y) / 9) ** 2), g) * .5 + .35 * fin - 1.6 * pores
    Image.fromarray(np.clip(np.stack([127.5 + gx * 46, 127.5 + gy * 46, 140 + m * 30], -1), 0, 255).astype('u1')).save(d + 'grain.png')
    # brins : clair et foncé en travers, coulée le long ; vert = où le brin s'arrête
    n = (256, 128); b = boucle(n, lambda x, y: np.exp(-(y / 2.2) ** 2) * np.exp(-((np.abs(x) - 26) / 20) ** 2), g); l_ = boucle(n, lambda x, y: np.exp(-(y / 1.5) ** 2) * np.exp(-((np.abs(x) - 6) / 5) ** 2), g); arret = np.repeat(np.clip(.88 + .11 * boucle((1, 128), lambda x, y: np.exp(-((np.abs(x) - 9) / 5) ** 2), g), .55, 1), 256, 0)
    Image.fromarray(np.clip(np.stack([128 + b * 34 + l_ * 22, arret * 255, 128 + 60 * np.roll(b, 9, 1)], -1), 0, 255).astype('u1')).save(d + 'brins.png')
    # iris bleu pâle : l'image couvre 14 mm, l'iris 11,8
    n = 256; yy, xx = np.mgrid[0:n, 0:n]; x, y = (xx + .5) / n * 14 - 7, 7 - (yy + .5) / n * 14; r_ = np.hypot(x, y); a = np.arctan2(y, x); f = np.zeros((n, n)); f2 = f.copy()
    for k in range(34): w = g.integers(18, 95); p = g.uniform(0, 6.28); f += np.sin(a * w + p + g.normal() * .5 * np.sin(r_ * g.uniform(.6, 1.6) + p)) / np.sqrt(17)
    for k in range(10): w = g.integers(3, 11); f2 += np.sin(a * w + g.uniform(0, 6.28) + .3 * r_) / np.sqrt(5)
    R_ = 5.9; t = r_ / R_; c = np.array([.545, .640, .700]); C_ = np.stack([np.interp(t, [0, .42, .52, .62, .74, .84, .95, 1.2], v) for v in ([.33, .43, .53, .475, .450, .35, .15, .14], [.31, .43, .55, .555, .550, .44, .20, .18], [.27, .39, .54, .600, .625, .52, .26, .24])], -1)
    C_ *= np.array([1.10, 1.06, 1.02]); C_ *= (1 + .16 * f * lisse(.30, .45, t) * lisse(1.05, .85, t) + .07 * f2 + .13 * np.exp(-((t - .46 - .03 * f2) / .05) ** 2))[..., None]; pu = lisse(2.75, 2.40, r_); C_ = C_ * (1 - pu[..., None]) + np.array([.018, .016, .018]) * pu[..., None]
    Image.fromarray((np.clip(np.dstack([C_, lisse(R_ + .32, R_ - .28, r_)]), 0, 1) * 255).astype('u1')).save(d + 'iris_bleu.png')


def ecrire():
    """tete_jeu.npz -> un fichier de nombres que poser.gd sait lire."""
    import json
    d = np.load(ranger('tete_jeu.npz')); f = open(ranger('tete_jeu.bin'), 'wb'); t = {}
    for k in d.files:
        a = np.atleast_1d(d[k]); a = a.astype('<i4' if k.endswith('_f') else '<f4'); t[k] = [f.tell(), a.size, 'i' if k.endswith('_f') else 'f']; f.write(a.tobytes())
    json.dump(t, open(ranger('tete_jeu.json'), 'w')); images()
    w, R, t_ = charger(); open(ranger('photo.txt'), 'w').write(' '.join('%.7f' % v for v in np.r_[(-R.T @ np.ravel(t_)), R[0], -R[1], -R[2]]))


if __name__ == '__main__':
    P = preparer(); X = sculpter(P, .8) if not os.environ.get('VITE') else np.load(ranger('tete_finale.npz'))['X']
    if os.environ.get('VITE'): poser_bouche(X.copy(), P, FENTE=FENTE)   # remet en place les anneaux de la bouche
    P.setdefault('A', laplacien(P['q'], len(X), P['use'])); C = Crane(X, P); q = P['q']; q = q[((P['cup'][q] < .01).all(1) | (np.abs(X[q][:, :, 0]).min(1) > 43.5)) & P['use'][q].all(1)]; sac = P['Lin'] @ np.isin(np.arange(N), dedans(P)).astype(float); q = q[~(sac[q] > .6).all(1)]; q = q[(X[q][:, :, 1].min(1) > 1352) & (np.abs(X[q][:, :, 0]).max(1) < 150)]
    coul, scalp = peindre(X, P, C); rb = P['bouche'][0]
    pv, pn, pt, puv, pf, pc = poils(X, P, C); print('poil', len(pv), len(pf))
    b = np.concatenate([l for _, l, _, _ in CH.BRINS]); d, i = KD(b).query(X); nb = np.minimum(np.array([len(k) for k in KD(b).query_ball_point(X[d < 4], 2.2)]) / 60, 1); o = np.zeros(len(X)); o[d < 4] = nb; coul = MEL(coul, coul * [.88, .84, .81], o)   # duvet sous les sourcils
    garde = np.maximum.reduce([np.where(P['rho'] < 50, 1 - lisse(7, 12, P['rho']), 0), np.where(rb < 50, 1 - lisse(6, 9, rb), 0) * .9, tache(X, (8, 1508, 152), (10, 8, 14)) * .8, np.clip(ear_(P), 0, 1) * .55, tache(X, (0, 1515, 155), (16, 16, 20)) * .5]); garde = np.where(scalp > .9, 0, np.maximum(garde, .12 * (X[:, 2] > 60)))
    brille = np.clip(.40 + .30 * tache(X, (0, 1530, 155), (9, 22, 16)) + .22 * tache(X, (0, 1600, 145), (45, 22, 30)) + .5 * np.where(rb < 50, 1 - lisse(4.4, 6.2, rb), 0) + .5 * np.where(P['rho'] < 50, np.exp(-((P['rho'] - 1.2) / .8) ** 2), 0) - .15 * tache(X, (0, 1460, 145), (40, 26, 40)), 0, 1) * (1 - scalp)
    V, F = alleger(X, q, garde, TRI); n = normales(X, P['q']); c, nv, sc, br, ba, rh, rl = reporter(V, X, q, [coul, n, scalp, brille, P['barbe'], np.where(P['rho'] < 50, P['rho'], 60.), np.where(rb < 50, rb, 60.)]); nv /= np.linalg.norm(nv, axis=1, keepdims=True); print('peau', len(V), len(F))
    peau = BVHTree.FromPolygons(X.tolist(), q.tolist()); ye = [oeil(s, X, P, peau) for s in (1, -1)]
    ev = np.concatenate([e[0] for e in ye]); en = np.concatenate([e[1] for e in ye]); ef = np.concatenate([ye[0][2], ye[1][2] + len(ye[0][0])])
    # caroncules : avec la peau
    ca = globes_argile(P); cv, cf = ca; k0 = 0; CV = []; CF = []; nb = (len(cv) - 2 * 240) // 2
    for j_ in range(2):
        a = (j_ + 1) * nb + j_ * 240; sel = cv[a:a + 240] * 1000; f_ = cf[(cf >= a).all(1) & (cf < a + 240).all(1)] - a; CF.append(np.r_[f_[:, [0, 1, 2]], f_[:, [0, 2, 3]]] + len(V) + j_ * 240); CV.append(sel)
    cn = np.concatenate([v - v.mean(0) for v in CV]) / [5.8 ** 2, 3 ** 2, 2.4 ** 2]; cn /= np.maximum(np.linalg.norm(cn, axis=1, keepdims=True), 1e-9); CV = np.concatenate(CV)
    for j_ in range(2):   # la seconde est un miroir : ses faces se retournent
        f_ = CF[j_] - len(V); m = np.cross(CV[f_[:, 1]] - CV[f_[:, 0]], CV[f_[:, 2]] - CV[f_[:, 0]]); CF[j_] = CF[j_][:, ::-1] if (m * cn[f_[:, 0]]).sum() < 0 else CF[j_]
    tri = lambda v, f: v[f].reshape(-1, 3, 3); qq = np.r_[q[:, [0, 1, 2]], q[:, [0, 2, 3]]]; tout_ = np.concatenate([tri(X, qq), tri(ev, ef), tri(CV, np.concatenate(CF) - len(V)), tri(pv, pf[(pc[pf, 3] > .5).all(1)])])
    Vp, Np, Cp, Fp = np.r_[V, CV], np.r_[nv, cn], np.r_[c, np.tile([.74, .50, .46], (len(CV), 1))], np.r_[F, np.concatenate(CF)]
    import time; t0 = time.time(); Tp = transfert(Vp, Np, tout_); Te = transfert(ev, en, tout_, eps=.25); vus = Te[:, 0] > .055; Te = Te[vus][KD(ev[vus]).query(ev)[1]] * (.55 + .45 * vus)[:, None]; Th = transfert(pv, pn, tout_, eps=1.2, dos=.30); print('lumière', round(time.time() - t0, 1), 's')
    A = sp.csr_matrix((np.ones(len(Fp) * 6), (np.r_[Fp[:, 0], Fp[:, 1], Fp[:, 1], Fp[:, 2], Fp[:, 2], Fp[:, 0]], np.r_[Fp[:, 1], Fp[:, 0], Fp[:, 2], Fp[:, 1], Fp[:, 0], Fp[:, 2]])), (len(Vp),) * 2); A = sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
    for _ in range(2): Tp = Tp + .5 * (A @ Tp - Tp)
    Tp[:len(V), 0] += .055 * sc; Th[:, 0] += .035   # entre les mèches, un reste de jour : pas de trou noir
    np.save(ranger('occ.npy'), tout_.astype('f4'))
    np.savez(ranger('tete_jeu.npz'), peau_rho=np.r_[rh, np.full(len(CV), 60.)], peau_rb=np.r_[rl, np.full(len(CV), 60.)], peau_v=Vp / 1000, peau_n=Np, peau_c=Cp, peau_f=Fp, peau_t=Tp, peau_uv=np.stack([np.r_[ba, np.zeros(len(CV))], np.r_[sc, np.zeros(len(CV))]], 1), peau_s=np.r_[br, np.ones(len(CV))], yeux_v=ev / 1000, yeux_n=en, yeux_f=ef, yeux_t=Te, poil_v=pv / 1000, poil_n=pn, poil_d=pt, poil_uv=puv, poil_f=pf, poil_c=pc, poil_t=Th, centre=C_G / 1000, rayon=R_G / 1000); ecrire()
