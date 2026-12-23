"""Nez et lèvres en très gros plan, sans cheveux : profil, trois quarts, face, dessous. NEZ = 0, 1, 1.5… ; SORTIE = image."""
from chemins import *
from rimbaud import *
from buste import *
P = preparer(); L = []; E_ = int(os.environ.get('ECH', '8'))
for k in [float(v) for v in os.environ.get('CRANS', '1').split(',')]:
    X = sculpter(P, .8, k); np.savez(ranger('nez_%g.npz' % k), X=X); scene(X, P, ech=E_, clarte=.22, gl=globes_argile(P, vise=(0, .17, 1))); argile_mat()
    bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value = (.30, .29, .27, 1)
    L.append([vue(ranger('_n%d.png' % i), g, h, (420, 480), (0, 1.508, .14 if g == -90 else .125), 13000, ech=E_, lum=l) for i, (g, h, l) in enumerate(((-90, 0, -62), (-45, 0, -25), (0, 0, -35), (-20, -28, -35)))])
S = Image.new('RGB', (1680, 480 * len(L))); [S.paste(x, (420 * i, 480 * j)) for j, l in enumerate(L) for i, x in enumerate(l)]; S.save(os.environ.get('SORTIE', ranger('nez.jpg')), quality=93)
