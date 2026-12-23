"""Range les morceaux montrés des peintures d'Aden dans trois planches (voir morceaux.gd).

Chaque morceau garde ses points d'image, sa marge de 16 points et sa place à 16 points près : ses
niveaux réduits sont donc calculés sur les mêmes carrés qu'avant, l'image ne change pas.
"""
import glob
import sys
from os.path import basename

import numpy as np
from PIL import Image

D = sys.argv[1]
SORTIE = "art/ports/aden/"
B = 16
L, H = 1536, 1024
PLANCHES = {"boutiques": ("echoppe_aden", "maison_aden"), "facades": ("facade",), "arthur": ("arthur_aden",)}


def lire(p):
    b = open(p, "rb").read()
    n, m = np.frombuffer(b[:8], np.uint32)
    f, o = [], 8
    for t, k, c in ((np.float32, 2, n), (np.int32, 3, m // 3), (np.float32, 3, n), (np.float32, 4, n)):
        f.append(np.frombuffer(b[o:o + 4 * k * c], t).reshape(-1, k))
        o += 4 * k * c
    return f


def pieces(n, tri):
    """Numéro de pièce de chaque point : les points reliés par des triangles vont ensemble."""
    p = np.arange(n)
    while True:
        m = p[tri].min(1)
        q = p.copy()
        for k in range(3):
            np.minimum.at(q, tri[:, k], m)
        q = q[q]
        if (q == p).all():
            return p
        p = q


def visage(v):
    """Rimbaud : la peau ne suit pas ses coordonnées, elle est projetée (arthur.gdshader)."""
    x, y, z = v[:, 0] * 1000 / .525, 381 - (v[:, 1] * 1000 - 115) / .525, (v[:, 2] * 1000 - 13) / .525
    face = np.stack([258 + x * 1.005 - (z - 155) * .14, y], 1)
    px = 1320 + .63 * (z - 42) - 17 * np.exp(-((y - 378) / 52) ** 2)
    flanc = np.stack([px, 295 + (y - 257) * .651], 1)
    pas = lambda a, b, t: (lambda u: u * u * (3 - 2 * u))(np.clip((t - a) / (b - a), 0, 1))
    largeur = 1 - .49 * pas(446, 611, y)
    lisse = np.maximum(pas(0, 1, (np.abs(v[:, 0]) / largeur - .047) / .022), 1 - pas(.046, .089, v[:, 2]))
    return face, flanc, lisse


def ranger(R, larg):
    """Pose les rectangles (en carrés de 16) sur une planche de `larg` carrés ; garde le plus bas."""
    alea = np.random.default_rng(3)
    mieux = None
    ordres = [sorted(range(len(R)), key=lambda i: (-(R[i][3] - R[i][1]), -(R[i][2] - R[i][0])))]
    for _ in range(400):
        o = list(ordres[0])
        for _ in range(4):
            i, j = alea.integers(0, len(R), 2)
            o[i], o[j] = o[j], o[i]
        ordres.append(o)
    for o in ordres:
        ciel, place = np.zeros(larg, int), {}
        for i in o:
            w, h = R[i][2] - R[i][0], R[i][3] - R[i][1]
            haut = [ciel[x:x + w].max() for x in range(larg - w + 1)]
            x = int(np.argmin(haut))
            place[i] = (x, haut[x])
            ciel[x:x + w] = haut[x] + h
        if mieux is None or ciel.max() < mieux[0]:
            mieux = (int(ciel.max()), place)
    return mieux


for planche, scenes in PLANCHES.items():
    fiches, demandes = [], {}
    for s in scenes:
        for p in sorted(glob.glob(f"{D}/{s}-*.bin")):
            image = basename(p)[:-4].split("-", 3)[3]
            uv, tri, v, c = lire(p)
            peint = (np.round((1 - c[:, 3]) * 255).astype(int) & 1) == 1
            q = uv * [L, H]
            chef = "Tete" in p
            if chef:
                # Dans la chevelure, le numéro de bande (1, 2) est porté par la partie entière
                q[:, 0] -= np.where(uv[:, 0] > 1, np.floor(uv[:, 0] - 1e-6), 0) * L
                peau = peint & (uv[:, 0] <= 1)
                face, flanc, lisse = visage(v)
                garde = tri[peau[tri].any(1)]
                for nom, pos, utile in (("face", face, lisse < 1), ("flanc", flanc, lisse > 0)):
                    k = np.unique(garde[utile[garde].any(1)])
                    demandes.setdefault((image, nom), []).append(np.concatenate([pos[k].min(0), pos[k].max(0)]))
                peint &= ~peau
            groupe = pieces(len(uv), tri)
            for g in np.unique(groupe[peint]):
                k = (groupe == g) & peint
                demandes.setdefault((image, None), []).append(np.concatenate([q[k].min(0), q[k].max(0)]))
            fiches.append((p, image, uv, q, peint, groupe))
    # Rectangles en carrés de 16, avec un carré de marge, réunis quand ils se recouvrent
    R = []
    for (image, nom), boites in demandes.items():
        for b in np.unique(np.array(boites), axis=0):
            r = [int(np.floor((b[0] - 1) / B)) - 1, int(np.floor((b[1] - 1) / B)) - 1, int(np.ceil((b[2] + 1) / B)) + 1, int(np.ceil((b[3] + 1) / B)) + 1, image, nom]
            while True:
                t = next((t for t in R if t[4:] == r[4:] and r[0] < t[2] - 1 and t[0] < r[2] - 1 and r[1] < t[3] - 1 and t[1] < r[3] - 1), None)
                if t is None:
                    break
                R.remove(t)
                r = [min(r[0], t[0]), min(r[1], t[1]), max(r[2], t[2]), max(r[3], t[3]), image, nom]
            R.append(r)
    mini = max(r[2] - r[0] for r in R)
    choix = min(((ranger(R, w), w) for w in range(max(mini, 28), 81, 4)), key=lambda c: (c[0][0] * c[1], abs(c[0][0] - c[1])))
    (haut, place), larg = choix
    toile = np.zeros((haut * B, larg * B, 3), np.uint8)
    for i, r in enumerate(R):
        src = np.asarray(Image.open(f"{D}/{r[4]}.png").convert("RGB"))
        ys, xs = np.arange(r[1] * B, r[3] * B) % H, np.arange(r[0] * B, r[2] * B) % L
        x, y = place[i][0] * B, place[i][1] * B
        toile[y:y + len(ys), x:x + len(xs)] = src[ys][:, xs]
        if r[5] or "Bardey" in r[4]:
            print("  morceau", r[4], r[5] or "", [k * B for k in r[:4]], "décalage", (x - r[0] * B, y - r[1] * B))
    Image.fromarray(toile).save(SORTIE + f"morceaux_{planche}.png")
    taille = np.array([larg * B, haut * B])
    for p, image, uv, q, peint, groupe in fiches:
        neuf = uv.copy()
        for g in np.unique(groupe[peint]):
            k = (groupe == g) & peint
            a, b = q[k].min(0), q[k].max(0)
            i = next(i for i, r in enumerate(R) if r[4] == image and r[5] is None and r[0] * B <= a[0] - 1 and r[1] * B <= a[1] - 1 and r[2] * B >= b[0] + 1 and r[3] * B >= b[1] + 1)
            d = (np.array(place[i]) - R[i][:2]) * B
            neuf[k] = (q[k] + d) / taille
            if "Tete" in p:
                neuf[k, 0] += np.where(uv[k, 0] > 1, np.floor(uv[k, 0] - 1e-6), 0)
        neuf.astype(np.float32).tofile(p[:-4] + ".uv")
    print(planche, len(R), "morceaux", tuple(taille), "%.2f Mo sur la carte" % (taille.prod() * 16 / 3 / 2 ** 20))
