# Erzeugt die Liste "VOR DEM HOCHLADEN" (05_fertig/VOR_DEM_HOCHLADEN.md) und die Dateiliste fuer den Upload (05_fertig/hochladen.txt).
# Aufnahme nur, wenn ein Bild die Pruefung besteht (siehe AUSSCHLUSS und Rosa-Pruefung).
import glob, os, re
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
F = "docs/ui-neubau/05_fertig/"
# Gruende, warum ein Bild noch nicht hochgeladen wird
AUSSCHLUSS = {}  # Hilfe, Info, Warnung, QuestFragezeichen, QuestAusrufezeichen: vom Nutzer erlaubt (21.12.2026)
# Runde 07 bis 10: Teile, die nicht hochgeladen werden (Teilname -> Grund)
MUSTER = [
    ("Effekt_", "Effekt-Sheets: abgeschnittenes Raster und rosa Reste, kein Flipbook moeglich, neu erzeugen (NACHBESSERUNG_02 A)"),
    ("UI_Thumb_", "Thumbnails gehoeren auf die Roblox-Spielseite, nicht ins Spiel (Nutzer laedt sie dort selbst hoch)"),
    ("Logo_Fenster-Schild", "Text im Bild (Fenstername fest), Spiel hat eigene Titel in mehreren Sprachen (NACHBESSERUNG_02 B)"),
    ("Logo_Rang-Banderole", "Text im Bild, Rangnamen kommen aus dem Spiel (NACHBESSERUNG_02 B)"),
    ("Logo_Neu-Sticker", "Wort NEU im Bild, nicht uebersetzbar (NACHBESSERUNG_02 B)"),
    ("Hintergrund_Fenster-Hintergrund", "7 x 0,75 MB, noch kein Fenster baut darauf, kommt mit der Karten-Umstellung"),
    ("kachelbar", "Kacheln: noch kein Einbau geplant, nur Warnstreifen kommt mit"),
]
KACHEL_ERLAUBT = ("Warnstreifenkachelbar",)
MUSTER.append(("LogoVarianteB", "zweite Logo-Variante, keine Stelle im Spiel, Variante A reicht"))
# (Teil des Namens) -> (Zweck, Stelle im Code)
ORT = [
    ("UI_Knopf_", "Knopf mit 5 Zustaenden", "UiKit.button (ersetzt WindowKit.button, UiTheme.createButton)"),
    ("Kontrollkaestchen", "Haken-Kasten", "UiKit.toggle in SettingsWindow"),
    ("Umschalter", "Schalter an/aus", "UiKit.toggle in SettingsWindow"),
    ("Slot", "Slot-Rahmen (Seltenheit)", "UiKit.slot in IndexWindow, GearController (Werkstatt)"),
    ("BossKarte", "Boss-Karte", "UiKit.card in BossIntro/IndexWindow"),
    ("ZonenKarte", "Zonen-Zeile", "UiKit.card in ZoneMapWindow"),
    ("QuestKarte", "Aufgaben-Zeile", "UiKit.card in QuestWindow"),
    ("ShopAngebot", "Shop-Angebotskarte", "UiKit.card in ShopWindow"),
    ("Gamepass", "Gamepass-Zeile", "UiKit.card in ShopWindow (Passe)"),
    ("Saison", "Pass-Stufe", "UiKit.card in SeasonPassModal"),
    ("Rang", "Rang-Plakette/Zeile", "UiKit.card in Ranglisten-Tafel"),
    ("Sternreihe", "Stern-Anzeige", "UiKit.stars in IndexWindow"),
    ("Neu", "NEU-Markierung", "UiKit.badge in IndexWindow, ShopWindow"),
    ("Zaehler", "Zaehler-Plakette", "UiKit.badge (Benachrichtigungszahl)"),
    ("Mutation", "Mutations-Abzeichen", "UiKit.badge in IndexWindow"),
    ("UI_Leiste_", "Balken/Fuellung", "UiKit.bar in MainHud (Leben, XP, Titan), WindowKit.bar"),
    ("UI_Icon_", "Symbol 128 px", "ShopIcons.draw (Bild statt gezeichnet), UiKit.icon"),
]
def rosa(arr):
    a = arr[:, :, 3] > 0
    rand = ndi.binary_dilation(~a, iterations=6) & a
    r, g, b = [arr[:, :, i].astype(int) for i in range(3)]
    return int((rand & (r > g + 70) & (b > g + 50) & (r > b - 60)).sum())
zeilen, namen, ausg, gesamt = [], [], [], 0
for p in sorted(glob.glob(F + "*/*.png")):
    rel = os.path.relpath(p, F).replace("\\", "/")
    b = os.path.basename(p)
    if rel.split("/")[0] in ("10_RAHMEN_UND_FENSTER",) and False: continue
    im = Image.open(p)
    grund = AUSSCHLUSS.get(b)
    if not grund:
        for key, why in MUSTER:
            if key in b and not (key == "kachelbar" and any(k in b for k in KACHEL_ERLAUBT)):
                grund = why
    if not grund and "_Hover" in b:
        n = rosa(np.array(im.convert("RGBA")))
        if n > 60: grund = f"rosa Leuchtring bleibt am Rand ({n} Pixel), Hover muss neu"
    if grund:
        ausg.append((rel, grund)); continue
    kb = os.path.getsize(p) / 1024
    zweck = stelle = "?"
    for key, z, s in ORT:
        if key in b: zweck, stelle = z, s; break
    zeilen.append(f"| {rel} | {im.width}x{im.height} | {kb:.1f} | {zweck} | {stelle} |")
    namen.append(rel); gesamt += kb
with open(F + "VOR_DEM_HOCHLADEN.md", "w", encoding="utf-8") as f:
    f.write("# VOR DEM HOCHLADEN\n\nNichts davon ist hochgeladen. Hochgeladen wird erst nach dem Ja des Nutzers (\"Upload jetzt\").\n\n")
    f.write(f"**Gesamt: {len(namen)} Bilder, {gesamt/1024:.2f} MB (PNG auf der Platte).**\n\n")
    f.write("| Datei (unter 05_fertig) | Pixel | KB | Zweck | Stelle im Code |\n|---|---|---|---|---|\n")
    f.write("\n".join(zeilen) + "\n\n## Nicht in der Liste (warum)\n\n")
    f.write("\n".join(f"- {r}: {g}" for r, g in ausg) + "\n")
open(F + "hochladen.txt", "w", encoding="utf-8").write("\n".join(namen) + "\n")
print(len(namen), "Bilder", f"{gesamt/1024:.2f} MB", "| ausgeschlossen:", len(ausg))
for r, g in ausg[:40]: print(" -", r, g)
