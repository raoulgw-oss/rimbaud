"""Profil, trois quarts et face en gros plan, avec cheveux. X = fichier de la tête, NOM = préfixe des images ; sert à comparer des versions."""
from chemins import *
from buste import *
P = preparer(); X = np.load(os.environ.get('X', ranger('tete_finale.npz')))['X']; E_ = int(os.environ.get('ECH', '10')); nom = os.environ.get('NOM', '_z')
scene(X, P, ech=E_, clarte=.22, gl=globes_argile(P, vise=(0, .17, 1))); argile_mat()
if os.environ.get('POIL', '1') == '1': cheveux_scene(); sous_poil(X, P)
bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value = (.30, .29, .27, 1)
VUES = {'p': (-90, -62, (0, 1.518, .108), (640, 800), 11500), 't': (-45, -25, (0, 1.518, .095), (640, 640), 9800), 'f': (0, -35, (0, 1.525, .08), (640, 640), 7600), 'n': (-90, -62, (0, 1.503, .142), (640, 480), 21000)}
for c in os.environ.get('VUES', 'pt'): g, l, o, t, f = VUES[c]; vue(ranger('%s%s.png' % (nom, c)), g, 0, t, o, f, ech=E_, lum=l)
