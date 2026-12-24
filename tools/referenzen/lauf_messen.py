#!/usr/bin/env python3
# Misst eine gelieferte GLB gegen die Pflichtliste (Stufe C). Als Modul: messen(pfad, typ, ziel) -> dict.
# CLI: python3 -X utf8 tools/referenzen/lauf_messen.py <GLB> <TYPE> <ZielB> <ZielH> <ZielT> [Name]
import sys, os, re, struct, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_messen as G

BUDGET = {"ENEMY": 2500, "BOSS": 5000, "TITAN": 8000, "COMPANION": 3000}
CLIPS = ["idle", "walk", "alert", "attack", "attack2", "hit", "stun", "death", "respawn", "victory"]
GLOW_HEX = {"FFF0A0", "3CC8FF", "FFB3B8", "F7F0C0", "9CFF3C", "FF4FD8", "FF7A1A", "7FE8FF", "FF3B4E", "B26BFF", "5CFFB0"}
GENERISCH = re.compile(r"(_or_|^part\d*$|^mesh\d*$|^node\d*$|^object\d*$|^group\d*$|^cube|^sphere|^cylinder)", re.I)


def messen(p, typ, ziel):
    d, j, bo = G.load(p)
    r = {"datei": os.path.basename(p), "bytes": len(d)}
    r["laenge_ok"] = d[:4] == b"glTF" and struct.unpack("<I", d[8:12])[0] == len(d)
    nodes = j.get("nodes", [])
    mesh_nodes = [n for n in nodes if "mesh" in n]
    tri = 0
    for n in mesh_nodes:
        for pr in j["meshes"][n["mesh"]]["primitives"]:
            tri += (j["accessors"][pr["indices"]]["count"] // 3) if "indices" in pr else 0
    namen = [n.get("name", "") for n in nodes]
    ex = lambda n: n.get("extras") if isinstance(n.get("extras"), dict) else {}
    r["dreiecke"], r["budget"] = tri, BUDGET[typ]
    r["teile"] = len(mesh_nodes)
    r["namen_eindeutig"] = len(set(namen)) == len(namen)
    r["generisch"] = [n.get("name", "") for n in mesh_nodes if GENERISCH.search(n.get("name", ""))]
    r["extras_ok"] = sum(1 for n in mesh_nodes if "colour" in ex(n) and "glow" in ex(n) and "part" in ex(n))
    glowteile = [n for n in mesh_nodes if ex(n).get("glow") is True]
    r["glow"] = len(glowteile)
    r["glow_falsch"] = [n.get("name", "") for n in glowteile if str(ex(n).get("colour", "")).lstrip("#").upper() not in GLOW_HEX]
    r["color0"] = sum(1 for n in mesh_nodes if all("COLOR_0" in pr.get("attributes", {}) for pr in j["meshes"][n["mesh"]]["primitives"]))
    anims = [a.get("name", "") for a in j.get("animations", [])]
    r["clips"] = len(anims)
    r["clips_fehlen"] = [c for c in CLIPS if c not in anims]
    root = [n for n in nodes if "front" in ex(n)]
    r["front"] = ex(root[0]).get("front", "?") if root else "?"
    r["root_id"] = ex(root[0]).get("id") if root else None
    r["root_unit"] = ex(root[0]).get("unit") if root else None
    tr, par = G.world(j)
    mn, mx = [1e9] * 3, [-1e9] * 3
    for i, n in enumerate(nodes):
        if "mesh" not in n:
            continue
        t = tr(i)
        for pr in j["meshes"][n["mesh"]]["primitives"]:
            pos, cnt, _ = G.acc(d, j, bo, pr["attributes"]["POSITION"])
            for v in range(cnt):
                for k in range(3):
                    x = pos[v * 3 + k] + t[k]
                    mn[k], mx[k] = min(mn[k], x), max(mx[k], x)
    r["box"] = [round(mx[k] - mn[k], 2) for k in range(3)]
    r["boden"] = round(mn[1], 3)
    if ziel:
        r["ziel"] = ziel
        r["abw_prozent"] = [round(100 * (r["box"][k] - ziel[k]) / ziel[k], 1) for k in range(3)]
    gruen = (r["laenge_ok"] and tri <= r["budget"] and r["namen_eindeutig"] and not r["generisch"] and not r["clips_fehlen"]
             and r["extras_ok"] == r["teile"] and r["color0"] == r["teile"] and r["front"] == "-Z" and r["glow"] > 0
             and not r["glow_falsch"] and r["root_id"] and r["root_unit"] == "1 = 1 stud" and abs(r["boden"]) < 0.01
             and (not ziel or max(abs(x) for x in r["abw_prozent"]) <= 2.0))
    r["gruen"] = bool(gruen)
    return r


def main():
    p, typ = sys.argv[1], sys.argv[2]
    ziel = [float(x) for x in sys.argv[3:6]]
    name = sys.argv[6] if len(sys.argv) > 6 else os.path.basename(p)
    r = messen(p, typ, ziel)
    print("Datei:", name, "| Bytes", r["bytes"], "| Dateilaenge stimmt:", r["laenge_ok"])
    print("Dreiecke %d von %d | Teile %d | Namen eindeutig %s | generisch %d %s" % (r["dreiecke"], r["budget"], r["teile"], r["namen_eindeutig"], len(r["generisch"]), r["generisch"][:4]))
    print("Clips %d, fehlend %s | extras %d von %d | Glow %d (falsche Hex %s) | COLOR_0 %d von %d | Blick %s | Wurzel-id %s" % (r["clips"], r["clips_fehlen"], r["extras_ok"], r["teile"], r["glow"], r["glow_falsch"], r["color0"], r["teile"], r["front"], r["root_id"]))
    print("Box %s gegen Ziel %s: Abweichung Prozent %s | tiefster Punkt Y %s" % (r["box"], ziel, r.get("abw_prozent"), r["boden"]))
    print("| %s | %d | %d | %d | %s | %s | %s |" % (name, r["dreiecke"], r["teile"], r["clips"], "ja" if not r["generisch"] else "nein (%d)" % len(r["generisch"]), "ja" if r["glow"] > 0 else "NEIN", "ALLES GRUEN" if r["gruen"] else "ROT"))


if __name__ == "__main__":
    main()
