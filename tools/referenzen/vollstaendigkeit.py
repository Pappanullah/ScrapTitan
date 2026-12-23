#!/usr/bin/env python3
# Vollstaendigkeitspruefung der Claude-Design-Pakete (Stufe C: Skript misst, ohne Bildurteil).
# Aufruf: python3 -X utf8 tools/referenzen/vollstaendigkeit.py [--md datei] [--json datei] [--cand cand.json]
import re, sys, json, os, glob
R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PK = os.path.join(R, "docs", "neubau-360", "modelle", "claude_design", "pakete")
V2 = os.path.join(R, "docs", "neubau-360", "gemini_auftraege", "nachbesserung2")

def ids(path, pat):
    t = open(os.path.join(R, path), encoding="utf-8").read()
    return re.findall(pat, t, re.M)

code = {
    "ENEMY": ids("src/shared/config/EnemyConfig.luau", r'^\t\tid = "([A-Za-z0-9_]+)"'),
    "BOSS": ids("src/shared/config/BossConfig.luau", r'^\t\tid = "([A-Za-z0-9_]+)"'),
    "COMPANION": ids("src/shared/config/PetConfig.luau", r'^\tpet\(\s*"([A-Za-z0-9_]+)"')
    or ids("src/shared/config/PetConfig.luau", r'pet\(\s*"([A-Za-z0-9_]+)"'),
    "TITAN_KLASSEN": sorted(set(ids("src/shared/config/TitanConfig.luau", r'"(MK\d_[A-Za-z0-9]+)"'))),
}
# Pets stehen nach "pet(" teils in der naechsten Zeile
t = open(os.path.join(R, "src/shared/config/PetConfig.luau"), encoding="utf-8").read()
code["COMPANION"] = re.findall(r'pet\(\s*"([A-Za-z0-9_]+)"', t)

pk = {}
for d in sorted(glob.glob(os.path.join(PK, "*", "*"))):
    if os.path.isdir(d):
        pk[os.path.basename(d)] = d
rows = []
typ_von = lambda o: "BOSS" if os.path.basename(o).startswith("Boss_") else "TITAN" if os.path.basename(o).startswith("Titan") else "COMPANION" if os.path.basename(os.path.dirname(o)).startswith("11_") else "ENEMY"
mangel = []
for name, d in pk.items():
    typ = typ_von(d)
    f = os.listdir(d)
    p = os.path.join(d, "PROMPT.md")
    txt = open(p, encoding="utf-8").read() if os.path.exists(p) else ""
    jpg = [x for x in f if x.lower().endswith((".jpg", ".png"))]
    chk = {
        "PROMPT": os.path.exists(p),
        "ANLEITUNG": "ANLEITUNG.md" in f,
        "Bilder>=1": len(jpg) >= 1,
        "TARGET_SIZE": bool(re.search(r"TARGET SIZE[^\n]*\d", txt)),
        "TYPE": ("TYPE: " + typ) in txt,
        "Teileliste": "BODY PARTS" in txt,
        "Teile_konkret": bool(re.search(r"BODY PARTS[^\n]*you name yourself", txt)) is False,
        "Glow": "GLOW PARTS" in txt,
        "Hex_Palette_je_Teil": bool(re.search(r"PALETTE[^\n]*#?[0-9A-F]{6}", txt)),
        "Budget": "Triangle budget" in txt,
        "Kein_Widerspruch_Toleranz": not ("within 5 percent" in txt and "within 2 percent" in txt),
        "Kein_attack1": "attack1" not in txt,
    }
    rows.append((typ, name, os.path.relpath(d, R).replace("\\", "/"), len(jpg), len(txt), chk))

# Code -> Paket
soll = {}
for typ in ("ENEMY", "BOSS", "COMPANION"):
    for i in code[typ]:
        soll[i] = typ
fehlt_paket = [i for i in soll if i not in pk]
waisen = [n for n in pk if n not in soll and not n.startswith("Titan")]
titan_pk = [n for n in pk if n.startswith("Titan")]

# v2-Prompts gegen Kandidaten
cand = []
cj = None
for a in sys.argv:
    if a.startswith("--cand="):
        cj = a[7:]
if cj and os.path.exists(cj):
    cand = json.load(open(cj, encoding="utf-8"))
v2 = {os.path.basename(x)[:-len("_v2.md")] for x in glob.glob(os.path.join(V2, "*_v2.md"))}
cand_namen = {c["datei"][:-4] for c in cand}
v2_fehlt = sorted(cand_namen - v2)
v2_ohne_kand = sorted(v2 - cand_namen)

# v2-Prompts: Pflichtinhalte
v2_mangel = []
for x in glob.glob(os.path.join(V2, "*_v2.md")):
    t = open(x, encoding="utf-8").read()
    w = len(re.findall(r"[A-Za-z]+", t))
    schl = "no text" in t.lower() or "no letters" in t.lower()
    hexn = len(re.findall(r"#?[0-9A-Fa-f]{6}\b", t))
    if w < 120 or not schl or hexn == 0:
        v2_mangel.append((os.path.basename(x), w, schl, hexn))

out = []
out.append("# Vollstaendigkeit (Skript tools/referenzen/vollstaendigkeit.py, Stufe C)\n")
out.append("Soll aus Code: Gegner %d, Bosse %d, Begleiter %d; Titan-Klassen im Code %d. Pakete: %d (Titanen %d).\n" % (len(code["ENEMY"]), len(code["BOSS"]), len(code["COMPANION"]), len(code["TITAN_KLASSEN"]), len(pk), len(titan_pk)))
out.append("- ID im Code ohne Paket: %s" % (fehlt_paket or "keine"))
out.append("- Paket ohne ID im Code (ohne Titanen): %s" % (waisen or "keine"))
out.append("- Titan-Pakete ohne ID im Code (Namen stammen aus Gemini-Bildern, nicht aus TitanConfig): %d" % len(titan_pk))
out.append("- v2-Prompts: %d vorhanden, %d Kandidaten, fehlen %d, ohne Kandidat %d" % (len(v2), len(cand), len(v2_fehlt), len(v2_ohne_kand)))
out.append("- v2-Prompts mit Mangel (unter 120 Woerter, keine No-text-Zeile oder kein Hex): %d" % len(v2_mangel))
out.append("\n## Pakete je Pruefpunkt (Anzahl erfuellt von %d)\n" % len(rows))
keys = list(rows[0][5].keys())
for k in keys:
    n = sum(1 for r in rows if r[5][k])
    out.append("- %s: %d von %d" % (k, n, len(rows)))
out.append("\n## Pakete mit Luecken\n")
out.append("| Typ | Paket | Bilder | PROMPT Zeichen | fehlt |")
out.append("|---|---|---|---|---|")
for r in rows:
    miss = [k for k, v in r[5].items() if not v]
    if miss:
        out.append("| %s | %s | %d | %d | %s |" % (r[0], r[1], r[3], r[4], ", ".join(miss)))
out.append("\n## v2 fehlt (%d)\n" % len(v2_fehlt))
out.append(", ".join(v2_fehlt))
txt = "\n".join(out) + "\n"
print(txt[:6000])
for i, a in enumerate(sys.argv):
    if a == "--md":
        open(sys.argv[i + 1], "w", encoding="utf-8", newline="\r\n").write(txt.replace("\n", "\r\n"))
    if a == "--json":
        json.dump({"fehlt_paket": fehlt_paket, "waisen": waisen, "v2_fehlt": v2_fehlt, "v2_mangel": v2_mangel}, open(sys.argv[i + 1], "w"), indent=1)
