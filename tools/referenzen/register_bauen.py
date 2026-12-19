"""Baut docs/referenzen/REGISTER.md aus den Konfigurationen.

Aufruf im Projektordner: python -X utf8 tools/referenzen/register_bauen.py
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CFG = ROOT / "src/shared/config"
ANKER = {"STIL_poster", "FIG_spieler", "MK2_UhrwerkEngel", "Boss_ClockworkSphinx",
         "SandSkitter", "Zahni", "GEB_verkaufsstand", "LAND_GearDesert"}
STAND = {"STIL_poster": "Bild abgenommen", "FIG_spieler": "Bild abgenommen", "MK2_UhrwerkEngel": "Bild abgenommen",
         "Boss_ClockworkSphinx": "Bild abgenommen", "LAND_GearDesert": "Bild abgenommen",
         "SandSkitter": "Modell (Blender)", "Zahni": "Modell (Blender)", "GEB_verkaufsstand": "Modell (Blender)",
         "WERK_cutter1": "Modell (Blender)", "AUSR_rucksack": "Modell (Blender)", "BEUTE_start": "Modell (Blender)", "CogBeetle": "Modell (Blender)", "SpringJumper": "Modell (Blender)", "DustDevilBot": "Modell (Blender)", "ClockMender": "Modell (Blender)", "LAND_wueste_bausatz": "Modell (Blender)",
         "ICON_spiel": "Bild abgenommen"}
for _boss in ("RustKraken", "BogMother", "FrostForeman", "MagmaSmith", "StormAdmiral", "LeviathanBell",
              "GridWarden", "CoreSovereign", "SkyWhale", "GoldColossus", "SlagHeart", "Hafenkrabbe"):
    STAND["Boss_" + _boss] = "Bild abgenommen"


def text(name):
    return (CFG / name).read_text(encoding="utf-8").replace("\r\n", "\n")


def line_of(src, needle):
    pos = src.find(needle)
    return src.count("\n", 0, pos) + 1 if pos >= 0 else 0


tr_src = text("Translations.luau")
TR = dict(re.findall(r'\["([^"]+)"\] = "([^"]*)"', tr_src))
for a, b in re.findall(r'\{ "([^"]+)", "([^"]*)" \}', tr_src):
    TR.setdefault(a, b)


def en(german, fallback="-"):
    return TR.get(german, fallback)


ROWS = []


def add(ident, german, english, cat, zone, where, height, seen, prio, verdict):
    state = STAND.get(ident, "Prompt fertig" if ident in ANKER else "offen")
    ROWS.append((ident, german, english, cat, zone, where, height, seen, prio, state, verdict))


def blocks(src):
    return re.split(r"\n\t\{\n", src)[1:]


def field(block, key):
    m = re.search(r'\b%s = ("[^"]*"|[\w.\-]+)' % key, block)
    return m.group(1).strip('"') if m else ""


ZONE_ORDER = ["Harbor", "GearDesert", "AcidSwamp", "IceFactory", "LavaForge",
              "SkyArchipelago", "AbyssWreck", "NeonRuins", "ReactorCore", "SecretIsles"]

# ---------------------------------------------------------------- A) Titanen
titan = text("TitanConfig.luau")
for ident, name, english in [
        ("MK1_RostKrake", "MK-I Rost-Krake", "MK-I Rust Kraken"),
        ("MK2_UhrwerkEngel", "MK-II Uhrwerk-Engel", "MK-II Clockwork Angel"),
        ("MK3_AbyssalColossus", "MK-III Tiefsee-Riese", "MK-III Deep Sea Giant"),
        ("MK4_AbyssalJuggernaut", "MK-IV Tiefsee-Koloss", "MK-IV Deep Sea Colossus"),
        ("MK5_SolarBehemoth", "MK-V Sonnen-Riese", "MK-V Sun Giant")]:
    good = ident == "MK1_RostKrake"
    add(ident, name, english, "A Titan", "Heimatinsel",
        "TitanConfig.luau:%d" % line_of(titan, "\t%s = table.freeze" % ident), "55", "1",
        1 if ident in ("MK1_RostKrake", "MK2_UhrwerkEngel") else 4,
        "BEHALTEN: klare Figur, grosse Augen (gesehen)" if good
        else "VERBESSERN: eigenes Gesicht und Silhouette je Stufe (nicht einzeln gesehen)")

for ident, name, english, size, zone in [
    ("T06_BlechSchnecke", "Blech-Schnecke", "Tin Snail", "klein 25", "Heimatinsel"),
    ("T07_DosenKrabbler", "Dosen-Krabbler", "Can Crawler", "klein 25", "Schrotthafen"),
    ("T08_BaggerStier", "Bagger-Stier", "Digger Bull", "mittel 45", "Zahnrad-Wueste"),
    ("T09_KesselKroete", "Kessel-Kroete", "Boiler Toad", "mittel 45", "Saeure-Suempfe"),
    ("T10_KuehlturmMammut", "Kuehlturm-Mammut", "Tower Mammoth", "gross 65", "Eisfabrik"),
    ("T11_OfenDrache", "Ofen-Drache", "Furnace Dragon", "gross 65", "Lava-Schmiede"),
    ("T12_BallonRochen", "Ballon-Rochen", "Balloon Ray", "gross 65", "Himmels-Archipel"),
    ("T13_AnkerKrake", "U-Boot-Schildkroete", "Submarine Turtle", "gross 70", "Tiefsee"),
    ("T14_ReklameRiese", "Reklame-Riese", "Billboard Giant", "kolossal 90", "Neon-Stadt"),
    ("T15_SternenKran", "Sternen-Kran", "Star Crane", "kolossal 100", "Reaktor-Kern"),
]:
    add(ident, name, english, "A Titan (geplant)", zone, "noch nicht im Code", size, "1", 4,
        "NEU: fehlt, mindestens 15 Titanen verlangt")

# ---------------------------------------------------------------- B) Bosse
boss = text("BossConfig.luau")
for b in blocks(boss):
    ident = field(b, "id")
    if not ident.startswith("Boss_"):
        continue
    name = field(b, "name")
    add(ident, name, en(name), "B Boss", field(b, "zone"),
        "BossConfig.luau:%d" % line_of(boss, 'id = "%s"' % ident), "ca. 20", "1", 3,
        "NEU: besteht aus nackten Quadern und Kugeln (Sphinx und Wal gesehen, Rest gleiche Bauart)")
add("Boss_Hafenkrabbe", "Schrott-Krabbe (Hafen)", "Scrap Crab", "B Boss (Mini)", "Harbor",
    "HarbourCrabService.luau", "ca. 8", "1", 3, "VERBESSERN: erkennbar, aber klein (gesehen)")

# ---------------------------------------------------------------- C) Gegner
enemy = text("EnemyConfig.luau")
for b in blocks(enemy):
    ident = field(b, "id")
    if not field(b, "behavior"):
        continue
    name = field(b, "name")
    zone = field(b, "zone")
    add(ident, name, en(name), "C Gegner (%s)" % field(b, "behavior"), zone,
        "EnemyConfig.luau:%d" % line_of(enemy, 'id = "%s"' % ident), "4-10", field(b, "count"),
        2 if zone in ("GearDesert", "AcidSwamp") else 3,
        "NEU: Stapel aus Kugeln und Kloetzen (Wueste und Tiefsee gesehen)")
add("ScrapSprinter", "Blechflitzer", "Tin Sprinter", "C Gegner (Sonderfall)", "Heimatinsel",
    "ScrapSprinterService.luau:173", "ca. 4", "1", 2, "VERBESSERN (nicht gesehen)")

# ---------------------------------------------------------------- D) Begleiter
pet = text("PetConfig.luau")
for ident, shown in re.findall(r'pet\(\s*"(\w+)",\s*"(\w+)"', pet):
    add(ident, shown, en(shown, shown), "D Begleiter", "ueberall",
        "PetConfig.luau:%d" % line_of(pet, '"%s"' % ident), "2-3", "bis 8", 1 if ident == "Zahni" else 2,
        "NEU: Kugel-Koerper ohne eigene Figur (nur im Code angesehen)")

# ---------------------------------------------------------------- E) Tiere
world = text("WorldConfig.luau")
for chunk in world.split('\n\t\tid = "')[1:]:
    zone = chunk.split('"')[0]
    m = re.search(r"wildlife = \{(.*?)\},", chunk, re.S)
    for species in re.findall(r'"(\w+)"', m.group(1)) if m else []:
        add("TIER_%s_%s" % (zone, species), species, species, "E Tier", zone,
            "WorldConfig.luau:%d" % line_of(world, '"%s"' % species), "ca. 2", "bis 12", 4,
            "NEU: alle Arten sehen gleich aus, nur Farbe wechselt (Code)")

# ---------------------------------------------------------------- F) bis Q) von Hand
def many(cat, entries, where, height, seen, prio, verdict):
    for ident, german, english, zone in entries:
        add(ident, german, english, cat, zone, where, height, seen, prio, verdict)


many("F Figur", [
    ("FIG_spieler", "Spielfigur mit Ausruestung", "Player", "ueberall"),
    ("FIG_haendler", "Schrotthaendler Bolle", "Scrap Dealer", "Heimatinsel"),
    ("FIG_mechanikerin", "Mechanikerin Nieta", "Mechanic", "Heimatinsel"),
    ("FIG_kapitaen", "Alter Kapitaen", "Old Captain", "Schrotthafen"),
    ("FIG_forscher", "Forscher-Roboter", "Research Bot", "Reaktor-Kern"),
    ("FIG_brett", "Auftragsbrett-Figur", "Quest Keeper", "Heimatinsel"),
    ("FIG_waechter", "Zonen-Waechter", "Zone Guard", "alle Zonen"),
    ("FIG_boesewicht", "Boesewicht Rostbaron", "Rust Baron", "Reaktor-Kern"),
], "noch nicht im Code (Spieler: eigener Roblox-Avatar)", "5", "1", 2, "NEU: es gibt keine Figuren")

tool = text("ToolTiers.luau")
for tier, name in re.findall(r'tier = (\d),\s*name = "([^"]+)"', tool):
    add("WERK_cutter%s" % tier, name, en(name), "G Werkzeug", "ueberall",
        "ToolTiers.luau:%d" % line_of(tool, '"%s"' % name), "3", "je Spieler", 1 if tier == "1" else 3,
        "VERBESSERN: 3D-Modelle vorhanden (nicht einzeln gesehen)")
many("G Werkzeug", [("WERK_magnet", "Magnet", "Magnet", "ueberall"),
                    ("WERK_greifhaken", "Greifhaken", "Grapple", "ueberall"),
                    ("WERK_drohne", "Sammel-Drohne", "Drone", "Heimatinsel")],
     "GadgetConfig.luau / CompanionDroneService.luau", "2", "je Spieler", 3, "VERBESSERN (nicht gesehen)")

gear = text("GearConfig.luau")
for ident, name in re.findall(r'id = "(\w+)",\s*name = "([^"]+)",\s*stat', gear):
    add("AUSR_%s" % ident, name + " (5 Stufen)", en(name), "H Ausruestung", "ueberall",
        "GearConfig.luau:%d" % line_of(gear, 'id = "%s",' % ident), "1-3", "je Spieler", 2,
        "NEU: hat noch kein sichtbares Teil am Spieler (Code)")
many("H Ausruestung", [("AUSR_rucksack", "Rucksack leer bis ueberquellend", "Backpack", "ueberall")],
     "ScrapOutfitService.luau", "3", "je Spieler", 1, "VERBESSERN (Anzug gesehen, Rucksack nicht einzeln)")

seen_loot = set()
for src_name, src, prio in [("EnemyConfig.luau", enemy, 3), ("BossConfig.luau", boss, 3)]:
    for b in blocks(src):
        loot = field(b, "lootName")
        if loot and loot not in seen_loot:
            seen_loot.add(loot)
            add("BEUTE_%s" % re.sub(r"\W", "", loot), loot, en(loot), "I Beute", field(b, "zone"),
                "%s:%d" % (src_name, line_of(src, 'lootName = "%s"' % loot)), "1-2", "viele", prio,
                "NEU: Beute ist ein einfarbiger Klotz (Code)")
for ident, german, english, height in [
    ("BEUTE_muenze", "Muenze", "Coin", "1"), ("BEUTE_muenzhaufen_klein", "Muenzhaufen klein", "Small Pile", "2"),
    ("BEUTE_muenzhaufen_riesig", "Muenzhaufen riesig", "Huge Pile", "8"),
    ("MAT_zahnrad", "Material Zahnraeder", "Gears", "1"), ("MAT_sand", "Material Wuestensand-Stahl", "Sand Steel", "1"),
    ("MAT_moor", "Material Moorharz", "Bog Resin", "1"), ("MAT_boss", "Material Boss-Splitter", "Boss Shard", "1"),
    ("KISTE_1", "Kiste gewoehnlich", "Common Crate", "3"), ("KISTE_2", "Kiste selten", "Rare Crate", "3"),
    ("KISTE_3", "Kiste episch", "Epic Crate", "3"), ("KISTE_4", "Kiste legendaer", "Legendary Crate", "3"),
    ("KISTE_5", "Kiste mythisch", "Mythic Crate", "3"), ("SCHRAUBE_gold", "Goldschraube", "Golden Screw", "2"),
    ("KERN_titan", "Titan-Kern", "Titan Core", "3"),
]:
    add(ident, german, english, "I Beute", "ueberall", "GearConfig / GoldScrews / SalvageService", height,
        "viele", 1 if ident in ("BEUTE_muenze", "KERN_titan") else 3, "VERBESSERN (nicht einzeln gesehen)")

many("J Gebaeude", [("GEB_verkaufsstand", "Verkaufsstand", "Sell Shop", "Heimatinsel"),
                    ("GEB_schmiede", "Schmiede", "Forge", "Heimatinsel"),
                    ("GEB_drohnenplatz", "Drohnen-Platz", "Drones", "Heimatinsel"),
                    ("GEB_teamziel", "Gruppen-Ziel-Tafel", "Team Goal", "Heimatinsel")],
     "HubBuilder.luau", "12", "1", 1, "VERBESSERN: erkennbar und bunt, Ausbaustufen fehlen (gesehen)")
many("J Gebaeude", [("GEB_werkstatt", "Werkstatt", "Workshop", "Heimatinsel"),
                    ("GEB_ausruestungsladen", "Ausruestungs-Laden", "Gear Shop", "Heimatinsel"),
                    ("GEB_stall", "Begleiter-Stall", "Pet Barn", "Heimatinsel"),
                    ("GEB_sammelhalle", "Sammel-Halle", "Collection Hall", "Heimatinsel"),
                    ("GEB_bestenliste", "Bestenlisten-Wand", "Leaderboard Wall", "Heimatinsel"),
                    ("GEB_auftragsbrett", "Auftragsbrett", "Quest Board", "Heimatinsel"),
                    ("GEB_codeterminal", "Code-Terminal", "Code Terminal", "Heimatinsel"),
                    ("GEB_tagesbonus", "Tagesbonus-Truhe", "Daily Chest", "Heimatinsel"),
                    ("GEB_schnellreise", "Schnellreise-Station", "Fast Travel", "alle Zonen")],
     "heute nur als Fenster", "12", "1", 3, "NEU: gibt es nicht als Gebaeude")
many("J Gebaeude", [("GEB_schmelzturm", "Schmelzturm", "Smelt Tower", "Giesserei")],
     "Giesserei.luau", "45", "1", 3, "BEHALTEN: gutes Wahrzeichen (gesehen)")
many("J Gebaeude", [("GEB_hafenkran", "Hafenkran", "Harbour Crane", "Schrotthafen")],
     "HafenKraene.luau", "70", "1", 3, "BEHALTEN: gutes Wahrzeichen (gesehen)")

many("K Fortbewegung", [("WEG_seilbahn", "Seilbahn-Station und Gondel", "Cable Car", "alle Zonen"),
                        ("WEG_katapult", "Katapult", "Catapult", "Heimatinsel"),
                        ("WEG_zeppelin", "Luftschiff", "Airship", "Heimatinsel"),
                        ("WEG_boot", "Boot", "Boat", "Schrotthafen"),
                        ("WEG_sprungfeld", "Sprungfeld", "Jump Pad", "Heimatinsel"),
                        ("WEG_riesenrad", "Riesenrad", "Ferris Wheel", "Heimatinsel")],
     "ZoneIsland / CatapultService / AirshipController", "10-30", "1-8", 2,
     "VERBESSERN: Heimat gut, Seilbahn der Zonen ist nur ein Tor (gesehen)")

for zone in ZONE_ORDER[1:9]:
    bare = "NEU: kahle Scheibe mit wenigen Grundformen (gesehen)"
    add("LAND_%s" % zone, "Insel-Stimmung %s" % zone, zone, "L Landschaft", zone, "ZoneIsland.luau",
        "180 breit", "1", 2, bare)
    for suffix, german, height, count in [("wahrzeichen", "Wahrzeichen", "50-80", "1"),
                                          ("boden", "Boden, Klippen, Fluessiges", "-", "1"),
                                          ("pflanzen", "Pflanzen (8 Arten)", "2-12", "viele"),
                                          ("felsen", "Felsen (6 Arten)", "2-10", "viele"),
                                          ("kleinkram", "Kleinkram (25 Stueck)", "1-6", "viele"),
                                          ("versteck", "Geheimversteck", "10", "1")]:
        add("LAND_%s_%s" % (zone, suffix), "%s %s" % (german, zone), "-", "L Landschaft", zone,
            "ZoneIsland.luau", height, count, 2 if suffix == "wahrzeichen" else 3, bare)
many("L Landschaft", [("LAND_heimat", "Heimatinsel", "Home Island", "Heimatinsel"),
                      ("LAND_hafen", "Schrotthafen", "Scrap Harbour", "Schrotthafen"),
                      ("LAND_giesserei", "Giesserei-Insel", "Foundry", "Giesserei")],
     "IslandBuilder / Schrotthafen / Giesserei", "-", "1", 4, "BEHALTEN: dicht und bunt (gesehen)")

events = text("WorldEventConfig.luau")
for ident, name in re.findall(r'id = "(\w+)",\s*(?:display)?[Nn]ame = "([^"]+)"', events):
    add("EREIGNIS_%s" % ident, name, en(name), "M Ereignis", "alle Zonen",
        "WorldEventConfig.luau:%d" % line_of(events, 'id = "%s"' % ident), "-", "1", 4,
        "NEU: nur Text und fallende Kloetze (Code)")

many("N Effekt", [("FX_%s" % k, g, e, "ueberall") for k, g, e in [
    ("schnitt", "Schnitt-Funken", "Cut Sparks"), ("teilfaellt", "Teil faellt ab", "Part Drop"),
    ("beuteflug", "Beute fliegt ein", "Loot Fly"), ("muenzen", "Muenzen", "Coins"), ("treffer", "Treffer", "Hit"),
    ("kritisch", "Kritischer Treffer", "Critical"), ("heilung", "Heilung", "Heal"), ("schild", "Schild", "Shield"),
    ("warnkreis", "Warnkreis am Boden", "Warning Circle"), ("linie", "Linien-Angriff", "Line Attack"),
    ("welle", "Welle", "Wave"), ("explosion", "Explosion", "Explosion"), ("levelauf", "Level-Aufstieg", "Level Up"),
    ("kauf", "Kauf", "Purchase"), ("seltenheit", "Seltenheits-Leuchten", "Rarity Glow"),
    ("teleport", "Teleport", "Teleport"), ("begleiter", "Begleiter-Hilfe", "Pet Help"), ("bosstod", "Boss-Tod", "Boss Down")]],
     "CombatVfxController / BossService", "-", "bis 24", 3, "VERBESSERN (Bewegtes, nicht einzeln geprueft)")

many("O Oberflaeche", [("UI_%s" % k, g, e, "Bildschirm") for k, g, e in [
    ("knoepfe", "Symbole aller Knoepfe", "Buttons"), ("waehrungen", "Symbole Waehrungen", "Currencies"),
    ("materialien", "Symbole Materialien", "Materials"), ("faehigkeiten", "Symbole Faehigkeiten", "Skills"),
    ("erfolge", "Symbole Erfolge", "Achievements"), ("ereignisse", "Symbole Ereignisse", "Events"),
    ("laden", "Fenster Laden", "Shop"), ("sammelbuch", "Fenster Sammel-Buch", "Book"), ("karte", "Fenster Karte", "Map"),
    ("werkstatt", "Fenster Werkstatt", "Gear"), ("aufgaben", "Fenster Aufgaben", "Quests"),
    ("besten", "Fenster Bestenlisten", "Leaderboards"), ("einstellungen", "Fenster Einstellungen", "Settings"),
    ("tagesbonus", "Fenster Tagesbonus", "Daily"), ("bossleiste", "Boss-Leiste", "Boss Bar"),
    ("lebensbalken", "Lebensbalken", "Health Bar"), ("rahmen", "Seltenheits-Rahmen und Banner", "Frames")]],
     "src/client/ui", "-", "1", 4, "VERBESSERN: Stil vorhanden, eigene Symbole fehlen (gesehen)")

many("P Schaufenster", [("SCHAU_%s" % k, g, e, "Roblox-Seite") for k, g, e in [
    ("icon", "Spiel-Symbol (5 Varianten)", "Game Icon"), ("kampf", "Vorschaubild Kampf", "Combat"),
    ("groesse", "Vorschaubild Kind gegen Titan", "Size"), ("zonen", "Vorschaubild Zonen", "Zones"),
    ("begleiter", "Vorschaubild Begleiter", "Pets"), ("boss", "Vorschaubild Boss", "Boss"),
    ("laden", "Ladebildschirm", "Loading Screen"), ("abzeichen", "Abzeichen-Bilder", "Badges"),
    ("shop", "Symbole Shop-Artikel", "Shop Icons")]],
     "noch nicht im Code", "-", "1", 2, "NEU: zuletzt machen, nur Echtes zeigen")

many("Q Extra", [("EXTRA_%s" % k, g, e, "ueberall") for k, g, e in [
    ("stil", "Stil-Poster", "Style Poster"), ("groessen", "Groessenvergleich aller Wesen", "Size Chart"),
    ("schatten", "Schattenriss-Poster Gegner", "Silhouettes"), ("farben", "Farb-Poster je Zone", "Color Chart"),
    ("zerstoert", "Zerstoerungs-Zustaende Deko", "Damage States"), ("trophaeen", "Trophaeenraum mit Figuren", "Trophies"),
    ("sticker", "Sticker-Album und Emotes", "Stickers"), ("erbstuecke", "Erbstuecke und Raetsel", "Heirlooms"),
    ("wow", "Ein Wow-Ding je Zone", "Wow Things"), ("toene", "Geraeusch-Liste", "Sound List")]],
     "noch nicht im Code", "-", "1", 4, "NEU")
ROWS[[r[0] for r in ROWS].index("EXTRA_stil")] = ("STIL_poster", "Stil-Poster", "Style Poster", "Q Extra",
                                                  "ueberall", "docs/referenzen/STILBIBEL.md", "-", "1", 1,
                                                  STAND["STIL_poster"], "NEU: legt den Stil fest")

IDEAS = {
    "Heimatinsel": ["Wetterhahn aus Zahnraedern", "Schrott-Brunnen mit Muenzfontaene", "Postkasten-Roboter",
                    "Eiswagen aus Blech", "Hundehuette mit Schrott-Hund", "Waescheleine mit Arbeitshosen",
                    "Vogelscheuche aus Rohren", "Kinder-Kran zum Mitfahren", "Glocke, die bei Boss-Sieg laeutet",
                    "Schrott-Orgel mit Trittplatten", "Wegweiser mit drehenden Pfeilen", "Liegestuehle am Rand",
                    "Schrott-Schneemann", "Pokal-Regal vor dem Dock", "Flaschenpost am Strand"],
    "Schrotthafen": ["Leuchtturm mit drehendem Licht", "Fischernetz voller Muell", "Moewen-Nest mit Ei",
                     "Rettungsboot als Sitzbank", "Container mit offener Tuer und Innenraum", "Ankerkette zum Balancieren",
                     "Seekarte an der Wand", "Taucherhelm-Lampe", "Kapitaens-Papagei aus Blech", "Schiffswrack-Rutsche"],
    "Zahnrad-Wueste": ["Riesige Sanduhr", "Halb versunkene Standuhr", "Kaktus mit Schraubenbluete",
                       "Karawanen-Wagen", "Oasen-Zelt des Haendlers", "Fossil eines Roboter-Sauriers",
                       "Windrad-Pumpe", "Schatten-Sonnenschirm aus Blech", "Treibsand-Trichter", "Kuckuck-Turm"],
    "Saeure-Suempfe": ["Leucht-Pilz-Laternen", "Blubber-Geysir als Sprungfeld", "Haengebruecke aus Rohren",
                       "Froschkoenig-Statue", "Hexenkessel-Werkstatt", "Seerosen-Trittsteine",
                       "Fass-Floss", "Toter Baum mit Augen", "Gluehwuermchen-Glas", "Schlamm-Rutsche"],
    "Eisfabrik": ["Eingefrorener Roboter zum Auftauen", "Schneekanone", "Rodelbahn", "Eiszapfen-Glockenspiel",
                  "Pinguin-Foerderband", "Iglu aus Kuehlschraenken", "Thermoskannen-Turm", "Polarlicht-Antenne",
                  "Schlittschuh-Flaeche", "Heisser-Kakao-Stand"],
    "Lava-Schmiede": ["Riesen-Amboss", "Blasebalg, der Funken pustet", "Lava-Wasserrad", "Grill-Station",
                      "Feuerloescher-Brunnen", "Kohle-Lore", "Drachenkopf-Wasserspeier", "Schmiede-Hammer als Wippe",
                      "Obsidian-Spiegel", "Popcorn-Vulkan"],
    "Himmels-Archipel": ["Wolken-Trampolin", "Windsack-Allee", "Papierflieger-Startrampe", "Vogelnest-Aussicht",
                         "Regenbogen-Bruecke", "Post-Ballon", "Drachen-Leine zum Klettern", "Wetterstation",
                         "Fliegendes Sofa", "Sternen-Fernrohr"],
    "Tiefsee": ["Riesenmuschel mit Perle", "Taucherglocke als Aufzug", "Schatzkarte in der Flasche",
                "Leuchtqualle-Kronleuchter", "Orgel aus Korallen", "Versunkenes Karussell", "Anker-Friedhof",
                "Blasen-Aufzug", "Kraken-Tentakel als Rutsche", "Sprechender Totenkopf-Helm"],
    "Neon-Stadt": ["Nudel-Stand mit Neonschild", "Kaputter Spielautomat", "Hologramm-Katze", "Graffiti-Wand",
                   "Taxi-Drohne zum Mitfliegen", "Disco-Boden", "Telefonzelle mit Geheimcode",
                   "Riesen-Fernseher", "Skate-Rampe", "Regenschirm-Markt"],
    "Reaktor-Kern": ["Kern-Uhr, die rueckwaerts laeuft", "Schutzanzug-Spind", "Glibber-Fass mit Gesicht",
                     "Magnet-Aufzug", "Blitz-Kugel zum Anfassen", "Notknopf unter Glas", "Riesen-Sicherung",
                     "Rohr-Rutsche", "Forscher-Tafel mit Kritzeleien", "Sternen-Tor"],
}
number = 0
for zone, ideas in IDEAS.items():
    for idea in ideas:
        number += 1
        add("V%03d" % number, idea, "-", "VORSCHLAG", zone, "noch nicht im Code", "3-20", "1", 5, "VORSCHLAG")


def main():
    built = [r for r in ROWS if r[3] != "VORSCHLAG"]
    cats = {}
    for r in built:
        cats.setdefault(r[3][0], []).append(r)
    out = ["# REGISTER: jedes sichtbare Ding in SCRAP TITAN", "",
           "Erzeugt von `tools/referenzen/register_bauen.py` aus dem Code. Nicht von Hand aendern.", "",
           "Prio: 1 erste 5 Minuten · 2 bald gesehen · 3 spaeter · 4 zuletzt · 5 Vorschlag.",
           "Hoehen in Studs sind gerundete Richtwerte; die Spielfigur ist ca. 5 hoch.",
           "Urteil „(gesehen)“ = im laufenden Spiel angesehen am 16.12.2026, Bilder in `vorher/`.", "",
           "## Zahlen", "", "- Dinge im Register: **%d**" % len(built), "- Vorschlaege: **%d**" % number,
           "- Schon als Modell gut (BEHALTEN): **%d**" % sum(r[10].startswith("BEHALTEN") for r in built), "",
           "## Abweichungen von den Richtwerten im Auftrag", "",
           "- Inseln: 8 Zonen-Inseln gebaut, dazu Heimatinsel, Schrotthafen, Giesserei. „Geheiminseln“ steht im Code, ist nicht gebaut.",
           "- Gegner: 40 Arten in EnemyConfig, zusaetzlich Blechflitzer und Schrott-Krabbe als Sonderfaelle.",
           "- Titanen: 5 gebaut, 10 hier neu geplant (T06 bis T15).",
           "- Tiere: je Zone 10 Namen im Code, gebaut sind nur 3 Grundformen (Laeufer, Huepfer, Flieger).",
           "- Koder-Name „Schnuffel“ heisst im Code `Jaeger`.", ""]
    for key in sorted(cats) + ["V"]:
        rows = cats.get(key) if key != "V" else [r for r in ROWS if r[3] == "VORSCHLAG"]
        title = "Vorschlaege" if key == "V" else "Kategorie %s (%d)" % (key, len(rows))
        out += ["## " + title, "",
                "| ID | Name deutsch | Name im Spiel | Kategorie | Zone | Fundstelle | Hoehe | Gleichzeitig | Prio | Stand | Urteil |",
                "|---|---|---|---|---|---|---|---|---|---|---|"]
        out += ["| " + " | ".join(str(c) for c in r) + " |" for r in rows]
        out.append("")
    ids = [r[0] for r in ROWS]
    assert len(ids) == len(set(ids)), [i for i in ids if ids.count(i) > 1]
    path = ROOT / "docs/referenzen/REGISTER.md"
    path.write_text("\n".join(out), encoding="utf-8")
    print("Dinge", len(built), "Vorschlaege", number, {k: len(v) for k, v in sorted(cats.items())})


main()
