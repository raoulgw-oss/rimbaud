"""blender-py docs/atelier/mouton/alleger.py /tmp/mouton_brut.npz /tmp/mouton.json [triangles]
Allège le mouton, puis relit normales, plis et poids d'animation sur les volumes exacts."""
import sys, os, json
import numpy as np, bpy, bmesh
import importlib.util
chemin = os.environ.get('MODELE', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'modeler.py'))
spec = importlib.util.spec_from_file_location('modele', chemin); M = importlib.util.module_from_spec(spec); spec.loader.exec_module(M)
args = [a for a in sys.argv[1:] if not a.endswith('.py') and a != '--']
src, dst = args[0], args[1]; cible = int(args[2]) if len(args) > 2 else 5600
d = np.load(src)
me = bpy.data.meshes.new('m'); me.from_pydata(d['v'].tolist(), [], d['f'].tolist()); me.update()
ob = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob
m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = cible / len(d['f']);
e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
e.calc_loop_triangles()
V = np.array([p.co[:] for p in e.vertices]); F = np.array([t.vertices[:] for t in e.loop_triangles])
def grad(f, p, h=.002):
    n = np.stack([f(p + np.eye(3)[k]*h) - f(p - np.eye(3)[k]*h) for k in range(3)], -1)
    return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
N = grad(M.tout, V)
V = V - N * M.tout(V)[:, None] * .8
sd = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
pli = np.clip(M.tout(V + N*.045)/.045, 0, 1)
patte = 1 - sd(-.004, .045, M.pattes(V)); patte *= sd(-.02, .03, M.tronc(V))*.999 + (V[:,1] < .3)*.001
patte = np.where(V[:,1] < .27, 1., patte)
# Le cou plie sur toute sa longueur, de l'épaule à la nuque.
le_long = (V[:,1]-.53)*.72 + (V[:,2]-.27)*.69
cou = np.minimum(M.cou(V), M.tete(V))
tete = sd(-.02, .22, le_long) * (1 - sd(.0, .05, cou))
corne = 1 - sd(.030, .036, V[:,1])
if hasattr(M, 'cornes'):
    k = 1 - sd(.001, .004, M.cornes(V)); corne = np.maximum(corne, k); tete = np.maximum(tete, k); patte *= 1-k
C = np.stack([pli, np.zeros(len(V)), corne], -1)
UV = np.stack([tete, patte], -1)
corps_f = len(F)
# Yeux ambrés à demi couverts par l'arcade.
OEIL = (np.array([0,.798,.540]) - M.CENTRE)[1:]*M.GROS + M.PORT[1:]
print('oeil', OEIL)
for s in (-1, 1):
    b = len(V); x = .02
    while M.tout(np.array([[s*x, *OEIL]]))[0] < 0: x += .0005
    c = np.array([s*(x-.0050), *OEIL]); L, K = 5, 8; pts = [c+[s*.0095,0,0]]
    for i in range(1, L):
        for k in range(K):
            a, t = np.pi*.62*i/(L-1), 2*np.pi*k/K
            pts.append(c + [s*.0105*np.cos(a), .0094*np.sin(a)*np.sin(t), .0116*np.sin(a)*np.cos(t)])
    pts = np.array(pts); T = [[b, b+1+k, b+1+(k+1)%K] for k in range(K)]
    for i in range(L-2):
        for k in range(K):
            q, r = b+1+i*K+k, b+1+i*K+(k+1)%K; T += [[q, q+K, r], [r, q+K, r+K]]
    V = np.vstack([V, pts]); nn = pts-c; N = np.vstack([N, nn/np.linalg.norm(nn, axis=1, keepdims=True)])
    F = np.vstack([F, T]); UV = np.vstack([UV, [[1., 0.]]*len(pts)])
    ce = np.linalg.norm((pts-c)[:, 1:], axis=1)/.0116
    C = np.vstack([C, np.stack([np.full(len(pts), .8), 1-.5*np.clip(ce,0,1), np.zeros(len(pts))], -1)])
# Le modèle allégé tourne dans un seul sens, les yeux aussi. Godot : face avant en sens horaire.
for a, z in ((0, corps_f), (corps_f, len(F))):
    t = np.cross(V[F[a:z,1]]-V[F[a:z,0]], V[F[a:z,2]]-V[F[a:z,0]])
    if (t*N[F[a:z]].sum(1)).sum() > 0: F[a:z] = F[a:z][:, [0,2,1]]
json.dump(dict(v=V.round(5).tolist(), n=N.round(4).tolist(), uv=UV.round(4).tolist(), c=C.round(4).tolist(), i=F.reshape(-1).tolist()), open(dst, 'w'))
print('sommets', len(V), 'triangles', len(F))
