"""Retrouve la lumière du portrait, l'enlève, et garde la teinte de la peau (du clair et du foncé seulement, jamais la photo elle-même).

photo = teinte x (ce que chaque point voit . lumière). Les 16 nombres de chaque point sont connus (jeu.py) : on cherche la lumière
qui explique le mieux le visage, puis teinte = photo / lumière. Les deux moitiés du visage sont comparées : une ombre portée
n'existe que d'un côté, une teinte existe des deux. Résultat : une petite image du visage vu de face, 512 x 512, 150 x 200 mm."""
from jeu import *
from PIL import Image, ImageFilter
from scipy.ndimage import map_coordinates, gaussian_filter, binary_erosion
from embreex.mesh_construction import TriangleMesh
CADRE = (-75., 1440., 150., 200.); NT = 512   # x0, y0, largeur, hauteur (mm)


def grille(V, F, champs):
    s = rtcs.EmbreeScene(); TriangleMesh(s, V[F].astype('f4')); u = (np.arange(NT) + .5) / NT; gx, gy = np.meshgrid(CADRE[0] + u * CADRE[2], CADRE[1] + CADRE[3] * (1 - u)); O = np.stack([gx.ravel(), gy.ravel(), np.full(NT * NT, 400.)], 1).astype('f4')
    h = s.run(O, np.tile([0, 0, -1.], (len(O), 1)).astype('f4'), output=True); k = h['primID']; ok = k >= 0; a, b = h['u'], h['v']; w = np.stack([1 - a - b, a, b], 1); f = F[np.where(ok, k, 0)]
    return ok.reshape(NT, NT), [np.einsum('ij,ij...->i...', w, c[f]).reshape((NT, NT) + c.shape[1:]) for c in (V,) + tuple(champs)]


def flou(a, w, s):
    f = lambda q: gaussian_filter(q, s); return f(a * w) / np.maximum(f(w), 1e-4)


if __name__ == '__main__':
    d = np.load(ranger('tete_jeu.npz')); occ = np.load(ranger('occ.npy')); V = d['peau_v'] * 1000; s = d['peau_uv'][:, 1]; T = d['peau_t'].copy(); T[:, 0] -= .055 * s
    ok, (P_, Nn, T, s, rho, rb) = grille(V, d['peau_f'], (d['peau_n'], T, s, d['peau_rho'], d['peau_rb'])); Nn /= np.maximum(np.linalg.norm(Nn, axis=2, keepdims=True), 1e-6)
    w, R_, t = charger(); t = np.ravel(t); Y = P_ / 1000 @ R_.T + t; u = 4840 * Y[..., 0] / Y[..., 2] + 332; v = 4840 * Y[..., 1] / Y[..., 2] + 437; O = -R_.T @ t * 1000; dv = O - P_; dv /= np.linalg.norm(dv, axis=2, keepdims=True); f = (Nn * dv).sum(2)
    im = Image.open(MODELE + '/carjat.png').convert('L').filter(ImageFilter.MedianFilter(3)); GAM = 2.0; A = (np.asarray(im, float) / 255) ** GAM; I = map_coordinates(gaussian_filter(A, .7), [v, u], order=1, mode='nearest')
    sc = rtcs.EmbreeScene(); TriangleMesh(sc, occ.astype('f4')); libre = (sc.run((P_ + Nn * .9).reshape(-1, 3).astype('f4'), dv.reshape(-1, 3).astype('f4'), query='OCCLUDED') == -1).reshape(NT, NT)
    vu = ok & libre & (f > .22) & (s < .04) & (P_[..., 1] > 1424) & (rho > .8); vu = binary_erosion(vu, iterations=2) | (vu & (rho < 12)); y = P_[..., 1]
    peau = vu & (rho > 10) & (rb > 9) & (np.abs(y - 1569) > 7) & (f > .45); M = T[peau][::7]; b = gaussian_filter(I, 2)[peau][::7]; reg = np.diag([1e-4] + [2e-3] * 3 + [.012] * 5 + [.04] * 7) * len(b) * .05; p = np.ones(len(b))
    for _ in range(12): L = np.linalg.solve(M.T @ (M * p[:, None]) + reg, M.T @ (p * b)); e = b - M @ L; p = 1 / (1 + (e / (1.5 * np.median(np.abs(e)))) ** 2)
    q = L[[3, 1, 2]]; print('écart restant', np.abs(e).mean().round(3), 'sur', b.mean().round(3), '; direction', (q / np.linalg.norm(q)).round(2), 'force / ambiance', (np.linalg.norm(q) / L[0]).round(2))
    fit = np.maximum(T @ L, .02); a = np.clip(I / fit, .08, 2.4); a /= np.median(a[peau]); c = vu * np.clip((f - .22) / .35, 0, 1) * np.clip((fit - .03) / .12, .05, 1)
    # basses fréquences : c'est l'erreur de lumière ou de volume, on les retire hors des traits ; la teinte = ce qui reste
    trait = np.maximum.reduce([np.clip(1.5 - rho / 14, 0, 1), np.clip(1.6 - rb / 11, 0, 1), np.exp(-((y - 1569) / 8) ** 2) * (np.abs(P_[..., 0]) < 62)]); lar = 26; bas = np.exp(flou(np.log(a), c * (1 - trait) + 1e-3 * c, lar)); a = a / bas
    # le côté éclairé dit le vrai ; le côté sombre n'est que du grain de plaque. Les sourcils gardent chacun leur dessin.
    m = lambda q: q[:, ::-1]; cl = c * np.clip(fit / np.median(fit[peau]), .02, 1) ** 4 + 1e-6; gros = np.exp(flou(np.log(a), c, 3.0)); fin = np.log(a) - np.log(gros); W = cl + m(cl)
    sym = np.exp((np.log(gros) * cl + m(np.log(gros) * cl)) / W); so = np.exp(-((y - 1568) / 9) ** 4) * vu * np.clip(c * 4, 0, 1); so = gaussian_filter(so, 5); r = np.exp(np.log(sym) * (1 - so) + np.log(gros) * so) * np.exp(.8 * np.where(cl > m(cl), fin, m(fin)))
    fort = np.maximum(c, m(c)); trou = gaussian_filter((fort > .06) * 1., 3); conf = np.clip(trou * 2.4 - 1.4, 0, 1) * np.clip(gaussian_filter(fort, 6) * 2.2, 0, 1); bord = np.clip((P_[..., 1] - 1445) / 14, 0, 1) * np.clip((66 - np.abs(P_[..., 0])) / 16, 0, 1) * np.clip((1628 - P_[..., 1]) / 22, 0, 1); conf = conf * bord; r = np.where(fort > .04, r, 1.)
    conf = conf * (1 - .72 * np.exp(-((np.abs(P_[..., 0]) - 21) / 13) ** 2 - ((y - 1558) / 7) ** 2)) * (1 - .5 * np.exp(-((np.abs(P_[..., 0]) - 17) / 5) ** 2 - ((y - 1508) / 8) ** 2)) * (1 - .7 * np.exp(-((np.abs(P_[..., 0]) - 19) / 7) ** 2 - ((y - 1523) / 17) ** 2))   # coin interne de l'œil : la moitié est déjà de l'ombre
    conf = conf * (1 - .32 * np.clip(1.5 - rb / 5, 0, 1))   # le rouge des lèvres est déjà peint
    franc = np.maximum(trait, np.exp(-(P_[..., 0] / 19) ** 4 - ((y - 1507) / 9) ** 4)); conf = conf * (.45 + .55 * gaussian_filter(np.clip(franc, 0, 1), 6))   # hors des traits, une teinte légère : pas de taches
    r = np.exp(np.log(np.clip(r, .10, 1.5)) * conf); r = gaussian_filter(r, .6)
    d_ = os.environ.get('ART', os.path.join(ICI, '../../../art/bibliotheque/personnages/rimbaud')); Image.fromarray((np.clip(r / 1.6, 0, 1) ** .5 * 255).astype('u1')).save(os.path.join(d_, 'teinte.png'))
    np.savez(ranger('teinte.npz'), r=r, c=conf, L=L, brut=a, seul=c, fit=fit, ok=ok); vue = lambda q, w_: (np.clip((q / 1.5), 0, 1) ** (1 / 2.2) * 255 * (w_ > .1)).astype('u1')
    Image.fromarray(np.hstack([vue(I / np.percentile(I[peau], 60), vu), vue(fit / np.percentile(fit[peau], 60), vu), vue(a, c), vue(r, ok * 1.)])).save(ranger('teinte.png'))
