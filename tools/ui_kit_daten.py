# Erzeugt src/client/ui/UiKitDaten.luau aus 05_fertig/neunteilung.json und hochladen.txt:
# Je Bild Groesse und 9-Slice-Rand (empfohlen). Icons haben keinen Rand. Nur Bilder aus der Upload-Liste.
import json, os
F = "docs/ui-neubau/05_fertig/"
sl = json.load(open(F + "neunteilung.json", encoding="utf-8"))
namen = [l.strip() for l in open(F + "hochladen.txt", encoding="utf-8") if l.strip()]
z = ["--!strict", "-- Erzeugt von tools/ui_kit_daten.py. Nicht von Hand aendern.", "-- Name -> { Breite, Hoehe, links, rechts, oben, unten }; Icons nur mit Breite und Hoehe.",
     "export type Eintrag = { number }", "", "local UiKitDaten: { [string]: Eintrag } = {"]
for n in namen:
    key = os.path.basename(n)[:-4]
    if n in sl:
        e = sl[n]; r = e["empfohlen"]
        z.append(f'\t["{key}"] = {{ {e["breite"]}, {e["hoehe"]}, {r["links"]}, {r["rechts"]}, {r["oben"]}, {r["unten"]} }},')
    else:
        from PIL import Image
        w, h = Image.open(F + n).size
        z.append(f'\t["{key}"] = {{ {w}, {h} }},')
z += ["}", "", "return table.freeze(UiKitDaten)", ""]
open("src/client/ui/UiKitDaten.luau", "w", encoding="utf-8", newline="\r\n").write("\n".join(z))
print(len(namen), "Eintraege")
