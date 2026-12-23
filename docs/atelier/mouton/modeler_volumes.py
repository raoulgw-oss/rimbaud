"""Volumes de base des animaux modelés : ellipsoïde, cône arrondi, fondu."""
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

def mailler(tout, dst, bornes=((-.22,.22), (-.02,.98), (-.60,.72)), pas=.0055):
    from skimage.measure import marching_cubes
    ax = [np.arange(a, b, pas) for a, b in bornes]
    P = np.stack(np.meshgrid(*ax, indexing='ij'), -1).astype(np.float32)
    D = np.concatenate([tout(b) for b in np.array_split(P, 8)], 0)
    v, f, _, _ = marching_cubes(D, 0, spacing=(pas,)*3)
    v += [a[0] for a in ax]
    np.savez(dst, v=v, f=f)
    print(len(v), len(f), v.min(0), v.max(0))
