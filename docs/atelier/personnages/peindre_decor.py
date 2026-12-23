"""Portrait d'un personnage du jeu dans son décor : silhouette tirée de la différence entre deux images, décor flou et peint large, figure réchauffée et peinte fin, puis 240 x 300.
python3 peindre_decor.py image.png portrait.png [vivacité des couleurs, 1 par défaut] [gamma de la figure, 0,84 par défaut : plus haut = plus sombre]"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import gaussian_filter, binary_erosion, binary_fill_holes, binary_opening
sys.argv, a = [sys.argv[0], sys.argv[1], '/dev/null'], sys.argv
src = (Path(__file__).parent / 'peindre.py').read_text().split("\nI = ")[0]; exec(src)

lire = lambda f: np.asarray(Image.open(f).convert('RGB').resize((720, 900), Image.LANCZOS)).astype(float) / 255
I = lire(a[1]); F = lire(a[1].replace('.png', '_fond.png'))
M = binary_fill_holes(binary_opening(np.abs(I - F).max(-1) > .012, iterations=1)); M = gaussian_filter(binary_erosion(M, iterations=2).astype(float), .9)[..., None]
y, x = np.mgrid[:900, :720]
fond = np.stack([gaussian_filter(F[..., k], 3.2) for k in range(3)], -1); fond = touches(fond, 6); fond = fond * (.80 + .12 * (y / 900))[..., None]
plis = I - np.stack([gaussian_filter(I[..., k], 9) for k in range(3)], -1)
visage = np.exp(-((x - 350) / 120) ** 2 - ((y - 380) / 150) ** 2)[..., None]
fig = np.clip(I + (.45 - .3 * visage) * np.clip(plis, -.08, .03), 0, 1); fig = fig ** (float(a[4]) if len(a) > 4 else .84) * np.array([1.10, .98, .93]); fig = fig / (1 + .22 * np.clip(fig - .62, 0, 1)); fig = fig * (1.06 - .26 * np.clip((x - 300) / 420, 0, 1) - .14 * np.clip((y - 560) / 340, 0, 1))[..., None]
vif = float(a[3]) if len(a) > 3 else 1.; gris = fig @ np.array([.3, .59, .11]); fig = gris[..., None] + (fig - gris[..., None]) * vif; fond = fond.mean(-1, keepdims=True) + (fond - fond.mean(-1, keepdims=True)) * (vif + 1) / 2
net = np.clip(1.7 - np.hypot((x - 350) / 190, (y - 380) / 260), 0, 1)[..., None]; fig = touches(fig, 2) * net + touches(fig, 4) * (1 - net)
P = fond * (1 - M) + fig * M; g = np.random.default_rng(1); toile = gaussian_filter(g.normal(size=(900, 720)), (1.2, .5)) + gaussian_filter(g.normal(size=(900, 720)), (.5, 1.2)); P = P * (1 + .017 * toile / toile.std())[..., None]
P = np.clip(P, 0, 1); P = P * .7 + .3 * P * P * (3 - 2 * P)
Image.fromarray((np.clip(P, 0, 1) * 255).astype('u1')).resize((240, 300), Image.LANCZOS).filter(ImageFilter.UnsharpMask(.8, 70, 0)).save(a[2])
