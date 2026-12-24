"""Baut die Claude-Design-Pakete fuer alle Gegner (Paket 3).

Liest docs/neubau-360/modelle/ENTSCHEIDUNGEN_GEGNER.md (Tabelle Gegner) und
src/shared/config/EnemyConfig.luau (Verhalten, Warnzeit, Masse, Farben) und schreibt je Gegner

  docs/neubau-360/modelle/claude_design/pakete/<Zone>/<Id>/
      PROMPT.md          ein Block: MASTER_PROMPT_v2 mit eingesetztem Charakter-Brief
      <Id>_vorne.jpg  <Id>_seite.jpg  <Id>_hinten.jpg  <Id>_schraeg.jpg   (Ausschnitte aus dem Modellbogen, 3-fach hochskaliert)
      ANLEITUNG.md       5 Schritte fuer den Nutzer

Aufruf (im Repo-Hauptordner):  python3 -X utf8 tools/referenzen/pakete_bauen.py
  Nur Korrekturen anwenden (kein Neuschneiden):  python3 -X utf8 tools/referenzen/pakete_bauen.py --korrekturen
  Eine Datei KORREKTUR.md im Paketordner wird als letzter Abschnitt an PROMPT.md gehaengt (je Lauf ersetzt, nie doppelt).
Die Bogen-Bilder haben vier Spalten (vorne, Seite, hinten, schraeg) und gleich hohe Zeilen;
Spaltengrenzen und Zeilenzahl sind unten festgelegt und per Kontaktbogen geprueft.
"""

import os
import re
import sys

import numpy as np
from PIL import Image

ROOT = os.getcwd()
SHEETS = os.path.join(ROOT, "docs", "ui-neubau", "04_ergebnisse", "roh", "musterspiel")
OUT = os.path.join(ROOT, "docs", "neubau-360", "modelle", "claude_design", "pakete")
MASTER = os.path.join(ROOT, "docs", "neubau-360", "modelle", "claude_design", "MASTER_PROMPT_v2.md")

# Bogen-Nummer -> (Datei-Anfang, Zeilen)
SHEET_ROWS = {271: 6, 272: 5, 273: 4, 274: 4, 275: 4, 276: 6, 277: 6, 278: 6}
COLS = [(265, 470), (470, 685), (685, 890), (890, 1080)]
VIEWS = ["vorne", "seite", "hinten", "schraeg"]

ZONES = {
    "GearDesert": ("01_Wueste", "Gear Desert: sand, rust, brass, warm orange light", "FFF0A0"),
    "AcidSwamp": ("02_SaeureMoor", "Acid Swamp: toxic green, purple, mud brown, bubbling pipes", "9CFF3C"),
    "IceFactory": ("03_Eisfabrik", "Ice Factory: frosty blue, steel, orange machines, steam", "7FE8FF"),
    "LavaForge": ("04_LavaSchmiede", "Lava Forge: warm orange, brown, steel, glowing lava", "FF7A1A"),
    "SkyArchipelago": ("05_WolkenInseln", "Sky Archipelago: sky blue, brass, turquoise, clouds", "7FE8FF"),
    "AbyssWreck": ("06_AbgrundWrack", "Abyss Wreck: deep teal, brass, bioluminescent cyan", "5CFFB0"),
    "NeonRuins": ("07_NeonSpielplatz", "Neon Ruins: grey concrete, magenta and cyan neon", "FF4FD8"),
    "ReactorCore": ("08_Reaktorkern", "Reactor Core: gold, blue, violet plasma, cyan energy", "3CC8FF"),
}

EXTRA_PARTS = {
    "chaser": "arm_L, arm_R, leg_or_wheel_L, leg_or_wheel_R",
    "tank": "armor_plate_front, shoulder_L, shoulder_R, fist_L, fist_R",
    "swarm": "core, orbit_piece_1, orbit_piece_2, orbit_piece_3, orbit_piece_4",
    "jumper": "spring_coil, foot_base, arm_L, arm_R",
    "charger": "ram_front, wheel_or_track_L, wheel_or_track_R, arm_L, arm_R",
    "spitter": "cannon_barrel, cannon_base, tank_back",
    "lurker": "mouth_top, mouth_bottom, base_mound",
    "bloom": "swell_core, top_shell_or_petals, base_or_stem",
    "mender": "repair_arm, repair_tool, chest_window",
    "thief": "sack_or_bag, ear_or_antenna_L, ear_or_antenna_R, hand_L, hand_R",
}
ATTACK = {
    "chaser": "fast run at the player, then a short jump-bite; telegraph = crouch with arms back",
    "tank": "slow heavy slam with both fists; telegraph = raise arms, body leans back",
    "swarm": "pieces pull together into a ball, then dart at the player; telegraph = pieces cluster",
    "jumper": "squash on the spring, then a big hop onto the player; telegraph = coil compresses",
    "charger": "paws the ground, then a straight-line charge; telegraph = front lowers, one foot scrapes",
    "spitter": "lobbed projectile in an arc; telegraph = barrel lifts, body leans back",
    "lurker": "hides low, then snaps up out of the ground; telegraph = eyes widen",
    "bloom": "swells up, then a pulse ring around the body; telegraph = body grows, top opens",
    "mender": "heals nearby enemies; telegraph = arms rise, repair tool lifts",
    "thief": "darts in, grabs coins, runs away; telegraph = duck with a swing",
}
SHAPE = {
    "tank": "square, heavy, wide stance",
    "chaser": "low, pointed forward, springy",
    "swarm": "small round pieces, many",
    "jumper": "tall and bouncy, narrow base",
    "charger": "wedge forward, wide base",
    "spitter": "compact body with one big barrel",
    "lurker": "low blob with a big mouth or eyes",
    "bloom": "round and swelling",
    "mender": "friendly, upright, soft edges",
    "thief": "small, hunched, quick",
}


# Vom Nutzer festgelegte Zielgroessen (Breite, Hoehe, Tiefe in Studs) statt der alten Spielteile.
# LavaSlug: breit wie im Referenzbild, Entscheidung 23.12.2026 (M-0623).
TARGET_OVERRIDE = {"LavaSlug": [6.6, 4.8, 7.0]}


def parse_config():
    src = open(os.path.join(ROOT, "src", "shared", "config", "EnemyConfig.luau"), encoding="utf-8").read()
    out = {}
    for block in re.split(r"\n\t\{\n\t\tid = ", src)[1:]:
        m = re.match(r'"(\w+)"', block)
        if not m:
            continue
        eid = m.group(1)
        windup = re.search(r"windup = ([\d.]+)", block)
        behavior = re.search(r'behavior = "(\w+)"', block)
        parts = re.findall(r'part\("\w+", V\(([^)]*)\), V\(([^)]*)\)', block)
        lo = [1e9] * 3
        hi = [-1e9] * 3
        for size, off in parts:
            s = [float(x) for x in size.split(",")]
            o = [float(x) for x in off.split(",")]
            for k in range(3):
                lo[k] = min(lo[k], o[k] - s[k] / 2)
                hi[k] = max(hi[k], o[k] + s[k] / 2)
        dims = [round(hi[k] - lo[k], 1) for k in range(3)] if parts else [4.0, 4.0, 4.0]
        out[eid] = {
            "windup": float(windup.group(1)) if windup else 0.8,
            "behavior": behavior.group(1) if behavior else "chaser",
            "dims": TARGET_OVERRIDE.get(eid, dims),
        }
    return out


def parse_table():
    rows = []
    txt = open(os.path.join(ROOT, "docs", "neubau-360", "modelle", "ENTSCHEIDUNGEN_GEGNER.md"), encoding="utf-8").read()
    start = txt.index("## Gegner (EnemyConfig")
    end = txt.index("## Typ-Regeln")
    for line in txt[start:end].splitlines():
        if not line.startswith("| ") or line.startswith("|---") or line.startswith("| Id"):
            continue
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        if len(c) < 10 or c[0].startswith("("):
            continue
        ref = re.match(r"(\d+) R(\d+)", c[5])
        if not ref:
            continue
        rows.append(
            {
                "id": c[0],
                "name": c[1],
                "zone": c[2],
                "type": c[3],
                "sheet": int(ref.group(1)),
                "row": int(ref.group(2)),
                "fit": c[6],
                "change": c[7],
                "target": c[8],
                "pose": c[9],
            }
        )
    return rows


def sheet_path(num):
    for f in os.listdir(SHEETS):
        if f.startswith("REF_BOSS_%d_" % num):
            return os.path.join(SHEETS, f)
    raise FileNotFoundError(num)


def _hauptband(im):
    """Zeilenbereich der groessten zusammenhaengenden Figur (Reste der Nachbarzeilen fallen weg)."""
    a = np.asarray(im).astype(int)
    bg = np.median(np.concatenate([a[:4].reshape(-1, 3), a[-4:].reshape(-1, 3)]), axis=0)
    mask = (np.abs(a - bg).sum(axis=2) > 60)
    prof = mask.sum(axis=1) > 2
    bands = []
    start = None
    gap = 0
    for y, v in enumerate(prof):
        if v:
            if start is None:
                start = y
            gap = 0
            end = y
        elif start is not None:
            gap += 1
            if gap > 6:
                bands.append((start, end))
                start = None
    if start is not None:
        bands.append((start, end))
    if not bands:
        return 0, im.height
    best = max(bands, key=lambda b: mask[b[0] : b[1] + 1].sum())
    return max(0, best[0] - 6), min(im.height, best[1] + 8)


def crop_views(row, dest):
    im = Image.open(sheet_path(row["sheet"])).convert("RGB")
    n = SHEET_ROWS[row["sheet"]]
    h = im.height / n
    y0 = int((row["row"] - 1) * h - h * 0.12)
    y1 = int(row["row"] * h + h * 0.12)
    y0 = max(0, y0)
    y1 = min(im.height, y1)
    # Hauptband ueber alle vier Spalten gemeinsam bestimmen
    strip = im.crop((COLS[0][0], y0, COLS[-1][1], y1))
    b0, b1 = _hauptband(strip)
    for (x0, x1), name in zip(COLS, VIEWS):
        c = im.crop((x0, y0 + b0, x1, y0 + b1))
        c = c.resize((c.width * 3, c.height * 3), Image.LANCZOS)
        c.save(os.path.join(dest, "%s_%s.jpg" % (row["id"], name)), quality=92)


def brief(row, cfg):
    d = cfg.get(row["id"], {"windup": 0.8, "behavior": "chaser", "dims": [4, 4, 4]})
    beh = d["behavior"]
    zone = ZONES[row["zone"]]
    glow = zone[2]
    w, h, dp = d["dims"][0], d["dims"][1], d["dims"][2]
    return "\n".join(
        [
            "ID: %s" % row["id"],
            "DISPLAY_NAME: %s" % row["name"],
            "TYPE: ENEMY",
            "ZONE / THEME: %s" % zone[1],
            "ONE-SENTENCE FANTASY: %s." % row["target"].rstrip("."),
            "SILHOUETTE KEY: the shape in the reference front view (it must read at 64x64 px); %s." % row["target"].split(",")[0],
            "SHAPE LANGUAGE: %s; chunky premium-toy proportions, big friendly face area." % SHAPE.get(beh, "round and heavy"),
            "COLOUR SCRIPT: as in the reference image; %s. Game decision on the reference: %s" % (row["target"], row["change"]),
            "BODY PARTS (exact names, English snake_case): body, head, eye_L, eye_R, eye_pupil_L, eye_pupil_R, %s; plus 4 to 8 figure-specific parts you name yourself (gears, rivet band, pipes, drips, teeth, decals): every colour area that matters is its own part"
            % EXTRA_PARTS.get(beh, "arm_L, arm_R"),
            "GLOW PARTS (separate meshes, hex from rule F): eye_L, eye_R = FFF0A0; the zone glow (%s) on every energy part (core, lamp, crystal, vent)" % glow,
            "ATTACK STYLE: %s; windup exactly %.1f s with a clear body telegraph and a ground warning ring." % (ATTACK.get(beh, ATTACK["chaser"]), d["windup"]),
            "PERSONALITY: pick one that fits the reference face; animation timing follows it. Behaviour type in the game: %s. Telegraph pose from the design notes: %s." % (beh, row["pose"]),
            "TARGET SIZE (studs, W x H x D): %.1f x %.1f x %.1f" % (w, h, dp),
            "REFERENCE IMAGE: ref_03_front = %s_vorne.jpg, ref_04_side = %s_seite.jpg, ref_05_back = %s_hinten.jpg, ref_06_threequarter = %s_schraeg.jpg (all four attached; they are crops of one model sheet; ignore smoke, sparks and the ground shadow)"
            % (row["id"], row["id"], row["id"], row["id"]),
            "VARIANTS TO PROVE REUSABILITY: none (skip the variant selector).",
        ]
    )


def anleitung(row, zone_dir):
    return """# Anleitung %(id)s (%(name)s)
Du brauchst nur diesen Ordner. Dauer etwa 10 Minuten.

1. Oeffne **Claude Design** und starte ein **neues Design** (Deine Bibliothek, Artefakte, Design).
2. Klicke in das Nachrichtenfeld auf das **Plus-Zeichen** und haenge diese vier Bilder aus diesem Ordner an, genau in dieser Reihenfolge: `%(id)s_vorne.jpg`, `%(id)s_seite.jpg`, `%(id)s_hinten.jpg`, `%(id)s_schraeg.jpg`.
3. Oeffne `PROMPT.md` in diesem Ordner, markiere **alles** (Strg+A), kopiere (Strg+C) und fuege es in dasselbe Nachrichtenfeld ein (Strg+V). Abschicken.
4. Warte, bis die Seite fertig ist (mehrere Minuten). Unten auf der Seite klickst Du auf **Download GLB**. Die Selbstpruefung der Seite (Spec check) soll nur gruene Zeilen zeigen; steht dort etwas Rotes, schreibe mir ein Wort dazu.
5. Lege die Datei unter diesem Namen ab: `C:\\Dev\\Roblox\\ScrapTitan\\docs\\neubau-360\\modelle\\claude_design\\ausgabe\\%(id)s.glb` (Ordner `ausgabe` neu anlegen, falls es ihn nicht gibt). Sage mir dann: **%(id)s ist da**.

**Erkennungszeichen:** Die Datei ist 200 bis 500 KB gross. Alles Weitere (Studio-Import, Messung, Einbau) mache ich.

Pruefliste fuer mich nach Deiner Abgabe: Name der Datei, 8 Clips, extras, Groesse innerhalb 2 Prozent, Dreiecke unter 2500, Vergleichsbild gegen die vier Referenzbilder.
""" % row


BOSS_IDS = ["Boss_RustKraken", "Boss_ClockworkSphinx", "Boss_BogMother", "Boss_FrostForeman", "Boss_MagmaSmith",
            "Boss_StormAdmiral", "Boss_LeviathanBell", "Boss_GridWarden", "Boss_CoreSovereign", "Boss_SkyWhale",
            "Boss_GoldColossus", "Boss_SlagHeart"]
PETS = [("Zahni", 162), ("Packo", 163), ("Flitz", 164), ("Schnippi", 165), ("Herzi", 166), ("Jaeger", 167),
        ("Schildi", 168), ("Goldi", 169)]


def _find(prefix):
    for f in sorted(os.listdir(SHEETS)):
        if f.startswith(prefix):
            return os.path.join(SHEETS, f)
    raise FileNotFoundError(prefix)


def _copy_ref(src, dest, name, maxw=1100):
    im = Image.open(src).convert("RGB")
    if im.width > maxw:
        im = im.resize((maxw, int(im.height * maxw / im.width)), Image.LANCZOS)
    im.save(os.path.join(dest, name), quality=84, optimize=True)


KORREKTUR_KOPF = "\n\nCORRECTIONS FROM THE PREVIOUS RUN (obey these; they override anything above that contradicts them):\n"


def mit_korrektur(prompt, dest):
    """Haengt dest/KORREKTUR.md (falls vorhanden) als letzten Abschnitt an; ersetzt einen frueheren Abschnitt, nie doppelt."""
    k = prompt.find(KORREKTUR_KOPF)
    if k >= 0:
        prompt = prompt[:k].rstrip() + "\n"
    pfad = os.path.join(dest, "KORREKTUR.md")
    if os.path.exists(pfad):
        prompt = prompt.rstrip() + KORREKTUR_KOPF + open(pfad, encoding="utf-8").read().strip() + "\n"
    return prompt


def _write(dest, typ, brief_text, refs_text, kind_note):
    master = open(MASTER, encoding="utf-8").read()
    base = master[master.index("ROLE"):]
    k0 = base.index("ID: LavaSnail")
    k1 = base.index("=====================================================================\n1. HARD GAME-ENGINE")
    prompt = base[:k0] + brief_text + "\n\n" + base[k1:]
    t0 = prompt.find("CHARACTER BRIEF TEMPLATE")
    if t0 > 0:
        prompt = prompt[: t0 - 80].rstrip() + "\n"
    prompt = mit_korrektur(prompt, dest)
    open(os.path.join(dest, "PROMPT.md"), "w", encoding="utf-8", newline="\n").write(prompt)
    open(os.path.join(dest, "ANLEITUNG.md"), "w", encoding="utf-8", newline="\n").write(
        "# Anleitung %s\n%s\n\n1. Oeffne **Claude Design**, starte ein **neues Design**.\n"
        "2. Plus-Zeichen im Nachrichtenfeld: haenge die Bilder aus diesem Ordner an (%s).\n"
        "3. Oeffne `PROMPT.md`, Strg+A, Strg+C, im Nachrichtenfeld Strg+V, abschicken.\n"
        "4. Warten, dann unten auf **Download GLB**. Alle Zeilen im Spec check sollen gruen sein.\n"
        "5. Datei ablegen unter `C:\\Dev\\Roblox\\ScrapTitan\\docs\\neubau-360\\modelle\\claude_design\\ausgabe\\%s.glb`, mir **%s ist da** sagen.\n\n"
        "Hinweis: Dieses Modell ist groesser als ein Gegner (%s). Wenn die Seite abbricht oder zu lang wird, schreibe in dieselbe Unterhaltung: `Continue with run B (details and animation).`\n"
        % (os.path.basename(dest), kind_note, refs_text, os.path.basename(dest), os.path.basename(dest), typ)
    )


def build_special(cfg_rows):
    # Bosse
    for i, bid in enumerate(BOSS_IDS):
        dest = os.path.join(OUT, "09_Bosse", bid)
        os.makedirs(dest, exist_ok=True)
        n3 = 111 + 3 * i
        _copy_ref(_find("REF_BOSS_%d_" % n3), dest, "%s_3ansichten.jpg" % bid)
        _copy_ref(_find("REF_BOSS_%d_" % (n3 + 1)), dest, "%s_phasen.jpg" % bid)
        b = "\n".join([
            "ID: %s" % bid, "DISPLAY_NAME: %s" % bid.replace("Boss_", ""), "TYPE: BOSS",
            "ZONE / THEME: arena boss of the island; colours from the reference",
            "ONE-SENTENCE FANTASY: the arena boss shown in the reference; a big readable head or core and a clear weak point.",
            "SILHOUETTE KEY: the dominant shape of the reference 3-view; must read at 64x64 px.",
            "SHAPE LANGUAGE: huge, heavy, chunky premium toy, friendly-menacing, never scary.",
            "COLOUR SCRIPT: exactly as in the reference images (see ref_01 and ref_02).",
            "BODY PARTS (exact names, English snake_case): body, head_or_core, eye_L, eye_R, plus 12 to 18 figure-specific parts (arms, plates, pipes, teeth, decals) that you name yourself; weak-point cores named weak_core_1 .. weak_core_3 (glow, separate)",
            "GLOW PARTS (separate meshes, hex from rule F): eyes = FFF0A0, weak_core_* = FF7A1A or 7FE8FF as fits the theme",
            "ATTACK STYLE: 3 phases (see ref_02_phases): each phase changes colour or opens new parts; attacks telegraphed 1.0 to 1.6 s; BOSS additions from section 3 (entrance, enrage, stunned).",
            "PERSONALITY: big, slow, proud; timing slow with large overshoot.",
            "TARGET SIZE (studs, W x H x D): 12 x 14 x 12 (Richtwert; the game scales the model)",
            "REFERENCE IMAGE: ref_01_3views = %s_3ansichten.jpg, ref_02_phases = %s_phasen.jpg" % (bid, bid),
            "VARIANTS TO PROVE REUSABILITY: none.",
        ])
        _write(dest, "BOSS", b, "%s_3ansichten.jpg, %s_phasen.jpg" % (bid, bid), "Boss, bis 5000 Dreiecke")
    # Titanen
    for f in sorted(os.listdir(SHEETS)):
        m = re.match(r"REF_BOSS_(\d+)_Titan(\d\d)_(\w+)\.png", f)
        if not m:
            continue
        name = m.group(3)
        tid = "Titan%s_%s" % (m.group(2), name)
        dest = os.path.join(OUT, "10_Titanen", tid)
        os.makedirs(dest, exist_ok=True)
        _copy_ref(os.path.join(SHEETS, f), dest, "%s_ref.jpg" % tid)
        for extra, nm in (("REF_BOSS_092_", "schwachstellen"), ("REF_BOSS_094_", "schadensstufen")):
            _copy_ref(_find(extra), dest, "%s_%s.jpg" % (tid, nm))
        b = "\n".join([
            "ID: %s" % tid, "DISPLAY_NAME: %s" % name, "TYPE: TITAN",
            "ZONE / THEME: giant scrap titan; colours from the reference",
            "ONE-SENTENCE FANTASY: a giant walking scrap machine shown in the reference, with a hatch on the front.",
            "SILHOUETTE KEY: the shape in ref_01 (must read at 64x64 px).",
            "SHAPE LANGUAGE: massive, heavy, riveted, chunky premium toy.",
            "COLOUR SCRIPT: as in ref_01.",
            "BODY PARTS (exact names, English snake_case): body, head, hatch_door_L, hatch_door_R, weak_core_1, weak_core_2, weak_core_3, arm_L, arm_R, leg_L, leg_R, exhaust_pipe_L, exhaust_pipe_R, armor_plate_1 .. armor_plate_8 (each a separate removable part for the 5 damage states), plus parts you name yourself",
            "GLOW PARTS (separate meshes, hex from rule F): weak_core_* = 7FE8FF, eyes = FFF0A0",
            "ATTACK STYLE: slow heavy stomp and swing; 5 damage states as in ref_03_damage_stages; weak points as in ref_02_weak_points.",
            "PERSONALITY: slow, heavy, patient.",
            "TARGET SIZE (studs, W x H x D): 24 x 30 x 24 (Richtwert; the game scales the model)",
            "REFERENCE IMAGE: ref_01 = %s_ref.jpg, ref_02_weak_points = %s_schwachstellen.jpg, ref_03_damage_stages = %s_schadensstufen.jpg" % (tid, tid, tid),
            "VARIANTS TO PROVE REUSABILITY: none.",
        ])
        _write(dest, "TITAN", b, "%s_ref.jpg, %s_schwachstellen.jpg, %s_schadensstufen.jpg" % (tid, tid, tid), "Titan, bis 8000 Dreiecke")
    # Begleiter
    for name, num in PETS:
        dest = os.path.join(OUT, "11_Begleiter", name)
        os.makedirs(dest, exist_ok=True)
        _copy_ref(_find("REF_CHAR_%d_" % num), dest, "%s_ref.jpg" % name)
        _copy_ref(_find("REF_CHAR_176_"), dest, "%s_posen.jpg" % name)
        b = "\n".join([
            "ID: %s" % name, "DISPLAY_NAME: %s" % name, "TYPE: COMPANION",
            "ZONE / THEME: loyal pet companion of the player; colours from the reference",
            "ONE-SENTENCE FANTASY: the companion shown in ref_01, cute and bright.",
            "SILHOUETTE KEY: the shape in ref_01 (must read at 32x32 px).",
            "SHAPE LANGUAGE: round, soft, big eyes, premium toy.",
            "COLOUR SCRIPT: as in ref_01.",
            "BODY PARTS (exact names, English snake_case): body, head, eye_L, eye_R, eye_pupil_L, eye_pupil_R, ear_or_antenna_L, ear_or_antenna_R, tail_or_back_part, foot_or_wheel_L, foot_or_wheel_R, plus parts you name yourself",
            "GLOW PARTS (separate meshes, hex from rule F): eyes = FFF0A0 and one small energy part in the theme colour",
            "ATTACK STYLE: none; COMPANION additions from section 3: follow with trailing offset, look-at, sleep, excited, happy hop.",
            "PERSONALITY: playful, loyal, a bit clumsy; quick bounces.",
            "TARGET SIZE (studs, W x H x D): 2.4 x 2.4 x 2.6",
            "REFERENCE IMAGE: ref_01 = %s_ref.jpg, ref_02_poses = %s_posen.jpg" % (name, name),
            "VARIANTS TO PROVE REUSABILITY: none.",
        ])
        _write(dest, "COMPANION", b, "%s_ref.jpg, %s_posen.jpg" % (name, name), "Begleiter, bis 3000 Dreiecke")


def nur_korrekturen():
    """Wendet alle KORREKTUR.md auf die vorhandenen PROMPT.md an, ohne Bilder neu zu schneiden."""
    n = 0
    for zone in sorted(os.listdir(OUT)):
        zdir = os.path.join(OUT, zone)
        if not os.path.isdir(zdir):
            continue
        for pid in sorted(os.listdir(zdir)):
            d = os.path.join(zdir, pid)
            pp = os.path.join(d, "PROMPT.md")
            if os.path.exists(os.path.join(d, "KORREKTUR.md")) and os.path.exists(pp):
                alt = open(pp, encoding="utf-8").read()
                neu = mit_korrektur(alt, d)
                if neu != alt:
                    open(pp, "w", encoding="utf-8", newline="\n").write(neu)
                    print("Korrektur angewendet:", pid)
                    n += 1
    print("Pakete mit neuer Korrektur:", n)


def main():
    if "--korrekturen" in sys.argv:
        return nur_korrekturen()
    cfg = parse_config()
    rows = parse_table()
    master = open(MASTER, encoding="utf-8").read()
    start = master.index("ROLE")
    base = master[start:]
    n = 0
    for row in rows:
        if row["zone"] not in ZONES:
            continue
        dest = os.path.join(OUT, ZONES[row["zone"]][0], row["id"])
        os.makedirs(dest, exist_ok=True)
        crop_views(row, dest)
        b = brief(row, cfg)
        k0 = base.index("ID: LavaSnail")
        k1 = base.index("=====================================================================\n1. HARD GAME-ENGINE")
        prompt = base[:k0] + b + "\n\n" + base[k1:]
        # Brief-Vorlage am Ende entfernen (nur fuer Mehrfachfiguren)
        t0 = prompt.find("CHARACTER BRIEF TEMPLATE")
        if t0 > 0:
            prompt = prompt[: t0 - 80].rstrip() + "\n"
        prompt = mit_korrektur(prompt, dest)
        open(os.path.join(dest, "PROMPT.md"), "w", encoding="utf-8", newline="\n").write(prompt)
        open(os.path.join(dest, "ANLEITUNG.md"), "w", encoding="utf-8", newline="\n").write(anleitung(row, dest))
        n += 1
    build_special(rows)
    print("Pakete gebaut:", n)


if __name__ == "__main__":
    sys.exit(main())
