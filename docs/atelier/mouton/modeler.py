"""Mouton de Somalie à tête noire (ANI-01), modelé en volumes fondus.
Repère Godot : x côté, y haut, z vers la tête. Mètres. Garrot 0,64 m.
python3 docs/atelier/mouton/modeler.py /tmp/mouton_brut.npz  (scikit-image)
UV.x = poids de la tête et du cou, UV.y = poids de la patte.
COLOR = (jour dans les plis, oeil, corne du sabot)."""
import sys
import numpy as np

def ellipsoide(p, c, r, rot=None):
    q = p - np.array(c)
    if rot is not None: q = q @ rot
    r = np.array(r)
    k0 = np.linalg.norm(q / r, axis=-1); k1 = np.linalg.norm(q / (r * r), axis=-1)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)

def cone(p, a, b, ra, rb):
    a, b = np.array(a), np.array(b); d = b - a
    t = np.clip(((p - a) @ d) / (d @ d), 0, 1)
    return np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (ra + (rb - ra) * t)

def fondre(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)

def tourner(x, y, z):
    cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    X = np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]]); Y = np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]); Z = np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
    return Z @ Y @ X

def tronc(p):
    d = cone(p, (0,.478,-.30), (0,.478,.21), .150, .138)
    d = fondre(d, ellipsoide(p, (0,.432,-.04), (.166,.158,.30)), .05)
    d = fondre(d, ellipsoide(p, (0,.505,-.37), (.142,.135,.13)), .05)
    d = fondre(d, ellipsoide(p, (0,.435,.27), (.112,.140,.115)), .06)      # poitrail
    d = fondre(d, ellipsoide(p, (0,.335,.335), (.030,.066,.075)), .05)     # fanon
    for s in (-1, 1):                                                       # croupe grasse, deux lobes
        d = fondre(d, ellipsoide(p, (s*.052,.445,-.487), (.070,.098,.072)), .022)
    d = fondre(d, cone(p, (0,.405,-.548), (0,.325,-.535), .021, .009), .014)
    return d

def cou(p):
    d = cone(p, (0,.525,.265), (0,.690,.425), .104, .073)
    return fondre(d, cone(p, (0,.41,.340), (0,.62,.430), .042, .044), .06)

CENTRE, PORT, GROS = np.array([0,.76,.49]), np.array([0,.708,.462]), 1.10
def tete(p):
    p = (p - PORT)/GROS + CENTRE
    d = ellipsoide(p, (0,.795,.495), (.056,.062,.080))
    d = fondre(d, cone(p, (0,.782,.535), (0,.712,.655), .048, .031), .035)  # chanfrein busqué
    d = fondre(d, cone(p, (0,.735,.515), (0,.692,.640), .034, .020), .025)  # mâchoire
    d = fondre(d, ellipsoide(p, (0,.838,.480), (.040,.026,.042)), .025)     # bourrelet de la nuque
    for s in (-1, 1):
        d = fondre(d, ellipsoide(p, (s*.046,.808,.535), (.017,.013,.020)), .018)  # arcade
        d = np.maximum(d, -ellipsoide(p, (s*.017,.716,.686), (.006,.009,.012)))
        rot = tourner(.45, s*.25, -s*.50)
        o = ellipsoide(p, (s*.112,.772,.462), (.070,.0135,.034), rot)
        o = np.maximum(o, -ellipsoide(p, (s*.112,.764,.474), (.054,.008,.021), rot))
        d = fondre(d, o, .014)
    # fente de la bouche
    return np.maximum(d, -ellipsoide(p, (0,.698,.650), (.040,.0035,.030), tourner(.53,0,0))) * GROS

def pattes(p):
    d = np.full(p.shape[:-1], 9.)
    for s in (-1, 1):
        x = s*.082
        a = cone(p, (s*.088,.445,.225), (s*.086,.305,.222), .068, .036)
        a = fondre(a, cone(p, (s*.086,.305,.222), (x,.205,.236), .034, .023), .02)
        a = fondre(a, ellipsoide(p, (x,.200,.240), (.024,.030,.024)), .012)
        a = fondre(a, cone(p, (x,.19,.236), (x,.072,.232), .018, .0165), .012)
        a = fondre(a, ellipsoide(p, (x,.066,.231), (.021,.021,.023)), .012)
        b = cone(p, (s*.080,.455,-.345), (s*.092,.345,-.285), .100, .060)
        b = fondre(b, cone(p, (s*.092,.345,-.285), (x,.222,-.392), .052, .023), .025)
        b = fondre(b, ellipsoide(p, (x,.222,-.400), (.022,.032,.025)), .014)
        b = fondre(b, cone(p, (x,.215,-.396), (x,.072,-.372), .019, .0165), .012)
        b = fondre(b, ellipsoide(p, (x,.066,-.370), (.021,.021,.023)), .012)
        for q, z in ((a, .245), (b, -.356)):
            o = np.minimum(cone(p, (x-.0115,.058,z-.012), (x-.0125,.016,z+.010), .014, .0165),
                           cone(p, (x+.0115,.058,z-.012), (x+.0125,.016,z+.010), .014, .0165))
            o = np.maximum(o, -p[..., 1])
            d = np.minimum(d, fondre(q, o, .008))
    return d

def corps(p): return fondre(fondre(tronc(p), cou(p), .05), pattes(p), .035)
def tout(p): return fondre(corps(p), tete(p), .03)

if __name__ == '__main__':
    from skimage.measure import marching_cubes
    pas = .0055
    ax = [np.arange(a, b, pas) for a, b in ((-.21,.21), (-.02,.90), (-.60,.72))]
    P = np.stack(np.meshgrid(*ax, indexing='ij'), -1).astype(np.float32)
    D = np.concatenate([tout(b) for b in np.array_split(P, 8)], 0)
    v, f, n, _ = marching_cubes(D, 0, spacing=(pas,)*3)
    v += [a[0] for a in ax]
    np.savez(sys.argv[1], v=v, f=f)
    print(len(v), len(f), v.min(0), v.max(0))
