# Saeubert freigestellte Felder: entfernt Magenta-Saum an der Kante und legt eine einheitliche Tintenkontur (#14100C) darum.
# Aufruf: python3 -X utf8 veredeln_felder.py <praefix> <anzahl> <kontur_px>   (liest <praefix>_NN.png, schreibt <praefix>_NN_v.png)
import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
pre, n, kpx = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
INK = np.array([20, 16, 12])
for i in range(1, n + 1):
    t = np.asarray(Image.open('%s_%02d.png' % (pre, i)).convert('RGBA')).astype(int)
    solid = t[..., 3] > 0
    dist = ndi.distance_transform_edt(solid)
    edge = solid & (dist <= 3)
    rgb = t[..., :3].copy()
    mag = (rgb[..., 0] - rgb[..., 1] > 45) & (rgb[..., 2] - rgb[..., 1] > 30)   # Magenta-Stich
    fix = edge & mag
    rgb[fix] = INK
    # Aussenkontur: Maske um kpx erweitern, darunter Tinte
    pad = kpx + 2
    big = np.pad(solid, pad)
    grown = ndi.binary_dilation(big, structure=np.ones((3, 3)), iterations=kpx)
    out = np.zeros(big.shape + (4,), dtype='uint8')
    out[grown] = [*INK, 255]
    rgb_p = np.pad(rgb, ((pad, pad), (pad, pad), (0, 0)))
    out[np.pad(solid, pad)] = np.dstack([rgb_p, np.full(big.shape, 255)])[np.pad(solid, pad)].astype('uint8')
    Image.fromarray(out, 'RGBA').save('%s_%02d_v.png' % (pre, i))
print('fertig', n)
