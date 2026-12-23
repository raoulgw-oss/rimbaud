"""Tête d'un personnage nommé : le corps commun prend les proportions de son visage peint,
et le visage peint se pose dessus sans décalage."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.interpolate import RBFInterpolator
from scipy.spatial import cKDTree
from visages import REPOS, VISAGES, ORDRE

ICI = os.path.dirname(os.path.abspath(__file__))
CADRE = (-.088, .088, 1.436, 1.648)   # rectangle du visage couvert par l'image, en mètres
LISTE = np.array(REPOS)


def lisse(a, z, x):
    t = np.clip((x - a) / (z - a), 0, 1); return t * t * (3 - 2 * t)


def bruit(P, f, graine=0):
    r = np.random.default_rng(graine); s = 0
    for k in range(5):
        d = r.normal(size=3); d /= np.linalg.norm(d); s = s + np.sin(P @ d * f * (1 + .37 * k) + r.uniform(0, 6.28)) / (1 + .3 * k)
    return s / 3


def normales(V, F):
    f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
    for i in range(3): np.add.at(N, F[:, i], f)
    return N / np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]


def creux(V, F, passes=3):
    """Positif dans les plis, négatif sur les arêtes : sert d'ombre de contact."""
    import scipy.sparse as sp
    n = len(V); i = np.r_[F[:, 0], F[:, 1], F[:, 2]]; j = np.r_[F[:, 1], F[:, 2], F[:, 0]]
    A = sp.coo_matrix((np.ones(len(i) * 2), (np.r_[i, j], np.r_[j, i])), (n, n)).tocsr(); A.data[:] = 1
    d = np.maximum(np.asarray(A.sum(1)).ravel(), 1); L = sp.diags(1 / d) @ A
    pas = np.sqrt(np.maximum(((L @ V - V) ** 2).sum(1), 1e-12)); N = normales(V, F)
    lon = np.linalg.norm(V[F[:, 0]] - V[F[:, 1]], axis=1); taille = np.zeros(n); c = np.zeros(n)
    np.add.at(taille, F[:, 0], lon); np.add.at(c, F[:, 0], 1); taille = np.maximum(taille / np.maximum(c, 1), .002)
    k = ((L @ V - V) * N).sum(1) / taille
    for _ in range(passes): k = .5 * k + .5 * (L @ k)
    return np.clip(k * 5, -1, 1)


def similitude(A, B):
    """Meilleure mise à l'échelle, rotation et déplacement de A vers B."""
    a, b = A.mean(0), B.mean(0); U, s, Vt = np.linalg.svd((A - a).T @ (B - b)); d = np.sign(np.linalg.det(U @ Vt))
    S = np.diag([1, d]); R = (U @ S @ Vt).T; k = (s * [1, d]).sum() / ((A - a) ** 2).sum()
    return k, R, b - k * R @ a


class Tete:
    def __init__(self, nom, V, force=1., oeil=1.):
        v = VISAGES[nom]; self.nom = nom
        px = np.array(v['reperes'], float); peint = px * [1, -1]
        k, R, t = similitude(peint, LISTE); self.k, self.R, self.t = k, R, t
        cible = peint @ (k * R).T + t; self.cible = cible
        for h, b in ((2, 3), (6, 7)): c = (cible[h] + cible[b]) / 2; cible[h] = c + (cible[h] - c) * oeil; cible[b] = c + (cible[b] - c) * oeil   # yeux plissés
        ecart = (cible - LISTE) * force
        self.champ = RBFInterpolator(LISTE, ecart, kernel='thin_plate_spline', smoothing=2e-6, degree=1)
        self.im = np.asarray(Image.open(os.path.join(ICI, 'visages', v['image'])).convert('RGB')).astype(float) / 255
        self.lisere = v['lisere']; self.axe = px[[ORDRE.index(q) for q in ('nez', 'bouche', 'menton')], 0].mean()

    def former(self, V):
        """Déplace les sommets de la tête. Le cou et le squelette ne bougent pas."""
        P = V.copy(); h = (V[:, 1] > 1.36)
        q = V[h, :2].copy(); q[:, 0] = np.clip(q[:, 0], -.078, .078); q[:, 1] = np.clip(q[:, 1], 1.44, 1.60)
        d = self.champ(q); f = lisse(1.405, 1.455, V[h, 1]); arriere = .35 + .65 * lisse(-.02, .06, V[h, 2])
        haut = 1 - lisse(1.60, 1.66, V[h, 1])
        P[h, 0] += d[:, 0] * f * np.maximum(arriere, .6); P[h, 1] += d[:, 1] * f * arriere * haut
        return P

    def vers_image(self, XY):
        return ((XY - self.t) @ np.linalg.inv(self.k * self.R).T) * [1, -1]

    def texture(self, taille=256, sur=3):
        n = taille * sur; x0, x1, y0, y1 = CADRE
        X, Y = np.meshgrid(x0 + (np.arange(n) + .5) / n * (x1 - x0), y1 - (np.arange(n) + .5) / n * (y1 - y0))
        p = self.vers_image(np.stack([X.ravel(), Y.ravel()], 1)); H, W = self.im.shape[:2]

        def lire(p):
            u = np.clip(p[:, 0] - .5, 0, W - 1.001); v = np.clip(p[:, 1] - .5, 0, H - 1.001); i, j = u.astype(int), v.astype(int); a, b = (u - i)[:, None], (v - j)[:, None]
            I = self.im; return (I[j, i] * (1 - a) + I[j, i + 1] * a) * (1 - b) + (I[j + 1, i] * (1 - a) + I[j + 1, i + 1] * a) * b

        c = lire(p)
        if self.lisere:   # le bord éclairé à contre-jour ne suit pas la lumière du port
            m = p.copy(); m[:, 0] = 2 * self.axe - p[:, 0]; g = VISAGES[self.nom]['reperes']
            bord = np.interp(p[:, 1], [g[k][1] for k in (24, 26, 28, 30)], [g[k][0] for k in (24, 26, 28, 30)])
            a = 1 - lisse(self.lisere * .75, self.lisere * 1.6, p[:, 0] - bord); c = c * (1 - a[:, None]) + lire(m) * a[:, None]
        c = c.reshape(n, n, 3)
        # Contour du visage : hors de lui, la peau continue au lieu du fond de l'image.
        q = {k: self.cible[i] for i, k in enumerate(ORDRE)}; r = lambda k, f: np.array([q[k][0] * f, q[k][1]])
        g = VISAGES[self.nom].get('serre', 1.)
        C = [r('tempeR', .93 * g), r('joueR', .92 * (g + 1) / 2), r('machoireR', .90), r('angleR', .88) + [0, .003], q['menton'] + [-.016, .006], q['menton'] + [0, .003], q['menton'] + [.016, .006], r('angleL', .88) + [0, .003], r('machoireL', .90), r('joueL', .92), r('tempeL', .93), (.062, 1.605), (.045, 1.645), (-.045, 1.645), (-.062, 1.605)]
        im = Image.new('L', (n, n), 0); ImageDraw.Draw(im).polygon([((a - x0) / (x1 - x0) * n, (y1 - b) / (y1 - y0) * n) for a, b in C], fill=255)
        M = np.asarray(im.filter(ImageFilter.GaussianBlur(n / 200))).astype(float) / 255 > .5
        from scipy.ndimage import distance_transform_edt, gaussian_filter
        d, (iy, ix) = distance_transform_edt(~M, return_indices=True); etendu = c[iy, ix]
        flou = np.stack([gaussian_filter(etendu[..., k], n / 40) for k in range(3)], -1); a = lisse(0, n / 16, d)[..., None]
        c = etendu * (1 - a) + flou * a
        z = ((np.abs(X) < .045) & (Y > q['nez'][1]) & (Y < q['oeilR_bas'][1] - .006)) | ((np.abs(X) < .035) & (Y > q['sourcilR_mil'][1] + .010) & (Y < q['sourcilR_mil'][1] + .028))
        self.peau = np.median(c[z], 0)
        im = Image.fromarray((np.clip(c, 0, 1) * 255).astype('u1')).resize((taille, taille), Image.LANCZOS)
        return im.filter(ImageFilter.UnsharpMask(1.2, 60, 0))

    def uv(self, V):
        x0, x1, y0, y1 = CADRE; return np.stack([(V[:, 0] - x0) / (x1 - x0), (y1 - V[:, 1]) / (y1 - y0)], 1)
