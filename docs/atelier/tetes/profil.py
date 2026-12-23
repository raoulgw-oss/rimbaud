"""Profil et trois quarts en gros plan. X = fichier de la tête, SORTIE = image ; sert à comparer deux versions."""
from chemins import *
from buste import *
P = preparer(); X = np.load(os.environ.get('X', ranger('tete_finale.npz')))['X']; E_ = int(os.environ.get('ECH', '10'))
scene(X, P, ech=E_, clarte=.22, gl=globes_argile(P, vise=(0, .17, 1))); argile_mat()
if os.environ.get('POIL', '1') == '1': cheveux_scene(); sous_poil(X, P)
bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value = (.30, .29, .27, 1)
V = [vue(ranger('_z%d.png' % i), g, 0, (700, 800), c, 9500, ech=E_, lum=l) for i, (g, l, c) in enumerate(((-90, -62, (0, 1.525, .09)), (-45, -25, (0, 1.525, .08))))]
S = Image.new('RGB', (1400, 800)); [S.paste(x, (700 * i, 0)) for i, x in enumerate(V)]; S.save(os.environ.get('SORTIE', ranger('profil.jpg')), quality=93)
