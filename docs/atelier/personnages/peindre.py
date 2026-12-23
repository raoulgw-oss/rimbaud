"""Du rendu au portrait : touches de peinture (filtre de Kuwahara) plus larges au fond que sur le visage, puis 240 x 300."""
import sys
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import gaussian_filter, uniform_filter


def touches(I, r):
    m = [np.stack([uniform_filter(I[..., k], r + 1, origin=(oy, ox)) for k in range(3)], -1) for oy in (-(r // 2), r // 2) for ox in (-(r // 2), r // 2)]; L = I.mean(-1)
    v = [uniform_filter(L * L, r + 1, origin=(oy, ox)) - uniform_filter(L, r + 1, origin=(oy, ox)) ** 2 for oy in (-(r // 2), r // 2) for ox in (-(r // 2), r // 2)]
    return np.take_along_axis(np.stack(m), np.argmin(np.stack(v), 0)[None, ..., None], 0)[0]


I = np.asarray(Image.open(sys.argv[1]).convert('RGB').resize((720, 900), Image.LANCZOS)).astype(float) / 255; y, x = np.mgrid[:900, :720]
net = np.clip(1.6 - np.hypot((x - 350) / 210, (y - 330) / 300), 0, 1)[..., None]; P = touches(I, 2) * net + touches(I, 5) * (1 - net)
g = np.random.default_rng(1); toile = gaussian_filter(g.normal(size=(900, 720)), (1.2, .5)) + gaussian_filter(g.normal(size=(900, 720)), (.5, 1.2)); P = P * (1 + .028 * toile / toile.std())[..., None]
P = np.clip(P, 0, 1); P = P * (1 - .35) + .35 * P * P * (3 - 2 * P); P = P * np.array([1.01, 1., .97])
Image.fromarray((np.clip(P, 0, 1) * 255).astype('u1')).resize((240, 300), Image.LANCZOS).filter(ImageFilter.UnsharpMask(.8, 70, 0)).save(sys.argv[2])
