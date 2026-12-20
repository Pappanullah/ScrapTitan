# Baut aus dem Prompt-Paket (03_gemini) kurze Arbeitsrunden: docs/ui-neubau/GEMINI/RUNDE_NN.md
# Aufruf: python3 -X utf8 tools/ui_runden_bauen.py
import re, json, os, glob
SRC = "docs/ui-neubau/03_gemini/"
OUT = "docs/ui-neubau/GEMINI/"
os.makedirs(OUT, exist_ok=True)
for old in glob.glob(OUT + "*"):
    os.remove(old)
MAG = "a perfectly flat, solid pure magenta background (#FF00FF) with no texture, no gradient, no noise, no shadow on the background and no glow outside the shapes"
PAINT = "a fully painted background filling the whole frame, no transparency"
pat = re.compile(r"### (.+?)\n\*\*Dateiname[^\n]*?`([^`]+)\.png`[^\n]*?\*\*Maße:\*\* ([^\n|]+)[^\n]*\n(?:(?!```)[^\n]*\n)*?```\n(.*?)```", re.S)
order = ["11_KNOEPFE", "14_ICONS_SET_A_WAEHRUNG_UND_RESSOURCEN", "15_ICONS_SET_B_WERKZEUGE_UND_AUSRUESTUNG",
         "16_ICONS_SET_C_AKTIONEN_UND_NAVIGATION", "17_ICONS_SET_D_BELOHNUNG_UND_SOZIALES", "18_ICONS_SET_E_KAMPF_UND_BOSS",
         "19_ICONS_SET_F_FORTSCHRITT_UND_SYSTEME", "12_KARTEN_SLOTS", "13_LEISTEN_ZAEHLER", "10_RAHMEN_UND_FENSTER",
         "21_LOGO_UND_SCHRIFTZUEGE", "23_EFFEKT_SPRITES", "20_HINTERGRUENDE_TEXTUREN", "22_THUMBNAIL_UND_SPIELICON"]
items = []
for key in order:
    f = glob.glob(SRC + key + ".md")[0]
    t = open(f, encoding="utf-8").read()
    for m in pat.finditer(t):
        title, name, canvas, block = m.group(1), m.group(2), m.group(3).strip(), m.group(4)
        if key.startswith("10_") and title.startswith("Fenster "):
            continue  # Fenster sind schon da
        if "Overlay" in title or "Funken kachelbar" in title:
            continue  # brauchen echte Durchsichtigkeit, spaeter
        if key.startswith(("20_", "22_")):
            block = block.replace(MAG, PAINT)
        items.append({"bereich": key, "titel": title, "name": name, "mass": canvas, "prompt": block})
PER = 20
runden = [items[i:i + PER] for i in range(0, len(items), PER)]
manifest = []
n = 0
for r, grp in enumerate(runden, 1):
    md = f"""# RUNDE {r:02d} von {len(runden):02d} ({len(grp)} Bilder)
**So geht es (immer gleich):**
1. Gemini oeffnen, **neuer Chat**.
2. Das Stilblatt hochladen: `docs\\ui-neubau\\04_ergebnisse\\00_stilblatt\\UI_Stil_Stilblatt_01_2048.png` (in das Textfeld ziehen).
3. Bild 01 unten: den Text im Kasten kopieren (Strg+C), in Gemini einfuegen (Strg+V), Enter.
4. Das Bild herunterladen und in den Ordner `docs\\ui-neubau\\04_ergebnisse\\eingang` legen. **Umbenennen ist NICHT noetig.** Wichtig: die Bilder der Reihe nach speichern (Bild 01 zuerst, dann 02 ...). Ich ordne sie spaeter nach Speicherzeit zu.
5. Weiter mit Bild 02 im selben Chat. Ist ein Bild falsch: schreibe in Gemini nur `Variation 2` und speichere NUR das gute.
6. Ist das Tageslimit erreicht: aufhoeren. Hake unten ab, was fertig ist. Morgen weiter, **gleicher Ablauf, neuer Chat**.
7. Am Ende der Runde (oder wenn Du aufhoerst) schreibe mir: `Runde {r:02d} liegt da, Bilder 01 bis NN`.

**Abhaken:** `[ ]` zu `[x]` aendern ist freiwillig, hilft Dir nur beim Merken.

"""
    for i, it in enumerate(grp, 1):
        n += 1
        md += f"## Bild {i:02d}: {it['titel']}\n- [ ] gemalt und gespeichert | Groesse: {it['mass']}\n\n```\n{it['prompt'].strip()}\n```\n\n"
        manifest.append({"nr": n, "runde": r, "bild": i, "name": it["name"], "titel": it["titel"], "mass": it["mass"], "bereich": it["bereich"]})
    open(OUT + f"RUNDE_{r:02d}.md", "w", encoding="utf-8").write(md)
json.dump(manifest, open(OUT + "manifest.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("Bilder:", n, "Runden:", len(runden))
