"""Messung Paket A (Spielzeug-Stil). Aufruf: python3 -X utf8 messen_paket_a.py <bild.png> <chips|kugeln|knoepfe>
Gibt JSON-aehnliche Zahlen und PASS/FAIL je Pruefpunkt aus. Beweisstufe C (gerechnet)."""
import sys, json
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

NAVY = np.array([0x14, 0x13, 0x30])
CHIPS = {  # Spalte: (hell, mittel, tief)
    'rot': ('F86250', 'E4422E', '8D1F11'), 'orange': ('FFA341', 'F08A1E', '955007'),
    'gold': ('FFD240', 'F0BE1D', '957306'), 'limette': ('A0E85F', '86D441', '4E831E'),
    'gruen': ('6CDB55', '50C738', '297B19'), 'cyan': ('74D5FF', '55BFED', '297393'),
    'blau': ('41B5FF', '1D9DEF', '065D94'), 'violett': ('C551FD', 'AC2FE9', '671290'),
    'pink': ('FF78A6', 'EB598A', '922C4E')}
ORDER = list(CHIPS)


def hx(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)])


def felder(a, min_anteil=0.002):
    mag = (np.abs(a - np.array([255, 0, 255])).max(axis=2) <= 60)
    obj = ndi.binary_fill_holes(~mag)
    obj = ndi.binary_opening(obj, iterations=2)
    lab, n = ndi.label(obj)
    out = []
    for i, sl in enumerate(ndi.find_objects(lab), 1):
        m = lab[sl] == i
        if m.sum() < min_anteil * a.shape[0] * a.shape[1]:
            continue
        out.append(dict(box=(sl[1].start, sl[0].start, sl[1].stop - sl[1].start, sl[0].stop - sl[0].start), mask=m, sl=sl))
    out.sort(key=lambda f: (round((f['box'][1] + f['box'][3] / 2) / (a.shape[0] / 8)), f['box'][0]))
    return out, mag


def sortiere(f, spalten):
    zeilen = {}
    for x in f:
        zeilen.setdefault(round((x['box'][1] + x['box'][3] / 2) / (np.mean([q['box'][3] for q in f]) * 1.0)), []).append(x)
    res = []
    for k in sorted(zeilen):
        res += sorted(zeilen[k], key=lambda q: q['box'][0])
    return res


def rd(c): return '#%02X%02X%02X' % tuple(int(v) for v in c)


def dist(a, b): return float(np.abs(np.array(a, float) - np.array(b, float)).mean())


def messe(pfad, art):
    a = np.asarray(Image.open(pfad).convert('RGB')).astype(int)
    H, W, _ = a.shape
    f, mag = felder(a)
    f = sortiere(f, 9 if art == 'chips' else 4 if art == 'kugeln' else 3)
    soll = {'chips': 27, 'kugeln': 12, 'knoepfe': 9}[art]
    r = {'bild': pfad, 'groesse': (W, H), 'felder': len(f), 'felder_soll': soll}
    r['magenta_anteil_pct'] = round(mag.mean() * 100, 1)
    checks = []
    def chk(name, ok, wert): checks.append((name, bool(ok), wert))
    chk('Feldzahl', len(f) == soll, len(f))
    if not f:
        return r, checks
    ws = np.array([x['box'][2] for x in f]); hs = np.array([x['box'][3] for x in f])
    chk('gleiche Breite (<=3%)', (ws.max() - ws.min()) / ws.mean() <= 0.03, round((ws.max() - ws.min()) / ws.mean() * 100, 1))
    chk('gleiche Hoehe (<=3%)', (hs.max() - hs.min()) / hs.mean() <= 0.03, round((hs.max() - hs.min()) / hs.mean() * 100, 1))
    ar = float(np.mean(ws / hs))
    zielar = {'chips': 1.0, 'kugeln': 1.0, 'knoepfe': 3.0}[art]
    tol = {'chips': 0.03, 'kugeln': 0.03, 'knoepfe': 0.3}[art]
    chk('Seitenverhaeltnis %.1f' % zielar, abs(ar - zielar) <= tol * (1 if art == 'knoepfe' else zielar), round(ar, 3))
    # Raender: beruehrt das Feld den Bildrand (abgeschnitten)?
    rand = [x for x in f if x['box'][0] <= 1 or x['box'][1] <= 1 or x['box'][0] + x['box'][2] >= W - 1 or x['box'][1] + x['box'][3] >= H - 1]
    chk('nichts am Bildrand abgeschnitten', not rand, len(rand))
    detail = []
    for k, x in enumerate(f):
        bx, by, bw, bh = x['box']
        t = a[by:by + bh, bx:bx + bw]
        m = x['mask']
        cx, cy = bw // 2, bh // 2
        d = {'nr': k + 1, 'mitte': rd(t[cy - 2:cy + 3, cx - 2:cx + 3].reshape(-1, 3).mean(0))}
        # Kontur: zusammenhaengender Navy-Streifen vom Rand nach innen (links, rechts, oben; unten liegt die Lippe)
        dst = ndi.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]
        nav = (np.abs(t - NAVY).max(axis=2) <= 60) & m
        def lauf(v):
            v = list(v)
            st = 0
            while st < 4 and st < len(v) and not v[st]:  # Antialias-Rand ueberspringen
                st += 1
            n = 0
            for q in v[st:]:
                if q: n += 1
                else: break
            return n + (1 if n else 0)
        lim = int(0.2 * min(bw, bh))
        dicken = []
        for ys_ in (cy - 3, cy, cy + 3):
            row = nav[ys_]; xs_ = np.where(m[ys_])[0]
            if len(xs_) < 4: continue
            dicken += [lauf(row[xs_[0]:xs_[0] + lim]), lauf(row[xs_[-1] - lim + 1:xs_[-1] + 1][::-1])]
        for xs_ in (cx - 3, cx, cx + 3):
            col_ = nav[:, xs_]; ys2 = np.where(m[:, xs_])[0]
            if len(ys2) < 4: continue
            dicken.append(lauf(col_[ys2[0]:ys2[0] + lim]))
        d['kontur_pct'] = round(float(np.median(dicken)) / min(bw, bh) * 100, 1)
        # Glanz: weisse Flecken (>=225) im Inneren
        inner = m & (dst > 0.06 * min(bw, bh))
        wh = (t.min(axis=2) >= 225) & inner
        lab, n = ndi.label(wh)
        gross = [s for s in ndi.sum(wh, lab, range(1, n + 1)) if s >= 0.004 * max(inner.sum(), 1)] if n else []
        d['glanz_flecken'] = len(gross); d['glanz_pct'] = round(wh.sum() / max(inner.sum(), 1) * 100, 1)
        # Verlauf: Luminanz oberes Drittel gegen unteres (ohne Weiss und Kontur)
        lum = (0.2126 * t[..., 0] + 0.7152 * t[..., 1] + 0.0722 * t[..., 2]) / 255
        fill = inner & ~wh & ~nav
        ys = np.arange(bh)[:, None] * np.ones((1, bw))
        top = fill & (ys < bh * 0.35); bot = fill & (ys > bh * 0.65)
        if top.sum() > 30 and bot.sum() > 30:
            d['lum_oben_minus_unten'] = round(float(lum[top].mean() - lum[bot].mean()), 3)
        sat = (t.max(axis=2) - t.min(axis=2)) / np.maximum(t.max(axis=2), 1)
        d['saettigung'] = round(float(sat[fill].mean()), 2) if fill.sum() else 0
        d['rundheit_bw_bh'] = round(bw / bh, 3)
        detail.append(d)
    r['detail'] = detail
    kont = np.array([d['kontur_pct'] for d in detail])
    chk('Kontur 4 bis 8 Prozent (Chips/Knoepfe) bzw. 3 bis 8 (Kugeln)', ((kont >= (3 if art == 'kugeln' else 4)) & (kont <= 8)).mean() >= 0.9, round(float(kont.mean()), 1))
    gl = np.array([d['glanz_flecken'] for d in detail])
    if art != 'knoepfe':  # Knopf-Glanz sind halbtransparente Streifen: Sichtpruefung statt Weisswert
        chk('Hauptglanzfleck je Feld (1 bis 2 grosse Flecken)', (gl >= 1).mean() >= 0.9 and (gl <= 2).mean() >= 0.9, gl.tolist())
    if art == 'chips':
        abw = []
        for k, d in enumerate(detail):
            col, row = k % 9, k // 9
            if col < 9 and row < 3:
                abw.append(dist(hx(d['mitte'][1:]), hx(CHIPS[ORDER[col]][row])))
        r['farbabstand_chips'] = [round(v) for v in abw]
        chk('Chip-Farben <=40 vom Soll', (np.array(abw) <= 40).mean() >= 0.85, round(float(np.mean(abw)), 1))
    if art == 'knoepfe':
        lo = [d.get('lum_oben_minus_unten', 0) for d in detail]
        chk('Verlauf: oben mindestens 0,12 heller', (np.array(lo) >= 0.12).mean() >= 0.8, [round(v, 2) for v in lo])
    if art == 'kugeln':
        sa = np.array([d['saettigung'] for d in detail[:9]])
        chk('Saettigung Kugeln 1-9 im Mittel >=0,45', sa.mean() >= 0.45, round(float(sa.mean()), 2))
        chk('Kugel 11 dunkel (<=0,25)', detail[10]['saettigung'] is not None and (0.2126 * hx(detail[10]['mitte'][1:])[0] + 0.7152 * hx(detail[10]['mitte'][1:])[1] + 0.0722 * hx(detail[10]['mitte'][1:])[2]) / 255 <= 0.25 if len(detail) >= 11 else False, detail[10]['mitte'] if len(detail) >= 11 else None)
        chk('Kugel 10 hell (>=0,85)', (0.2126 * hx(detail[9]['mitte'][1:])[0] + 0.7152 * hx(detail[9]['mitte'][1:])[1] + 0.0722 * hx(detail[9]['mitte'][1:])[2]) / 255 >= 0.85 if len(detail) >= 10 else False, detail[9]['mitte'] if len(detail) >= 10 else None)
    return r, checks


if __name__ == '__main__':
    r, c = messe(sys.argv[1], sys.argv[2])
    print(json.dumps({k: v for k, v in r.items() if k != 'detail'}, indent=1, ensure_ascii=True))
    for n, ok, w in c:
        print(('PASS ' if ok else 'FAIL ') + n + '  ->  ' + str(w))
