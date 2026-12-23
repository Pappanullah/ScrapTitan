#!/usr/bin/env python3
# Misst eine gelieferte GLB gegen die Pflichtliste und schreibt eine Tabellenzeile fuer MODELLVERGLEICH.md (Stufe C).
# Aufruf: python3 -X utf8 tools/referenzen/lauf_messen.py <GLB> <TYPE> <ZielBreite> <ZielHoehe> <ZielTiefe> [Lauf-Name]
# TYPE: ENEMY | BOSS | TITAN | COMPANION. Ziel in Studs (aus PROMPT.md, Zeile TARGET SIZE).
import sys, os, json, re, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_messen as G  # nur load/acc/world werden benutzt; Aufrufschutz unten

BUDGET = {"ENEMY": 2500, "BOSS": 5000, "TITAN": 8000, "COMPANION": 3000}
CLIPS = ["idle", "walk", "alert", "attack", "attack2", "hit", "stun", "death", "respawn", "victory"]
GENERISCH = re.compile(r"(_or_|^part\d*$|^mesh\d*$|^node\d*$|^object\d*$|^group\d*$|^cube|^sphere|^cylinder)", re.I)

def main():
    p, typ = sys.argv[1], sys.argv[2]
    ziel = [float(x) for x in sys.argv[3:6]]
    name = sys.argv[6] if len(sys.argv) > 6 else os.path.basename(p)
    d, j, bo = G.load(p)
    laenge_ok = struct.unpack('<I', d[8:12])[0] == len(d) and d[:4] == b'glTF'
    nodes = j.get("nodes", [])
    tri = 0
    mesh_nodes = []
    for n in nodes:
        if "mesh" in n:
            mesh_nodes.append(n)
            for pr in j["meshes"][n["mesh"]]["primitives"]:
                if "indices" in pr:
                    tri += j["accessors"][pr["indices"]]["count"] // 3
    namen = [n.get("name", "") for n in nodes]
    eindeutig = len(set(namen)) == len(namen)
    generisch = [n.get("name", "") for n in mesh_nodes if GENERISCH.search(n.get("name", ""))]
    extras_ok = sum(1 for n in mesh_nodes if isinstance(n.get("extras"), dict) and "colour" in n["extras"] and "glow" in n["extras"])
    glow = sum(1 for n in mesh_nodes if isinstance(n.get("extras"), dict) and n["extras"].get("glow") is True)
    c0 = sum(1 for n in mesh_nodes if all("COLOR_0" in pr.get("attributes", {}) for pr in j["meshes"][n["mesh"]]["primitives"]))
    anims = [a.get("name", "") for a in j.get("animations", [])]
    fehlend = [c for c in CLIPS if c not in anims]
    root = [n for n in nodes if isinstance(n.get("extras"), dict) and "front" in n["extras"]]
    front = root[0]["extras"]["front"] if root else "?"
    tr, par = G.world(j)
    mn = [1e9] * 3
    mx = [-1e9] * 3
    for i, n in enumerate(nodes):
        if "mesh" not in n:
            continue
        t = tr(i)
        for pr in j["meshes"][n["mesh"]]["primitives"]:
            pos, cnt, _ = G.acc(d, j, bo, pr["attributes"]["POSITION"])
            for v in range(cnt):
                for k in range(3):
                    x = pos[v * 3 + k] + t[k]
                    mn[k] = min(mn[k], x)
                    mx[k] = max(mx[k], x)
    boxm = [round(mx[k] - mn[k], 2) for k in range(3)]
    abw = [round(100 * (boxm[k] - ziel[k]) / ziel[k], 1) for k in range(3)]
    boden = round(mn[1], 3)
    print("Datei:", name, "| Bytes", len(d))
    print("Dreiecke %d von %d | Teile %d | Namen eindeutig %s | generische Namen %d %s" % (tri, BUDGET[typ], len(mesh_nodes), eindeutig, len(generisch), generisch[:4]))
    print("Clips %d, fehlend %s | extras (colour+glow) %d von %d | Glow-Teile %d | COLOR_0 %d von %d | Blick %s" % (len(anims), fehlend, extras_ok, len(mesh_nodes), glow, c0, len(mesh_nodes), front))
    print("Dateilaenge laut Kopf stimmt:", laenge_ok)
    print("Box %s gegen Ziel %s: Abweichung Prozent %s | tiefster Punkt Y %s" % (boxm, ziel, abw, boden))
    ok = laenge_ok and max(abs(x) for x in abw) <= 2.0 and abs(boden) < 0.01 and tri <= BUDGET[typ] and eindeutig and not generisch and not fehlend and extras_ok == len(mesh_nodes) and c0 == len(mesh_nodes) and front == "-Z" and glow > 0
    print("| %s | %d | %d | %d | %s | %s | %s | %s |" % (name, tri, len(mesh_nodes), len(anims), "ja" if not generisch else "nein (%d)" % len(generisch), "ja" if extras_ok == len(mesh_nodes) else "nein", "ja" if glow > 0 else "NEIN (0 Glow)", "ALLES GRUEN" if ok else "ROT"))

if __name__ == "__main__":
    main()
