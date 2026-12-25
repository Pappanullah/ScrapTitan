# Misst Farbverlaeufe und Konturbreiten an den EIGENEN Vorlagen (00_eigene-vorlagen). Nur PIL und numpy.
# Aufruf: python3 -X utf8 messen_eigene_vorlagen.py   (schreibt messung_eigene_vorlagen.json neben das Skript)
from PIL import Image
import numpy as np, json, os
Z = os.path.join(os.path.dirname(__file__), '..', '..', '..', 'ui-referenzen', '00_eigene-vorlagen', 'zellen')
def load(n): return np.asarray(Image.open(os.path.join(Z, n)).convert('RGB')).astype(int)
def hexs(c): return '#%02X%02X%02X' % tuple(int(v) for v in c)
def grad(a, box):
    x0, y0, x1, y1 = box; r = a[y0:y1, x0:x1]; h = r.shape[0]
    def med(s, e): return np.median(r[int(h*s):max(int(h*e), int(h*s)+1)].reshape(-1, 3), axis=0)
    return {'oben': hexs(med(.0, .2)), 'mitte': hexs(med(.4, .6)), 'unten': hexs(med(.8, 1.0))}
# Regionen in Zellkoordinaten (1200x600), von Hand gesetzt
R = {
 '06_store-geld.png': {
  'tab_shop_orange': (410, 12, 512, 38), 'tab_home_tuerkis': (535, 14, 665, 44), 'tab_sell_lila': (688, 12, 792, 38),
  'band_store_blau': (400, 130, 780, 158), 'x_rot': (808, 131, 834, 156), 'karte_gruen': (375, 180, 590, 250),
  'knopf_gruen': (390, 260, 470, 280), 'panel_orange': (375, 340, 830, 380), 'innen_dunkelblau': (362, 300, 840, 318)},
 '02_daily-rewards.png': {
  'band_blau': (370, 188, 690, 214), 'knopf_skip_orange': (705, 190, 800, 210), 'x_rot': (810, 189, 838, 212),
  'karte_tag6_lila': (515, 290, 625, 340), 'karte_tag5_orange': (655, 290, 765, 340), 'claim_gruen': (525, 365, 620, 388)},
}
out = {}
for n, regs in R.items():
    a = load(n); out[n] = {k: grad(a, b) for k, b in regs.items()}
# Konturbreite: Anzahl dunkler Pixel (Helligkeit < 60) in Folge, von der Band-Oberkante aufwaerts / Spalte durch X-Knopf
a = load('06_store-geld.png'); lum = a.mean(axis=2)
col = lum[100:170, 600]; dark = (col < 70).astype(int)
runs = []; c = 0
for v in dark:
    if v: c += 1
    elif c: runs.append(c); c = 0
out['konturbreite_band_oben_px_in_1200er_zelle'] = runs
out['hinweis'] = 'Zellen sind 400x200 auf 1200x600 hochgerechnet (Faktor 3): Konturbreite durch 3 teilen fuer Originalpixel.'
json.dump(out, open(os.path.join(os.path.dirname(__file__), 'messung_eigene_vorlagen.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))
