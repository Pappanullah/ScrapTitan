"""Erzeugt docs/neubau-360/GESAMTSAMMLUNG.md, LUECKENMATRIX.md und gemini_auftraege/*.md
aus dem Bildkatalog (00_BILDKATALOG.md) und den Dateien in roh/musterspiel.
Aufruf: python3 -X utf8 tools/gesamtsammlung.py   (liest nur, schreibt nur unter docs/neubau-360)"""
import os, re, collections

ROOT = "docs/neubau-360"
SRC = "docs/ui-neubau/04_ergebnisse/roh/musterspiel"
REL = "../ui-neubau/04_ergebnisse/roh/musterspiel"  # Links aus docs/neubau-360 heraus


def R(a, b=None):
    return set(range(a, (b if b else a) + 1))


# Bereich -> Regeln (Kategorie, Nummern). Erste passende Regel gewinnt, Reihenfolge = Reihenfolge hier.
AREAS = [
    ("Kontaktbogen", "Kontaktboegen (Sammelblaetter)", {"ART": {46, 70}, "BOSS": {110, 150}, "ITEM": {190}, "UI": {270}, "VFX": {230}}),
    ("Titel", "Titel, Marke, Ladebild", {"ART": R(1, 5) | {107}, "UI": {30, 47}}),
    ("Start", "Start und erste 5 Minuten (HUD)", {"UI": {6, 18, 19, 20, 27, 28, 29, 255, 256, 257}, "VFX": {96, 100, 101}}),
    ("Welt", "Welt und Inseln", {"ART": {7} | R(9, 13) | R(31, 45) | R(48, 69), "UI": {8, 66, 67}}),
    ("Kamera", "Kamera, Licht, Wetter", {"ART": R(224, 226), "VFX": {199}}),
    ("Schneiden", "Schneiden, Werkzeuge, Ausruestung", {"ITEM": {17} | R(151, 157) | {189}, "VFX": {97, 98}}),
    ("Beutel", "Beute, Beutel, Verkaufen, Geld", {"ITEM": R(179, 182) | {185, 188}, "UI": R(21, 24), "VFX": {99, 196, 207, 208}}),
    ("Shop", "Shop, Boosts, Eier, Style", {"UI": R(231, 235) | {247, 269}, "ITEM": {174, 186, 187}}),
    ("Upgrades", "Werkstatt, Upgrades, Talente", {"UI": {25, 238, 239}, "VFX": {160}}),
    ("Titan", "Titan", {"BOSS": R(71, 94) | R(102, 105), "UI": {95, 108, 109}}),
    ("Boss", "Bosse", {"BOSS": R(111, 146), "UI": R(147, 149), "VFX": {211, 212}}),
    ("Gegner", "Gegner", {"UI": {106}}),
    ("Begleiter", "Begleiter und Drohnen", {"CHAR": R(161, 176), "UI": {172, 177, 178, 248}, "VFX": {175}}),
    ("Figur", "Figur, Skins, Namensschilder", {"CHAR": {14, 15, 16, 158, 159}, "UI": {263}}),
    ("Belohnung", "Truhen, Level-Up, Belohnungen", {"UI": {26, 243, 244, 260}, "ITEM": {184}, "VFX": {209, 210}}),
    ("Aufgaben", "Aufgaben, Erfolge, Sammlung, Statistik", {"UI": {236, 237, 245, 246, 250, 261, 262}}),
    ("Soziales", "Soziales, Handel, Rangliste, Teamziel", {"UI": {62, 249, 251, 252, 253}}),
    ("System", "Optionen, Barrierefreiheit, Systemfenster, Rahmen", {"UI": {183, 227, 228, 229, 240, 241, 242, 254, 258, 259} | R(264, 268)}),
    ("Sound", "Sound (Datenblaetter)", {"SND": R(216, 223)}),
    ("Vfx", "Effekte (VFX)", {"VFX": R(191, 206) | {213, 214, 215}}),
]

# Stand je Bereich: (gebaut, Beweis, fehlt)
STAND = {
    "Kontaktbogen": ("-", "-", "REF_VFX_230 ist falsch beschriftet (Emoji-Stil, Noob-Figur, drei Dateien fehlen): nicht verwenden. Eigene Boegen: kontaktbogen/."),
    "Titel": ("Titel- und Ladebild nicht aus den Referenzen gebaut", "Mangel M-0497 (Ladebildschirm)", "Logo, Key-Art und Ladebild als eigene Zeichnung; App-Icon"),
    "Start": ("HUD Geld/Beutel, Kacheln, Schnittknopf vorhanden, flach; Level-Up-Banner gebaut", "ist_hud_start.jpg, levelup_nachher_pc.jpg (B)", "runde Hauptknoepfe (M-0501), Messing-Geldblock, Druck-Feder, Glanz, Ruhe-Animation"),
    "Welt": ("Inseln vorhanden, Quader-Deko; kein Wahrzeichen je Insel", "ist_start_titan.jpg (B)", "je Insel Wahrzeichen und 5 bewegte Dinge (Kenney zuerst), Bruecken, Kraene, Schiffe"),
    "Kamera": ("Kamera/Licht/Shake: nur Grundzustand; Schalter DisableCameraShake, LowVfxMode vorhanden", "Code (D)", "Kamerastufen (REF_ART_224), Shake-Stufen (225), Tageszeiten-Stimmung (226) als Spielfunktion"),
    "Schneiden": ("Schneiden und Werkzeuge vorhanden (CutFeelV2, Gear); Stufenbilder nicht gebaut", "Code (D)", "Aussehen der Werkzeuge je Stufe (151 bis 157), Schneid-Funken nach Storyboard 098"),
    "Beutel": ("Beutel, Verkaufen, Geldanzeige vorhanden", "ist_hud_start.jpg (B)", "Beute-Explosion nach 099, Muenzen-Regen, Verkauf-Storyboard 208 (Ton max 2/s)"),
    "Shop": ("Shop vorhanden, gleichfoermige Kacheln", "ist_shop.jpg (B)", "Hauptprodukt, Reiter nach 231 bis 235, Ei-Wahrscheinlichkeiten lesbar, Geraete-Layouts (269)"),
    "Upgrades": ("Werkstatt/Upgrades/Talente vorhanden (Alt-Stand)", "Code (D), kein Foto 23.12.", "Talentbaum nach 238 (239 widerspricht sich), Aufwerte-Effekt 160"),
    "Titan": ("Schwachstellen als Kugel/Scheibe/Pfeil; Schaden mit Rost, Rissen, Rauch; 20 Titan-Typen nur als Referenz", "schwachstellen_nachher_pc.jpg, titan_schaden_stufe0..3_pc.jpg (B)", "abfallende Teile, Luke bei 25 Prozent (093/094), Titan-Familie mit eigenen Modellen (Meshy gesperrt), Leiste 095"),
    "Boss": ("Boss lebt (Atmen, Auftakt, Phasen-Zittern), Geschosse, Bossleiste ohne doppelten Namen", "nachher_boss_bewegt.jpg, nachher_boss_geschoss.jpg, bossleiste_nachher_pc.jpg (B)", "12 Boss-Modelle, Arenen nach 113 bis 146, Phasenwechsel im Spiel pruefen (M-0514), Auftritt, Besiegt-/Beute-Fenster (148/149)"),
    "Gegner": ("Nahkampf und Spucker mit je 3 Angriffen, Treffer-Funken, Zerfall; 7 Typen mit 1 Angriff", "Messwerte (C/B), kein Foto", "Modellboegen fuer ALLE 41 Gegner (keine Referenz vorhanden), Telegraph-Posen, Gegnerleiste je Typfarbe"),
    "Begleiter": ("Begleiter vorhanden (Alt-Stand)", "Code (D)", "8 Begleiter-Modelle nach 161 bis 171, Fenster 177, Level-Up 178, Schluepfen 175"),
    "Figur": ("Standardfigur vorhanden", "Code (D)", "Figur-Stufen 158, Skins 159, Namensschilder 263"),
    "Belohnung": ("Level-Up-Banner mit Krone, Karte, Konfetti", "levelup_nachher_pc.jpg (B)", "Lichtsaeule, Funkenring, Figur, Fortschrittsbalken, offene Truhe (M-0535 bis 538), Truhen-Zeremonie 210, Tagesgeschenk 243/244"),
    "Aufgaben": ("Aufgaben/Sammlung/Erfolge/Statistik teils vorhanden (Alt-Stand)", "Code (D)", "Fenster nach 236 bis 262 neu zeichnen, Zaehler/Zustaende stimmig"),
    "Soziales": ("Handel/Freunde/Teamziel vorhanden (Alt-Stand)", "Code (D)", "Rangliste 249, Freunde 251, Teamziel 252, Handel 253 neu"),
    "System": ("Optionen, Schalter vorhanden; Toasts/Ansagen vorhanden", "Code (D)", "Optionen nach 240 bis 242, Emote-Rad (227, Gesichter ersetzen), Fotomodus 229, Wartung/Verbindung/Update 264 bis 268"),
    "Sound": ("vorhandene Audio-Assets (nur Asphalt-Liste)", "Code (D)", "Sound-Storyboards sind Datenblaetter mit erfundenen BPM/Tonarten: nur als Stimmung; Klang selbst: Nutzer muss hoeren"),
    "Vfx": ("Treffer-Funken, Zerfall, Konfetti, Rost/Risse; Pools <= 24", "siehe Fotos oben", "Poison/Ice/Fire/Lightning/Portale, Teleport, Hover, Drohne als echte Effekte"),
}

# Lueckenmatrix: Bereich -> (Gesamt, Detail, Zustaende, Handy, Animation, Sound, Icons, Modell3seiten) mit ja / teils / fehlt
SPALTEN = ["Gesamt", "Detail", "Zustaende", "Handy", "Ablauf", "Sound", "Icons", "Modell 3 Seiten"]
MATRIX = {
    "Titel": ["ja", "teils", "-", "fehlt", "-", "-", "ja", "-"],
    "Start": ["ja", "ja", "teils", "ja", "ja", "fehlt", "teils", "-"],
    "Welt": ["ja", "ja", "-", "fehlt", "teils", "fehlt", "-", "teils"],
    "Kamera": ["ja", "-", "ja", "fehlt", "teils", "-", "-", "-"],
    "Schneiden": ["ja", "ja", "ja", "fehlt", "ja", "fehlt", "ja", "teils"],
    "Beutel": ["ja", "ja", "teils", "fehlt", "ja", "fehlt", "ja", "-"],
    "Shop": ["ja", "ja", "fehlt", "teils", "-", "-", "teils", "-"],
    "Upgrades": ["ja", "teils", "fehlt", "fehlt", "teils", "-", "fehlt", "-"],
    "Titan": ["ja", "ja", "ja", "fehlt", "ja", "fehlt", "-", "teils"],
    "Boss": ["ja", "ja", "ja", "fehlt", "ja", "fehlt", "-", "ja"],
    "Gegner": ["FEHLT", "FEHLT", "FEHLT", "fehlt", "FEHLT", "fehlt", "fehlt", "FEHLT"],
    "Begleiter": ["ja", "ja", "teils", "fehlt", "teils", "fehlt", "teils", "ja"],
    "Figur": ["ja", "teils", "-", "-", "-", "-", "-", "ja"],
    "Belohnung": ["ja", "ja", "teils", "fehlt", "ja", "fehlt", "teils", "-"],
    "Aufgaben": ["ja", "ja", "teils", "fehlt", "-", "-", "teils", "-"],
    "Soziales": ["ja", "ja", "teils", "fehlt", "-", "-", "-", "-"],
    "System": ["ja", "ja", "teils", "teils", "-", "fehlt", "teils", "-"],
    "Sound": ["-", "-", "-", "-", "ja", "ja", "-", "-"],
    "Vfx": ["ja", "ja", "-", "fehlt", "ja", "fehlt", "-", "-"],
}

STIL = (
    "Bright, saturated, toy-like cartoon game art for a Roblox-style game, thick dark-brown outlines, "
    "soft glossy highlights, copper / brass / sky-blue / orange palette, riveted steampunk scrap-robot look, "
    "clean flat background, consistent proportions, no photorealism. "
    "Do NOT draw any text, letters, numbers, logos, watermarks or emojis anywhere in the image "
    "(use empty plain shapes where a label would go). No resemblance to any existing game, brand or character. "
    "Draw hands, feet and mechanical joints cleanly, no duplicated limbs, no cut-off edges, everything fully inside the frame."
)

ZONEN = [
    ("Wueste (Zahnrad-Wueste)", ["Sandflitzer (SandSkitter): schneller Laeufer, flach, sechs Beine", "Zahnrad-Kaefer (CogBeetle): schwerer Panzer-Kaefer mit Zahnrad-Rueckenschild", "Sprungfeder (SpringJumper): Roboter auf grosser Sprungfeder", "Staubwirbel (DustDevilBot): kreiselnder Rammbock-Roboter", "Uhrwerk-Heiler (ClockMender): kleiner Heiler mit Uhrwerk und Reparaturarm", "Blechflitzer: kleiner flinker Fang-Roboter aus Blech (Hilfsgegner, flieht)"]),
    ("Saeure-Moor", ["Schlammkriecher (SludgeCrawler): Schwarm-Wurm aus Schlamm und Rohr", "Saeurespucker (AcidSpitter): Tank-Roboter mit Saeure-Kanone", "Moor-Lauerer (BogLurker): im Schlamm versteckter Roboter mit Augen", "Giftbluete (ToxicBloom): mechanische Blume mit Giftkelch", "Schlamm-Dieb (MudThief): kleiner Dieb-Roboter mit Beutesack"]),
    ("Eisfabrik", ["Frost-Drohne (FrostDrone): schwebende Drohne mit Eiskristall", "Eiszapfen-Turm (IcicleTurret): fester Turm der Eiszapfen schiesst", "Rutsch-Bot (SkidBot): Roboter auf Kufen, rammt", "Schnee-Golem (SnowGolem): grosser Golem aus Schnee und Blech"]),
    ("Lava-Schmiede", ["Glut-Kobold (EmberImp): kleiner flinker Dieb mit Glutkern", "Lava-Schnecke (LavaSlug): Schnecke mit Lava-Haus", "Amboss-Brocken (AnvilBrute): schwerer Schmied-Brocken mit Amboss-Kopf", "Funken-Schwarm (SparkSwarm): Schwarm kleiner Funken-Kugeln"]),
    ("Wolken-Inseln", ["Drachen-Drohne (KiteDrone): Drohne wie ein Papierdrachen, huepft in der Luft", "Wolken-Schuetze (CloudSniper): Scharfschuetzen-Roboter auf Wolke", "Ballon-Bomber (BalloonBomber): Ballon mit Bombe", "Wind-Geist (WindWisp): schwebender Wirbel-Heiler"]),
    ("Abgrund-Wrack (Tiefsee)", ["Angler-Bot (AnglerBot): Tiefsee-Angler mit Lampe", "Qualle (JellyDrifter): schwebende Qualle mit Kabel-Tentakeln", "Panzer-Krabbe (CrabTank): schwere Krabbe mit Panzerplatten", "Blitz-Aal (EelSnapper): Aal der rammt", "Tinten-Spucker (InkSpitter): Tintenfisch-Roboter", "Perlen-Dieb (PearlThief): kleiner Muschel-Dieb"]),
    ("Neon-Spielplatz", ["Glitch-Bot (GlitchBot): flackernder Springer", "Laser-Posten (LaserSentry): Turm mit Laser", "Spiegel-Roboter (MirrorDouble): verfolgt, spiegelblank", "Tarn-Schleicher (CamoStalker): halb durchsichtiger Schleicher", "Sani-Drohne (DroneMedic): Heiler-Drohne mit Kreuz-Form aus Pflaster (kein Kreuz-Symbol)", "Neon-Bandit (ScrapBandit): Dieb mit Neon-Maske"]),
    ("Reaktorkern", ["Kern-Waechter (CoreGuard): schwerer Waechter mit Reaktor-Brust", "Plasma-Geist (PlasmaWisp): schwebender Heiler aus Plasma", "Schmelz-Brocken (MeltdownBrute): glutroter Brocken", "Splitter-Schwarm (ShardSwarm): Schwarm scharfer Splitter", "Brennstab-Ramme (RodCharger): Rammbock aus Brennstaeben", "Fusions-Huepfer (FusionHopper): Springer mit Fusionskugel"]),
]


def lese_katalog():
    rows = {}
    for p in ("00_BILDKATALOG.md",):
        for line in open(os.path.join(ROOT, p), encoding="utf-8"):
            if line.startswith("| REF_"):
                c = [x.strip() for x in line.strip().strip("|").split("|")]
                rows[c[0]] = c
    return rows


def key(name):
    m = re.match(r"REF_([A-Z]+)_(\d+)", name)
    return m.group(1), int(m.group(2))


def bereich_von(name):
    cat, n = key(name)
    for aid, _, rules in AREAS:
        if n in rules.get(cat, ()):
            return aid
    return "Sonstiges"


def main():
    files = sorted(f for f in os.listdir(SRC) if f.lower().endswith((".png", ".jpg", ".jpeg")))
    kat = lese_katalog()
    groups = collections.defaultdict(list)
    for f in files:
        groups[bereich_von(f)].append(f)
    titles = {a[0]: a[1] for a in AREAS}
    titles["Sonstiges"] = "Sonstiges (keinem Bereich zugeordnet)"

    # Zahlen
    cats = collections.Counter(key(f)[0] for f in files)
    mit_text = sum(1 for f in files if f in kat and re.search(r"[Tt]ext", kat[f][-1] if len(kat[f]) < 8 else kat[f][5]))
    eignung = collections.Counter()
    slop = collections.Counter()
    for f in files:
        c = kat.get(f)
        if c and len(c) >= 8:
            eignung[c[6][:1]] += 1
            slop[c[7].split()[0].strip(":,").lower()] += 1
    nicht = [f for f in files if f in kat and "NICHT VERWENDEN" in " ".join(kat[f])]

    out = []
    w = out.append
    w("# Gesamtsammlung: alle Referenzbilder von SCRAP TITAN (Stand 23.12.2026)\n")
    w("Erzeugt mit `tools/gesamtsammlung.py` aus `00_BILDKATALOG.md` und dem Ordner `docs/ui-neubau/04_ergebnisse/roh/musterspiel`. Die Bilder selbst sind per .gitignore NICHT in Git (Backup-Risiko, siehe `00_BACKUP_VORSCHLAG.md`); Mini-Ansichten stehen in `kontaktbogen/` (in Git).\n")
    w("Grundsatz: Referenzen sind Inspiration, keine Bauteile. Nichts wird 1:1 als Bild eingebaut; jedes Fenster, Symbol und Modell wird nach dem Stilvertrag (`02_STILVERTRAG.md`) selbst gezeichnet oder gebaut.\n")
    w("## Zahlen\n")
    w(f"- Bilder: **{len(files)}** (69 Megabyte, keine doppelten Hashes, Nummern 1 bis 270 lueckenlos). Je Kategorie: " + ", ".join(f"{k} {v}" for k, v in sorted(cats.items())) + ".")
    w(f"- Katalogisiert: {sum(1 for f in files if f in kat)} von {len(files)}. Nicht verwenden: {len(nicht)} ({', '.join(nicht) if nicht else '-'}); dazu REF_VFX_230 (falsch beschrifteter Kontaktbogen, Eignung C).")
    w(f"- Eignung der 69 neuen Bilder: A (direkt nachbaubar) {eignung['A']}, B (nur Idee) {eignung['B']}, C (nicht verwenden) {eignung['C']}. Fuer die 201 aelteren Bilder gibt es diese Spalte nicht (offen, Aufgabe fuer den Bildkritiker).")
    w(f"- AI-Slop-Risiko der 69 neuen Bilder: niedrig {slop['niedrig']}, mittel {slop['mittel']}, hoch {slop['hoch']}.")
    w("- Eignung C (nicht verwenden): "+", ".join(f for f in files if f in kat and len(kat[f])>=8 and kat[f][6][:1]=="C")+".")
    w("- **Groesste Luecke: 41 Gegner, 0 Modellboegen** (nur das Buch-Fenster `UI_106`). Dazu: kein Bild fuer Handy-Zustaende der Fenster, keine Rueckenansicht der Titanen, keine Icon-Raster.\n")
    w("## Ueberblick nach Spielbereichen (Reihenfolge nach Wirkung in den ersten 5 Minuten)\n")
    w("| Bereich | Bilder | Gebaut | Beweis | Fehlt |")
    w("|---|---|---|---|---|")
    for aid, titel, _ in AREAS:
        s = STAND.get(aid, ("", "", ""))
        w(f"| {titel} | {len(groups[aid])} | {s[0]} | {s[1]} | {s[2]} |")
    if groups["Sonstiges"]:
        w(f"| Sonstiges | {len(groups['Sonstiges'])} | | | {', '.join(groups['Sonstiges'])} |")
    w("")
    w("## Bilder je Bereich (Links)\n")
    for aid, titel, _ in AREAS:
        fl = groups[aid]
        w(f"### {titel} ({len(fl)})")
        w(", ".join(f"[{key(f)[0]}_{key(f)[1]:03d}]({REL}/{f})" for f in fl))
        w("")
    w("## Kontaktboegen (zum schnellen Blick)\n")
    for f in sorted(os.listdir(os.path.join(ROOT, "kontaktbogen"))):
        w(f"- [{f}](kontaktbogen/{f})")
    w("")
    open(os.path.join(ROOT, "GESAMTSAMMLUNG.md"), "w", encoding="utf-8", newline="\r\n").write("\n".join(out) + "\n")

    # Lueckenmatrix + Auftraege
    jobs = []  # (prio, kat, zielname, zweck, prompt)
    nr = 271

    def job(prio, cat, name, zweck, prompt):
        nonlocal nr
        jobs.append((prio, f"REF_{cat}_{nr}_{name}", zweck, prompt))
        nr += 1

    for zone, liste in ZONEN:
        z = re.sub(r"[^A-Za-z]", "", zone.split("(")[0].replace("ue", "ue"))
        beschr = "; ".join(liste)
        job(1, "BOSS", f"Gegner_{z}_Modellbogen",
            f"Modellbogen fuer die Gegner der Zone {zone}: Vorlage fuer Blender-Modelle und die Gegnerleisten-Farbe.",
            f"Model sheet for the small enemy robots of the zone '{zone}' of a toy-like scrap-robot action game. One sheet, {len(liste)} enemies, each enemy shown three times in a row: front view, side view, back view, plus one extra small drawing of the attack wind-up pose (body crouched or arm raised, readable from far away). Enemies: {beschr}. Each enemy has a clearly different silhouette and one dominant accent colour. Neutral grey-blue sheet background, soft floor shadow under each figure. Height of every enemy about the same on the sheet so scale is comparable. {STIL}")
    job(1, "VFX", "Gegner_Angriffsauftakt_Nahkampf",
        "Storyboard der drei Nahkampf-Angriffe (Schlag, Bodenschlag, Ausfallschritt) fuer die Telegraph-Gestaltung.",
        f"Storyboard sheet with three rows of four panels each, showing a heavy toy-like scrap robot with a big hammer arm performing three melee attacks: row 1 overhead strike, row 2 ground slam with a round shockwave ring on the floor, row 3 lunge dash with a straight warning line on the floor. Each row: wind-up pose (body crouches), hit moment (impact burst of sparks and dust), recovery (robot slightly stunned), warning marking on the floor drawn as a simple translucent orange shape that exactly matches the area that will be hit. Same robot in all panels. {STIL}")
    job(1, "VFX", "Gegner_Angriffsauftakt_Spucker",
        "Storyboard der drei Fernkampf-Angriffe (Einzel, Salve, Grosswurf).",
        f"Storyboard sheet with three rows of four panels, one toy-like acid-spitting robot with a tank on its back. Row 1 single glob: aim, spit, glob flying in an arc, splash. Row 2 triple volley: three globs flying in a fan, three small circle warnings on the floor, three splashes. Row 3 big lob: robot leans back, huge glob flying high, one large circle warning, big splash with puddle. Warnings are plain translucent green discs on the floor matching the splash size. {STIL}")
    job(1, "VFX", "Gegner_Treffer_Tod",
        "Treffer-Reaktion und Zerfall in Teile (Gegner geht kaputt) als Effekt-Vorlage.",
        f"Effect storyboard in a 2 by 4 grid: top row a small enemy robot being hit (flash white, small orange sparks, body jolts back, a dent appears), bottom row the same robot dying (cracks, parts fly apart in 6 to 8 chunky pieces with small smoke puffs, coins pop out, empty floor with a small glow). Chunky parts, readable at small size. {STIL}")
    job(2, "BOSS", "Titan_Rueckseite_Detail",
        "Titan von hinten und von oben: Rueckenluke, Auspuffrohre, Schwachstellen-Kerne (keine Rueckansicht vorhanden).",
        f"Model sheet of the large copper kraken titan robot (octopus-like, big yellow lens eyes, chest core, eight segmented arms) shown from the back, from above (top-down) and a close-up of the back hatch with three glowing weak-point cores and exhaust pipes. Glowing cores are round and clearly separated from the body so a player can spot them. {STIL}")
    job(2, "BOSS", "Titan_Teile_fallen_ab",
        "Schadensfolge mit abfallenden Teilen und Luke bei 25 Prozent in sechs Bildern.",
        f"Storyboard of six panels, same large copper kraken titan robot at 100, 80, 60, 40, 25 and 10 percent health: first rust and cracks, then one arm segment falls off, then armor plates loosen, at 25 percent a chest hatch opens and a glowing core is exposed, at 10 percent heavy smoke and sparks. The camera and the titan pose are identical in all panels so differences are easy to see. {STIL}")
    job(2, "BOSS", "Boss_Portraets_Raster",
        "Zwoelf Boss-Kopf-Portraets als Raster (Leistensymbol, Schild, Namensschilder; die elf ungetesteten Boss-Koepfe).",
        f"A 4 by 3 grid of round portrait medals, each showing the head of one of twelve different big boss robots of a scrap-robot game: kraken, clockwork sphinx, swamp mother, frost foreman, magma smith, storm admiral, bell leviathan, grid warden, core sovereign, sky whale, gold colossus, slag heart. Each medal has a thick dark outline, a brass frame ring and a different background colour. Faces readable at 64 pixels. Leave the area below each medal empty for a label. {STIL}")
    job(2, "BOSS", "Boss_Auftritt_Storyboard",
        "Auftrittsszene eines Bosses (Boden bricht, Boss steigt auf, Gebruell, Leiste erscheint).",
        f"Storyboard in 6 panels of a big boss robot entering its arena: ground cracks and bubbles, boss arm bursts out, boss rises, camera pulls back to full body, boss roars with a visible shockwave ring and sparks, arena lights switch on. Same boss and same camera style in all panels. Empty rectangle at the top of the last panel for a health bar. {STIL}")
    job(3, "UI", "Zustaende_leer_gesperrt_fehler",
        "Leere, gesperrte und Fehler-Zustaende fuer Fenster, Karten, Knoepfe, Zaehler (Stilprobe-Vorlage).",
        f"UI state sheet for a toy-like game, 5 columns by 4 rows: columns default, pressed, disabled-locked (grey with a drawn padlock), empty (dashed outline, no content), error (red outline, small drawn warning triangle). Rows: round main button, wide button, item card, counter pill. Use empty plain shapes where text or numbers would be. Brass and navy panel look with thick dark outlines, gloss highlight on top. {STIL}")
    job(3, "UI", "Handy_HUD_Kampf_Querformat",
        "Handy-HUD im Kampf (Querformat, mit Daumenzonen) fuer die runden Knoepfe.",
        f"Mobile game screen mockup in landscape 19.5 to 9: left thumb zone with a round joystick circle, right thumb zone with one big round cut button and one smaller round jump button, small round buttons above them, brass money block top-left, a slim health bar top-center with an empty rectangle for the title, no other clutter, a small robot character in the middle of a colourful scrap island with a titan in the background. Show the minimum touch size by making every button at least as big as a thumb. {STIL}")
    job(3, "UI", "Handy_Fenster_Shop_Querformat",
        "Handy-Fassung des Shops mit grossen Tippflaechen.",
        f"Mobile landscape mockup of a shop window: left a vertical tab column with 5 round tabs (drawn symbols only, no text), centre a 3 by 2 grid of big product cards with price pills, right a detail card of the selected product with a large green buy button. Large tappable areas, thick outlines, brass frame, navy panel. {STIL}")
    job(3, "UI", "Icon_Raster_Werkzeuge_Ressourcen",
        "Gezeichnete Symbolsets (Werkzeuge, Ressourcen, Status) als Raster fuer den UI-Baukasten.",
        f"Icon sheet 6 by 6 on a plain light background: 36 chunky toy-like game icons each inside a rounded square, each a single bold object with thick dark outline: cutter blade, hammer, jetpack, hoverboard, boots, helmet, gloves, backpack, gear, bolt, screw, copper coil, battery core, gold coin, coin stack, gem, key, ticket, chest closed, chest open, egg, potion bottle, shield, heart, star shape, lightning bolt, snowflake, flame, droplet, skull-free warning triangle, lock, magnet, drone, crown, medal, map pin. Every icon readable at 48 pixels, same lighting and outline weight. {STIL}")
    job(3, "UI", "Icon_Raster_Reiter_Status",
        "Reiter- und Status-Symbole (Aufgaben, Rangliste, Freunde, Optionen).",
        f"Icon sheet 6 by 4 of round tab icons in brass rings: tasks list, trophy, friends (two simple heads), settings gear, sound speaker, graphics monitor, language globe, calendar gift, collection book, stats bars, titles tag, trade arrows, camera, emote face-less mask, pets paw, talents tree, quest scroll, mail envelope, bell, timer, home, map, shop bag, wrench. Bold readable silhouettes, same style as a toy game. {STIL}")
    job(4, "ART", "Insel_Wahrzeichen_Sheet_1",
        "Wahrzeichen von vier Inseln (Wueste, Moor, Eis, Lava), die man von weitem sieht.",
        f"Concept sheet of four landmark structures, one per island, each shown on a small floating island so they are visible from far away: gear desert (giant half-buried cog tower with a spinning gear), acid swamp (huge rusty pipe with green steam and a toxic flower on top), ice factory (tall frozen smokestack tower with icicles and a blue lamp), lava forge (giant anvil statue with a glowing furnace mouth and a chimney). Give each landmark a unique tall silhouette and mark three small parts that can move (spinning gear, rising steam, swinging lamp). {STIL}")
    job(4, "ART", "Insel_Wahrzeichen_Sheet_2",
        "Wahrzeichen von vier Inseln (Himmel, Tiefsee, Neon, Reaktor).",
        f"Concept sheet of four landmark structures, one per island, each on a small floating island: sky archipelago (huge airship dock tower with propeller windmills), abyss wreck (half-sunk ship with a glowing lighthouse and fish-shaped signs), neon playground (giant neon ferris-wheel gate with a pixel arch), reactor core (glowing reactor dome with cooling towers and orbiting rings). Unique tall silhouettes, three small movable parts marked on each. {STIL}")
    job(4, "ART", "Bewegte_Dinge_je_Insel",
        "Fuenf bewegte Details je Insel (Vorlage fuer WorldAnimator).",
        f"Sheet showing, for each of 8 islands in a row of 8 columns, 5 small animated prop ideas drawn as simple stacked objects with arrows replaced by small motion lines: spinning gears, drifting balloons, bobbing buoys, flickering neon sign shapes without letters, blinking lamps, steam puffs, waving flags without emblem, crawling mini robots. Each island column has a different colour theme. {STIL}")
    job(4, "UI", "Ladebildschirm_Boss",
        "Ladebild fuer Boss-Arena (neben dem vorhandenen Insel-Ladebild).",
        f"Wide loading screen illustration (16 to 9): a huge boss robot silhouette rising behind a floating arena island, a small hero robot in front, bright sky with clouds, an empty plain progress bar shape at the bottom (no text), warm orange backlight. {STIL}")
    job(5, "CHAR", "Figur_Ausruestung_Seite_Stufen",
        "Ausruestung am Koerper in Seitenansicht (Rucksack, Jetpack, Helm) fuer die fuenf Stufen.",
        f"Character sheet: the same small blocky hero robot in side view, five times in a row, wearing gear of growing level: level 1 basic cutter and small pack, level 2 helmet and boots, level 3 bigger pack and gloves, level 4 jetpack, level 5 hoverboard and shining armor. Same pose, same camera, gear only changes. {STIL}")
    job(5, "CHAR", "Emote_Posen_ohne_Gesichter",
        "Emote-Posen als Koerperhaltungen (ohne Smiley, ohne Roblox-Gesicht) fuer das Emote-Rad.",
        f"Emote pose sheet 4 by 2: the same small blocky hero robot doing eight clear poses (wave, cheer, dance, sit, point, flex, thinking, bow). The head is a plain visor without any face, so no smiley. Pose readable by silhouette alone, with a small drawn motion line. {STIL}")
    job(6, "VFX", "Telegraph_Formen",
        "Warnflaechen-Formen (Kreis, Linie, Kegel, Ring) fuer alle Angriffe in einem Stil.",
        f"Top-down floor view sheet showing eight attack warning shapes as translucent orange and red decals on a sandy floor: circle, ring (donut), narrow line, wide line, cone, three small circles, big circle with filling inner circle (countdown), square. Each shape fully inside its tile, thick soft edge, no text. {STIL}")
    job(6, "VFX", "Schwachstellen_Marker",
        "Schwachstellen-Kerne mit Puls und Pfeil in drei Zustaenden.",
        f"Close-up sheet of a glowing weak-point core on a robot body in three states side by side: idle (soft glow), highlighted (pulsing ring and a bold arrow above), broken (cracked open, sparks, hatch ajar). Cyan and gold colours. {STIL}")
    job(6, "VFX", "Titan_Rauch_Risse_Nahaufnahme",
        "Nahaufnahmen von Rost, Rissen und Rauch in vier Stufen als Vorlage fuer M-0523 und M-0524.",
        f"Four close-up panels of the same patch of a copper robot armor: clean, light rust patches, deep cracks with dark grey smoke, glowing orange cracks with thick black smoke and a few sparks. Large clear shapes so they read at a distance. {STIL}")
    job(7, "UI", "Level_Up_Zeremonie_Figur",
        "Level-Up-Zeremonie mit Figur in Lichtsaeule und Funkenring (M-0535).",
        f"Wide celebration illustration: a small blocky hero robot jumping with raised arms inside a tall golden light column, a ring of golden sparks on the floor, rainbow confetti in the air, a plain curved banner shape on top (no text), an open treasure chest with gold coins on the right, a plain progress bar shape below. {STIL}")

    # Matrix-Datei
    m = []
    m.append("# Luckenmatrix: Spielbereich gegen Bildart (Stand 23.12.2026)\n")
    m.append("`ja` = vorhanden, `teils` = nur ein Bild oder mit Fehlern, `fehlt` = keine Referenz, `-` = trifft nicht zu. Grosse Buchstaben = gravierende Luecke. Bildzahl aus `GESAMTSAMMLUNG.md`.\n")
    m.append("| Bereich | Bilder | " + " | ".join(SPALTEN) + " |")
    m.append("|---|---|" + "---|" * len(SPALTEN))
    for aid, titel, _ in AREAS:
        if aid in MATRIX:
            m.append(f"| {titel} | {len(groups[aid])} | " + " | ".join(MATRIX[aid]) + " |")
    m.append("")
    m.append("## Daraus abgeleitete fehlende Referenzen (Reihenfolge = Wirkung)\n")
    m.append("Jeder Eintrag hat einen kopierfertigen Auftrag in `gemini_auftraege/`. Prio 1 zuerst: Gegner sind im Spiel taeglich zu sehen und haben keine einzige Vorlage.\n")
    m.append("| Nr | Prio | Zielname | Zweck |")
    m.append("|---|---|---|---|")
    for i, (prio, name, zweck, prompt) in enumerate(jobs, 1):
        m.append(f"| {i:02d} | {prio} | {name}.png | {zweck} |")
    m.append("")
    m.append(f"Gesamt: {len(jobs)} Auftraege, je ein Bild. Der Ordner `gemini_auftraege/` enthaelt zusaetzlich `00_ANLEITUNG.md`.")
    open(os.path.join(ROOT, "LUECKENMATRIX.md"), "w", encoding="utf-8", newline="\r\n").write("\n".join(m) + "\n")

    d = os.path.join(ROOT, "gemini_auftraege")
    os.makedirs(d, exist_ok=True)
    for f in os.listdir(d):
        if re.match(r"\d\d_REF_", f):
            os.remove(os.path.join(d, f))
    for i, (prio, name, zweck, prompt) in enumerate(jobs, 1):
        body = f"# Auftrag {i:02d}: {name}.png\n\nPrioritaet {prio} (1 = zuerst). Zweck: {zweck}\n\nSpeichere das Ergebnis unter dem Namen `{name}.png` in `docs/ui-neubau/04_ergebnisse/roh/musterspiel` (oder lege es in den Eingang-Ordner und sag mir Bescheid).\n\n## Text fuer Gemini (komplett kopieren)\n\n```\n{prompt}\n```\n\n## Pruefen nach dem Erzeugen\n- Kein Text, keine Buchstaben, keine Emojis im Bild.\n- Alle Figuren vollstaendig im Bild, saubere Haende und Gelenke, keine doppelten Teile.\n- Sieht nicht aus wie eine bekannte Figur oder ein bekanntes Spiel.\n- Wenn ein Punkt nicht stimmt: Auftrag mit dem Zusatz `Fix: <Problem>` einmal wiederholen, nicht oefter.\n"
        open(os.path.join(d, f"{i:02d}_{name}.md"), "w", encoding="utf-8", newline="\r\n").write(body)
    anl = (
        "# Gemini-Auftraege: so arbeitest Du sie ab\n\n"
        f"{len(jobs)} Auftraege, je ein Bild, Reihenfolge = Dateinummer (Wirkung zuerst). Nichts davon fuehre ich selbst aus (kein Konto, kein Zugriff).\n\n"
        "## So geht es (5 Schritte)\n"
        "1. Oeffne Gemini im Browser und starte einen neuen Chat.\n"
        "2. Oeffne die Datei `01_...md` in diesem Ordner, kopiere den Text im grauen Kasten.\n"
        "3. Fuege ihn in Gemini ein, sende ab, warte auf das Bild.\n"
        "4. Speichere das Bild unter dem Namen aus der Ueberschrift der Datei in `docs\\ui-neubau\\04_ergebnisse\\roh\\musterspiel`.\n"
        "5. Mach mit Datei 02, 03, ... weiter. Erkennbar, dass es klappt: der Dateiname steht im Ordner. Sag mir danach nur: `Neue Bilder`, dann katalogisiere ich sie.\n\n"
        "## Wie viele pro Sitzung?\n"
        "Ich kenne Dein Gemini-Limit nicht genau und rate nicht. Aus Deinen Angaben: Das 5-Stunden-Fenster lief um 14:18 ab, das Wochenlimit war bei etwa 25 Prozent und setzt sich am 26.12.2026 zurueck. Starte mit den ersten 8 Auftraegen (Gegner-Boegen, Prio 1), schau danach auf die Limit-Anzeige und sag mir, wie weit sie gesprungen ist; dann sage ich Dir, wie viele Du je Sitzung schaffst.\n\n"
        "## Regeln\n"
        "- Kein Text im Bild verlangen: genau dort passieren die meisten Gemini-Fehler.\n"
        "- Ein Bild je Auftrag, nicht mehrere in einem.\n"
        "- Sound kann Gemini nicht liefern: Sound-Vorlagen fehlen bewusst in dieser Liste.\n"
    )
    open(os.path.join(d, "00_ANLEITUNG.md"), "w", encoding="utf-8", newline="\r\n").write(anl)
    print(f"{len(files)} Bilder, {len(jobs)} Auftraege; Bereiche:", {k: len(v) for k, v in groups.items()})


main()
