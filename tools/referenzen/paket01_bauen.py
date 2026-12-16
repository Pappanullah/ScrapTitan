"""Baut Paket 01 (Anker-Bilder): PAKET_01.md, PAKET_01.html und je ein Datenblatt.

Aufruf im Projektordner: python -X utf8 tools/referenzen/paket01_bauen.py
Alle Gestaltung steht hier an einer Stelle, damit Blatt und Kopier-Feld nie auseinanderlaufen.
"""

import html
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/referenzen"

STYLE = (
    "Style: bright chunky toy design, like a premium collectible toy made of painted tin. Thick rounded "
    "edges, oversized bolts and rivets, clear dark navy seam lines (#141824) between parts, a big readable "
    "silhouette built from few large shapes with only a little small detail, head and eyes emphasized. "
    "Materials: matte painted tin, soft rubber, glossy glass eyes and a few small glowing parts; rust only "
    "as clean warm orange patches. Saturated cheerful colours, no grime, no noise textures. Soft studio "
    "light from the front left, gentle soft shading, no hard shadows. Friendly for children, never gory "
    "and never frightening. Do not use the bright warning red #FF463C anywhere."
)
BACKGROUND = "Background: one plain flat light grey (#D9DDE3), no floor pattern, no scenery, no decoration."
FORBIDDEN = (
    "No text, no letters, no numbers, no labels, no watermark, no logos, no extra characters, no extra "
    "objects, no cropping, no perspective distortion, no motion blur, no depth of field, no photorealism."
)
FOUR_VIEWS = (
    "Camera: exactly four views side by side, from left to right: front view, left side view, back view, "
    "three-quarter front view. The first three are strictly orthographic. All four show the identical "
    "design, stand on one shared ground line, at identical height and identical scale, with clear empty "
    "space between them."
)
STYLE_UPLOAD = (
    "Use the uploaded picture only as the style guide for colours, edges, rivets, seam lines, material "
    "and lighting. Do not copy the objects shown in it."
)


def repairs(parts):
    return [
        ("Ansichten passen nicht zusammen",
         "The views do not match each other. Redraw all views as the exact same object rotated: same number "
         "of " + parts + ", same colours, same sizes, same ground line and same scale. Keep everything else."),
        ("Stil sieht anders aus",
         "The style drifted. Keep the design but redraw it as a bright chunky painted-tin toy with thick "
         "rounded edges, oversized rivets, dark navy seam lines, soft light from the front left, a plain "
         "light grey background and no photorealism, matching the uploaded style picture."),
        ("Teile fehlen oder sind dazuerfunden",
         "Some parts are missing or were invented. Follow my part list exactly: add every listed part, "
         "remove every part that is not listed, and do not add any objects, text or decoration."),
    ]


ITEMS = []


def item(**kw):
    ITEMS.append(kw)


item(
    id="STIL_poster", cat="extra", file="STIL_poster_blatt_v1", upload="anker_vorlage_rostkrake.jpg (liegt in docs\\referenzen)",
    name="Stil-Poster", zone="alle", task="Legt fest, wie alles aussieht.",
    check="Vier Spielzeug-Dinge und acht Farb-Punkte, ohne Schrift.",
    prompt=[
        "Image type: a style board for a toy-like video game art direction.",
        "Subject: exactly four separate objects standing in one row, all from the same toy box, each about "
        "the same height, seen from a three-quarter front view.",
        "Object 1: a square tin cargo crate in warm orange (#FF8A1F) with rounded corners, a slightly "
        "domed lid, navy corner braces (#141824) and eight oversized silver-blue bolts (#8FA0BD). "
        "Object 2: a fat cog wheel in brass gold (#E2A030) with eight rounded teeth and a glowing cyan "
        "hub (#3CC8FF). Object 3: a round friendly robot head in bright blue (#1EA7FF) with two large "
        "glossy eyes with yellow irises, thick eyebrow plates and a short antenna with a ball tip. "
        "Object 4: a rounded low-detail rock in warm sand (#D89A5B) with three chunky green crystals "
        "(#35C94A).",
        "Below the row: exactly eight round colour swatches in this order: #141824, #8FA0BD, #FF8A1F, "
        "#1EA7FF, #35C94A, #E2A030, #EDE8DA, #BE78FF.",
        "Match the colour richness, the rivets, the seam lines and the big expressive eyes of the uploaded "
        "reference picture, but do not copy the octopus itself.",
    ],
    camera="Camera: one single wide picture, the four objects side by side on one shared ground line, "
           "identical scale, mild three-quarter view, nothing overlapping.",
    parts="objects and swatches",
    sheet=dict(
        mood="Der gemeinsame Spielzeugkasten.", size="kein Spielobjekt", sign="Niete + dunkle Naht",
        colors="#FF8A1F / #1EA7FF / #E2A030 als Leitfarben", moving="-", pivots="-",
        states="-", anim="-", tris="-",
        accept=["Sind es genau vier Dinge und acht Farbpunkte?", "Keine Schrift im Bild?",
                "Passt es zum Kraken-Titan (Augen, Nieten, Farben)?", "Nichts sieht wie ein Foto aus?"],
    ),
)

item(
    id="FIG_spieler", cat="figuren", file="FIG_spieler_modell_v1", upload="dein abgenommenes Stil-Poster",
    name="Spielfigur mit Ausrüstung", zone="überall", task="Maßstab für alles; zeigt, was man trägt.",
    check="Eine Klotz-Figur mit Helm, Rucksack und Schneider, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single character, a young scrap salvager.",
        "Size and proportions: a simple blocky toy figure, total height 5 units; the rounded square head is "
        "1.3 units, the torso 2 units tall and 2 units wide, the legs 1.7 units; arms and legs are straight "
        "rounded blocks, held slightly away from the body so nothing covers anything.",
        "From top to bottom: a rounded orange work helmet (#FF8A1F) with a navy rim (#141824) and a small "
        "round headlamp glowing cream (#EDE8DA) on the front; round brass goggles (#E2A030) pushed up on "
        "the helmet; a friendly face with two large simple eyes and a small smile; a bright blue work "
        "jacket (#1EA7FF) with two chest pockets and four big silver-blue buttons (#8FA0BD); thick tan "
        "work gloves (#D89A5B); a wide navy belt with one square brass buckle; navy work trousers with "
        "orange knee patches; chunky brown boots with rounded steel toe caps.",
        "On the back: a rounded boxy backpack in warm tan (#D89A5B) with two straps, a roll-top lid, and "
        "exactly three pieces of scrap sticking out: one brass cog, one silver pipe, one blue coil.",
        "In the right hand: a short handheld cutting torch with a rust orange body (#C45A32), a brass ring "
        "(#D49B4B), a stubby nozzle and a small orange glowing tip (#FF8C2A).",
        "Signature detail: the orange helmet with the headlamp. Personality: eager, cheerful, capable.",
    ],
    camera=FOUR_VIEWS + " The figure stands with arms slightly spread in every view.",
    parts="pockets, buttons, scrap pieces and straps",
    sheet=dict(
        mood="Eifriger Bastler, der sich auf jeden Schrottberg freut.", size="Höhe 5, Breite 3, Tiefe 2 (Maßeinheit: 1)",
        sign="orange Helm mit Lampe", colors="60 % Blau #1EA7FF, 30 % Orange #FF8A1F, 10 % Messing #E2A030",
        moving="beweglich: Arme, Beine, Kopf (Roblox-Avatar), Schneider-Düse; fest: Helm, Rucksack, Gürtel",
        pivots="Ausrüstung haengt an Kopf, Rücken, Hüfte und rechter Hand des Avatars",
        states="Rucksack leer, halb, voll, überquellend; 5 Ausrüstungsstufen",
        anim="Rucksack wippt beim Laufen 0,4 s; Schneider zittert beim Schneiden 0,1 s",
        tris="Ausrüstung zusammen höchstens 3000 Dreiecke; bis 12 Spieler sichtbar",
        accept=["Vier Ansichten, gleiche Höhe?", "Helm, Lampe, Rucksack mit genau drei Teilen, Schneider da?",
                "Sieht die Figur an keiner Stelle wie eine bekannte Figur aus?", "Arme verdecken nichts?"],
    ),
)

item(
    id="MK2_UhrwerkEngel", cat="titanen", file="MK2_UhrwerkEngel_modell_v1", upload="dein abgenommenes Stil-Poster",
    name="MK-II Uhrwerk-Engel (Titan)", zone="Heimatinsel", task="Zweiter Titan; wird Teil für Teil zerlegt.",
    check="Ein großer zweibeiniger Uhrwerk-Engel mit goldenen Flügeln, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single giant creature, a clockwork angel "
        "robot built from scrap. Players cut it apart piece by piece, so every armour plate and module is a "
        "clearly separate bolted part with a visible dark gap around it.",
        "Size and proportions: about 11 times taller than a small toy person; sturdy two-legged body; the "
        "head is one fifth of the total height; very broad shoulders; short thick legs; wingspan as wide as "
        "the creature is tall.",
        "From top to bottom: a floating halo made of a brass ring (#E2A030) with twelve small cyan glass "
        "beads (#46A5FF); a round helmet head in cream enamel (#EDE8DA) with two huge glossy round eyes "
        "glowing cyan (#46A5FF) behind brass rims, thick brass eyebrow plates and a small grille mouth; a "
        "cooling vent block with three slats on top of the upper back.",
        "Shoulders: two round reactor pods in navy blue (#384A6C), each with one cyan porthole. Arms: two "
        "thick segmented forearms ending in three-finger grabber claws in silver-blue (#8FA0BD).",
        "Chest: a broad navy blue hull (#384A6C) with a square cream chest hatch held by four big bolts, "
        "and two curved rib plates in cream, one left and one right of the hatch. Hips: a short pelvis with "
        "two cylindrical fuel tanks in orange (#FF8A1F), one left and one right at the back.",
        "Back: one very large brass cog wheel with ten rounded teeth in the middle, and two wings, each made "
        "of five long rounded golden blades (#E2A030) fanned out like clock hands.",
        "Legs: two legs, each with a cream shin armour plate, a round knee coil wound with cyan cable and a "
        "wide flat navy foot with two toe blocks.",
        "Signature detail: the fanned golden clock-hand wings with the big cog between them. Personality: "
        "proud, solemn, a little dreamy, like a grand old clock.",
    ],
    camera=FOUR_VIEWS + " Arms and legs are spread slightly so no part hides another part.",
    parts="wing blades, cog teeth, rib plates and tanks",
    sheet=dict(
        mood="Stolze alte Standuhr, die aus Versehen laufen gelernt hat.", size="Höhe 55, Breite 55, Tiefe 30 Studs (11 x Spielfigur)",
        sign="goldene Zeiger-Flügel mit Zahnrad", colors="60 % Nachtblau #384A6C, 30 % Creme #EDE8DA und Gold #E2A030, 10 % Leuchtblau #46A5FF",
        moving="beweglich: Heiligenschein, Zahnrad, beide Flügel, Unterarme, Klappe; fest: Rumpf, Becken, Füße",
        pivots="Flügel an der Rückenwurzel, Zahnrad in seiner Achse, Unterarme im Ellenbogen, Klappe am oberen Rand",
        states="unberührt, halb zerlegt, Gerippe; Varianten rostig, golden, gefroren, glühend, leuchtend",
        anim="Atmen 3 s; Zahnrad dreht 8 s je Runde; Flügel schlagen 2,5 s; Getroffen 0,2 s",
        tris="höchstens 60000 Dreiecke in rund 30 Teilen, jedes Teil unter 10000; 1 Stück sichtbar",
        accept=["Genau zwei Flügel mit je fünf Klingen?", "Sind Platten und Tanks als eigene Teile erkennbar?",
                "Vier Ansichten zeigen dasselbe Wesen?", "Kein Text, keine fremde Figur?"],
    ),
)

item(
    id="Boss_ClockworkSphinx", cat="bosse", file="Boss_ClockworkSphinx_modell_v1", upload="dein abgenommenes Stil-Poster",
    name="Uhrwerk-Sphinx (Boss)", zone="Zahnrad-Wüste", task="Erster Wüsten-Boss; heute ein Stapel Klötze.",
    check="Eine liegende Löwen-Sphinx mit Uhr auf der Brust, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single boss creature, a clockwork sphinx "
        "built from brass scrap.",
        "Size and proportions: about 4 times taller than a small toy person; a lion body crouching on all "
        "four paws, one and a half times as long as it is tall; a large head, one third of the total height.",
        "From top to bottom: a pharaoh-style headdress made of stacked bands alternating brass gold "
        "(#E2AA3C) and navy (#141824), spreading wide beside the face; on the forehead one small round cyan "
        "gem (#3CC8FF); a smooth brass face with two large round glass lens eyes glowing cyan, the left one "
        "slightly bigger, thick angled eyebrow plates and a short square beard made of three stacked bars.",
        "Chest: a huge round clock face in cream (#EDE8DA) with twelve plain tick marks and no numbers, with "
        "two thick navy clock hands.",
        "Flanks: one large flat cog wheel with eight rounded teeth on each side, in warm orange (#FF8A1F). "
        "Body: rounded riveted brass plates. Front paws: two long thick paws stretched forward with three "
        "rounded toes each. Hind legs: folded, with a visible round joint bolt.",
        "Tail: a rod curving upward that ends in a round golden pendulum disc.",
        "Signature detail: the big clock on the chest. Personality: grumpy riddle keeper, dignified but "
        "easily annoyed, never scary.",
    ],
    camera=FOUR_VIEWS,
    parts="headdress bands, cog teeth, toes and clock hands",
    sheet=dict(
        mood="Mürrische Rätsel-Hüterin, die pünktliche Besucher verlangt.", size="Höhe 20, Breite 18, Tiefe 30 Studs",
        sign="große Uhr auf der Brust", colors="60 % Messing #E2AA3C, 30 % Nachtblau #141824 und Orange #FF8A1F, 10 % Leuchtblau #3CC8FF",
        moving="beweglich: Kopf, Uhrzeiger, beide Zahnräder, Vorderpfoten, Pendelschwanz; fest: Rumpf, Hinterbeine",
        pivots="Kopf am Halsansatz, Zeiger in der Uhrmitte, Pfoten in der Schulter, Schwanz am Becken",
        states="Phase 1 heil, Phase 2 Platten ab und Zeiger rasen, Phase 3 Uhr gesprungen und Augen heller",
        anim="Atmen 3 s; Pendel 1,6 s; Ausholen mit Pfote 1,0 s; Auftritt 2 s; Niederlage 2,5 s",
        tris="höchstens 15000 Dreiecke; 1 Stück sichtbar",
        accept=["Uhr ohne Zahlen auf der Brust?", "Je ein Zahnrad links und rechts?",
                "Liegt sie auf vier Pfoten?", "Vier Ansichten passen zusammen?"],
    ),
)

item(
    id="SandSkitter", cat="gegner", file="SandSkitter_modell_v1", upload="dein abgenommenes Stil-Poster",
    name="Sandflitzer (Gegner)", zone="Zahnrad-Wüste", task="Schneller Nahkämpfer, 6 gleichzeitig.",
    check="Ein kleiner flinker Krabbel-Roboter mit vier Federbeinen, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single small enemy robot, a fast desert "
        "scuttler.",
        "Size and proportions: slightly smaller than a small toy person, wider than tall; a flat wedge "
        "shaped body leaning forward as if about to sprint; four bent legs spread wide.",
        "From top to bottom: two thin antennae with round cream ball tips (#FFE896); two big round glossy "
        "eyes close together at the front, dark pupils, angled brass lids giving a cheeky frown; a shell of "
        "two overlapping rounded plates in sand yellow (#E2AA46) with four big navy bolts; a small wind-up "
        "key sticking out of the back in brass (#E2A030).",
        "Front: a wide shovel-shaped lower jaw in silver-blue (#8FA0BD) with three blunt teeth.",
        "Legs: exactly four, each a navy upper rod, a visible cream coil spring as the knee and a pointed "
        "rounded tin foot in orange (#FF8A1F).",
        "Signature detail: the wind-up key on its back. Personality: cheeky, hyper, always in a hurry; "
        "spiky enough to read as an enemy but funny.",
    ],
    camera=FOUR_VIEWS,
    parts="legs, teeth, bolts and antennae",
    sheet=dict(
        mood="Frecher Wirbelwind, der nie stillsteht.", size="Höhe 3,5, Breite 4,5, Tiefe 4,5 Studs",
        sign="Aufzieh-Schlüssel auf dem Rücken", colors="60 % Sandgelb #E2AA46, 30 % Silberblau #8FA0BD und Orange #FF8A1F, 10 % Creme #FFE896",
        moving="beweglich: vier Beine, Kiefer, Schluessel, Fühler; fest: Panzer", pivots="Beine an der Hüfte, Kiefer hinten, Schlüssel in seiner Achse",
        states="Ruhe, Angriffs-Warnung (duckt sich, Kiefer auf), Getroffen, Zerfallen; Elite: doppelt so groß, zweiter Schluessel, Leuchtaugen",
        anim="Laufen 0,35 s; Warnung 0,8 s; Getroffen 0,15 s; Zerfallen 0,6 s",
        tris="höchstens 2500 Dreiecke; 6 gleichzeitig, also 15000 zusammen",
        accept=["Genau vier Beine mit Feder?", "Schlüssel hinten sichtbar?", "Erkennt man vorne und hinten sofort?",
                "Als Schattenriss klar anders als ein Käfer mit sechs Beinen?"],
    ),
)

item(
    id="Zahni", cat="begleiter", file="Zahni_modell_v1", upload="dein abgenommenes Stil-Poster",
    name="Zahni (Begleiter)", zone="überall", task="Erster Begleiter; bringt mehr Geld.",
    check="Ein rundes gelbes Zahnrad-Tierchen mit Münzschlitz, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single tiny friendly companion robot.",
        "Size and proportions: half as tall as a small toy person; almost a perfect ball; huge eyes; tiny "
        "stubby feet; no neck. Everything is round and soft, no sharp corners at all.",
        "From top to bottom: one small cog-shaped tuft on top of the head in brass (#E2A030); a round body "
        "in sunny yellow (#FFC428) with a ring of ten very rounded gear teeth running around it like a "
        "fluffy collar; two very large glossy eyes with white highlights; rosy round cheek lights in soft "
        "pink; a wide happy mouth with exactly one square tooth.",
        "Belly: a cream round plate (#EDE8DA) with a horizontal coin slot.",
        "Sides: two tiny rounded paddle arms. Bottom: two short navy rubber feet. Back: a small round lid "
        "with two screws.",
        "Signature detail: the single tooth and the coin slot, like a living piggy bank. Personality: "
        "happy, thrifty, a little greedy, very cuddly.",
    ],
    camera=FOUR_VIEWS,
    parts="gear teeth, screws and feet",
    sheet=dict(
        mood="Sparschwein mit Herz, das bei jeder Münze quietscht.", size="Höhe 2,5, Breite 2,5, Tiefe 2,5 Studs",
        sign="ein einzelner Zahn", colors="60 % Sonnengelb #FFC428, 30 % Creme #EDE8DA und Nachtblau #141824, 10 % Rosa",
        moving="beweglich: Ärmchen, Füße, Schopf; fest: Körper", pivots="Arme an der Schulter, Füße an der Hüfte, Schopf in seiner Achse",
        states="Baby (nur Augen und Körper), Jung, Ausgewachsen; fröhlich, traurig, schlafend, helfend",
        anim="Hüpfen 0,5 s; Schopf dreht 2 s; Schlafen atmet 3 s", tris="höchstens 1500 Dreiecke; bis 12 gleichzeitig",
        accept=["Nur runde Formen?", "Genau ein Zahn und ein Münzschlitz?", "Bei 48 Pixeln noch erkennbar?",
                "Sieht keinem bekannten Maskottchen aehnlich?"],
    ),
)

item(
    id="GEB_verkaufsstand", cat="gebaeude", file="GEB_verkaufsstand_modell_v1", upload="dein abgenommenes Stil-Poster",
    name="Verkaufsstand", zone="Heimatinsel", task="Hier wird Beute zu Geld; in den ersten 25 Sekunden wichtig.",
    check="Ein Marktstand mit grün-weissem Dach, Waage und großer Münze, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single small game building, a scrap "
        "buying stall.",
        "Size and proportions: about 2.5 times taller than a small toy person, a bit wider than tall, open "
        "at the front so the person can walk up to the counter.",
        "From top to bottom: a large round golden coin (#E2A030) standing upright on the roof, with a plain "
        "raised ring and no symbols; a gently curved awning with seven broad stripes alternating money green "
        "(#35C94A) and cream (#EDE8DA), with a scalloped front edge; four thick wooden posts (#D89A5B) with "
        "navy caps and bolts.",
        "Counter: a chest high wooden counter with a silver-blue top (#8FA0BD); on it on the left a big "
        "round weighing scale with a needle and no numbers, on the right an open tin till drawer filled "
        "with gold coins.",
        "Front of the counter: a short conveyor belt with navy rubber that leads into a square chute in the "
        "counter. Right side: a stack of three small crates. Back wall: cream planks with one large cog "
        "mounted on it.",
        "Signature detail: the giant coin on the roof. It must be readable from very far away as the place "
        "where you get money.",
    ],
    camera=FOUR_VIEWS,
    parts="awning stripes, posts, crates and counter objects",
    sheet=dict(
        mood="Der freundlichste Laden der Insel.", size="Höhe 12, Breite 14, Tiefe 9 Studs", sign="Riesen-Münze auf dem Dach",
        colors="60 % Holz #D89A5B, 30 % Grün #35C94A und Creme #EDE8DA, 10 % Gold #E2A030",
        moving="beweglich: Münze, Förderband, Waagen-Zeiger; fest: Stand", pivots="Münze um die Hochachse, Zeiger in der Mitte",
        states="Ausbaustufe 1 bis 5 (mehr Dach, Lichter, Münzberge); Tag und Nacht",
        anim="Münze dreht 6 s; Band läuft 1 s je Teil; Waage wippt 0,4 s beim Verkauf", tris="höchstens 8000 Dreiecke; 1 Stück",
        accept=["Münze oben, ohne Zeichen?", "Sieben Streifen, grün und creme?", "Theke vorne offen?", "Kein Text?"],
    ),
)

item(
    id="LAND_GearDesert", cat="landschaft", file="LAND_GearDesert_stimmung_v1", upload="dein abgenommenes Stil-Poster",
    name="Zahnrad-Wüste (Insel)", zone="Zahnrad-Wüste", task="Erste Zonen-Insel; heute fast leer.",
    check="Eine runde fliegende Wüsten-Insel mit riesiger Uhr, ein grosses Bild.",
    prompt=[
        "Image type: one environment mood painting of a single floating desert island for a toy-like game, "
        "painted as if it were a detailed tabletop diorama.",
        "Shape and size: a round flat-topped island floating in a bright blue sky, about 36 times wider than "
        "a small toy person is tall; the flat top is mostly open so players have room to run; below the "
        "edge a tapering cliff of layered warm rock (#D89A5B and darker orange).",
        "Landmark, at the far side: a gigantic half-buried clock tower made of brass (#E2AA3C) with one huge "
        "cog wheel leaning against it and a plain clock face without numbers, about a third as tall as the "
        "island is wide.",
        "Middle: warm sand ground (#F0BE5A) with gently darker dune stripes, one small turquoise oasis pool "
        "with a cream stone rim and three palms; a tin windmill pump; half buried giant cogs; a skeleton of "
        "a robot dinosaur made of pipes.",
        "Around: eight kinds of desert plants made as toys (round green cacti with screw-head blossoms, "
        "spiky tin bushes, coil grass), rounded orange rocks in several sizes, leaning wooden fences, "
        "brass lanterns, striped merchant tent.",
        "Near edge: a small cable car station with two thick posts and a red-orange cabin on a rope.",
        "Mood: hot, sunny, adventurous, full of things to discover.",
    ],
    camera="Camera: one single picture from an elevated three-quarter view that shows the whole island, "
           "gentle natural perspective, no wide-angle distortion.",
    background="Background: clear bright blue sky with a few small round white clouds, nothing else.",
    parts="landmarks, plants and rocks",
    sheet=dict(
        mood="Sonnige Ausgrabungsstätte voller tickender Geheimnisse.", size="180 Studs breit, Wahrzeichen 60 bis 70 Studs",
        sign="halb versunkener Uhrenturm", colors="60 % Sand #F0BE5A, 30 % Fels #D89A5B und Messing #E2AA3C, 10 % Türkis und Grün",
        moving="beweglich: Zahnrad, Windpumpe, Pendel, Fahnen; fest: Boden, Felsen, Turm", pivots="Räder in ihren Achsen",
        states="Tag, Nacht, Sandsturm", anim="Zahnrad 20 s je Runde; Windpumpe 3 s; Fahnen 2 s",
        tris="ganze Insel höchstens 150000 Dreiecke, Teile mehrfach verwendet; 1 Insel aktiv",
        accept=["Sieht man die ganze Insel?", "Ein klares Wahrzeichen?", "Genug freie Fläche zum Laufen?",
                "Keine Schrift, keine Figuren?"],
    ),
)


def full_prompt(it):
    body = [STYLE_UPLOAD] + it["prompt"] if it["id"] != "STIL_poster" else it["prompt"]
    background = it.get("background", BACKGROUND)
    return "\n\n".join(body + [STYLE, it["camera"], background, FORBIDDEN])


def write_sheets():
    for it in ITEMS:
        s = it["sheet"]
        folder = OUT / it["cat"] / it["id"]
        folder.mkdir(parents=True, exist_ok=True)
        rows = [
            ("1. Name, ID, Zone, Aufgabe", "%s · `%s` · %s · %s" % (it["name"], it["id"], it["zone"], it["task"])),
            ("2. Persönlichkeit", s["mood"]), ("3. Maße (Spielfigur = 5 Studs hoch)", s["size"]),
            ("4. Erkennungsmerkmal", s["sign"]), ("5. Farben", s["colors"]),
            ("6. Teile (beweglich / fest), Material lackiertes Blech", s["moving"]), ("7. Drehpunkte", s["pivots"]),
            ("8. Zustände und Varianten", s["states"]), ("9. Animationen", s["anim"]),
            ("10. Dreiecke und Anzahl (Zielwerte, noch nicht gemessen)", s["tris"]),
        ]
        out = ["# %s" % it["name"], ""]
        for head, value in rows:
            out += ["## " + head, value, ""]
        out += ["## 11. Gemini-Prompt (Datei `%s`)" % it["file"], "", "```text", full_prompt(it), "```", ""]
        for title, sentence in repairs(it["parts"]):
            out += ["Reparatur, %s:" % title, "", "```text", sentence, "```", ""]
        out += ["## 12. Abnahme (Ja/Nein)", ""] + ["- [ ] " + q for q in s["accept"]] + [""]
        (folder / "blatt.md").write_text("\n".join(out), encoding="utf-8")


def write_packet(number="01", title="acht Anker-Bilder", note=None):
    md = ["# PAKET %s: %s" % (number, title), "",
          "Am einfachsten über `PAKET_%s.html` (Doppelklick, dann Knöpfe)." % number, ""]
    for n, it in enumerate(ITEMS, 1):
        md += ["## Bild %d: %s" % (n, it["name"]), "", "Speichern als: `%s.png` in `docs/referenzen/eingang/`" % it["file"],
               "Zusätzlich in Gemini hochladen: %s" % it["upload"], "Du solltest sehen: %s" % it["check"], "",
               "```text", full_prompt(it), "```", ""]
        for title, sentence in repairs(it["parts"]):
            md += ["Wenn %s:" % title, "", "```text", sentence, "```", ""]
    (OUT / ("PAKET_%s.md" % number)).write_text("\n".join(md), encoding="utf-8")

    texts, cards = [], []

    def button(label, value, css):
        texts.append(value)
        return '<button class="%s" onclick="copy(%d,this)">%s</button>' % (css, len(texts) - 1, html.escape(label))

    for n, it in enumerate(ITEMS, 1):
        cards.append(
            '<section><h2>Bild %d von %d: %s</h2>' % (n, len(ITEMS), html.escape(it["name"]))
            + '<p><b>Mit hochladen:</b> %s</p>' % html.escape(it["upload"])
            + button("Text kopieren", full_prompt(it), "main")
            + '<p><b>Bild speichern unter dem Namen:</b></p><code>%s</code> ' % it["file"]
            + button("Namen kopieren", it["file"], "small")
            + "<p><b>Richtig ist:</b> %s</p>" % html.escape(it["check"])
            + "<details><summary>Das Bild ist falsch? Hier klicken</summary>"
            + "".join(button(t, s, "small") for t, s in repairs(it["parts"]))
            + "</details></section>"
        )
    page = """<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SCRAP TITAN Paket %NUMBER%</title><style>
body{font-family:Segoe UI,Arial,sans-serif;background:#141824;color:#EDE8DA;max-width:760px;margin:0 auto;padding:16px}
section{background:#222a40;border-radius:14px;padding:16px 20px;margin:18px 0}
button{border:0;border-radius:10px;cursor:pointer;font-weight:700;color:#141824;margin:4px 6px 4px 0}
.main{background:#35C94A;font-size:22px;padding:14px 28px}.small{background:#1EA7FF;font-size:15px;padding:8px 14px}
code{background:#141824;padding:6px 10px;border-radius:8px;font-size:17px}
ol{font-size:18px;line-height:1.7}
</style></head><body>
<h1>Paket %NUMBER%: %COUNT% Bilder</h1>
<ol>
<li>Klicke den grünen Knopf <b>Text kopieren</b>.</li>
<li>Öffne Gemini, lade das genannte Bild mit hoch, füge den Text ein (Strg und V), drücke Enter.</li>
<li>Gefällt das Bild: speichere es unter dem genannten Namen.</li>
<li>Lege es in den Ordner <code>C:\\Dev\\Roblox\\ScrapTitan\\docs\\referenzen\\eingang</code></li>
<li>Fertig mit allen %COUNT%? Schreib mir: <b>Paket fertig</b></li>
</ol>
<p><b>Wichtig:</b> %NOTE%</p>
%CARDS%
<script>
const T=%TEXTS%;
function copy(i,b){const done=()=>{const o=b.textContent;b.textContent="Kopiert!";setTimeout(()=>b.textContent=o,1500)};
const old=()=>{const a=document.createElement("textarea");a.value=T[i];document.body.appendChild(a);a.select();
document.execCommand("copy");a.remove();done()};
navigator.clipboard?navigator.clipboard.writeText(T[i]).then(done,old):old()}
</script></body></html>
"""
    note = note or "Mach zuerst Bild 1. Lade es dann bei Bild 2 bis %d mit hoch." % len(ITEMS)
    page = page.replace("%NUMBER%", number).replace("%COUNT%", str(len(ITEMS))).replace("%NOTE%", html.escape(note))
    page = page.replace("%CARDS%", "\n".join(cards)).replace("%TEXTS%", json.dumps(texts).replace("</", "<\\/"))
    (OUT / ("PAKET_%s.html" % number)).write_text(page, encoding="utf-8")


def main():
    (OUT / "eingang").mkdir(parents=True, exist_ok=True)
    (OUT / "eingang/.gitkeep").write_text("", encoding="utf-8")
    write_sheets()
    write_packet()
    print(len(ITEMS), "Bilder;", "kuerzester Prompt", min(len(full_prompt(i).split()) for i in ITEMS), "Woerter")


if __name__ == "__main__":
    main()
