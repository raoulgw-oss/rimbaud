# Adoucit le mouton : soude, subdivise, toison bouclée, normales lisses.
import bpy, bmesh, json, sys, math
from mathutils import Vector, noise
src, dst = sys.argv[-2], sys.argv[-1]
d = json.load(open(src))
bm = bmesh.new()
verts = [bm.verts.new((v[0], -v[2], v[1])) for v in d['v']]  # Godot Y-up -> Blender Z-up
bm.verts.ensure_lookup_table()
uvl = bm.loops.layers.uv.new('uv')
col = bm.loops.layers.color.new('col')
tete = bm.faces.layers.int.new('tete')
I = d['i']
for t in range(0, len(I), 3):
    ids = I[t:t+3]
    ys = [d['v'][k][1] for k in ids]
    if all(abs(y-.011) < .002 for y in ys):  # disque de contact
        continue
    try:
        f = bm.faces.new([verts[k] for k in ids])
    except ValueError:
        continue
    for lp, k in zip(f.loops, ids):
        lp[uvl].uv = d['uv'][k]
        c = d['c'][k]; lp[col] = (c[0], c[1], c[2], 1)
    f[tete] = 1 if d['uv'][ids[0]][0] > 5.5 else 0
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0006)
for v in [v for v in bm.verts if not v.link_faces]: bm.verts.remove(v)
# Seule la toison est arrondie : la tête et les pattes gardent leur dessin.
def laine(c): return c[0] > .7 and c[1] > .55
bm.normal_update()
corps = [f for f in bm.faces if not f[tete] and all(laine(lp[col]) for lp in f.loops) and min(v.co.z for v in f.verts) > .26]
aretes = list({e for f in corps for e in f.edges})
bmesh.ops.subdivide_edges(bm, edges=aretes, cuts=2, smooth=1., use_grid_fill=True, use_smooth_even=True)
uvl = bm.loops.layers.uv['uv']; col = bm.loops.layers.color['col']; tete = bm.faces.layers.int['tete']
bm.normal_update()
# Toison : boucles sur les zones crème, hors tête et pattes.
dep = {}
for v in bm.verts:
    cs = [lp[col] for lp in v.link_loops]
    if not cs or not all(laine(c) for c in cs): continue
    if any(lp.face[tete] for lp in v.link_loops): continue
    z = v.co.z
    if z < .30: continue
    p = v.co * 34.
    b = .5 + .5 * noise.noise(p)
    boucle = .011 * (b ** 1.6) + .004 * noise.noise(v.co * 90.)
    dep[v] = v.normal * boucle * min(1., (z - .30) / .08)
for v, o in dep.items(): v.co += o
bmesh.ops.triangulate(bm, faces=bm.faces)
bm.normal_update()
out = {'v': [], 'n': [], 'uv': [], 'c': [], 'i': []}
for f in bm.faces:
    for lp in f.loops:
        v = lp.vert
        out['v'].append([v.co.x, v.co.z, -v.co.y])
        n = v.normal
        if f[tete] or not laine(lp[col]):
            if n.dot(f.normal) < .82: n = (n + f.normal).normalized()
        out['n'].append([n.x, n.z, -n.y])
        u = lp[uvl].uv
        ux = (6. + (u.x % 1.)) if f[tete] else min(u.x, 4.)
        out['uv'].append([ux, u.y])
        c = lp[col]
        # Laine : légère variation de ton dans les boucles.
        if laine(c) and not f[tete]:
            k = .93 + .1 * noise.noise(v.co * 21.)
            c = (c[0]*k, c[1]*k, c[2]*k*.98, 1)
        out['c'].append([c[0], c[1], c[2]])
        out['i'].append(len(out['i']))
json.dump(out, open(dst, 'w'))
print('triangles', len(out['i'])//3)
