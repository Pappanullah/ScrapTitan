"""Baut Paket 02 (die ersten fuenf Minuten): PAKET_02.md, PAKET_02.html und je ein Datenblatt.

Aufruf im Projektordner: python -X utf8 tools/referenzen/paket02_bauen.py
"""

import paket01_bauen as p

p.ITEMS.clear()

POSTER = "dein Stil-Poster (STIL_poster_blatt_v1)"


def sheet(mood, size, sign, colors, moving, pivots, states, anim, tris, accept):
    return dict(mood=mood, size=size, sign=sign, colors=colors, moving=moving, pivots=pivots, states=states,
                anim=anim, tris=tris, accept=accept)


p.item(
    id="WERK_cutter1", cat="werkzeug", file="WERK_cutter1_modell_v1", upload=POSTER,
    name="Rost-Brenner (erstes Werkzeug)", zone="überall", task="Das Ding, das man ab Sekunde 1 in der Hand hat.",
    check="Ein dickes kurzes Schneidgerät mit Griff und glühender Spitze, vier Ansichten.",
    prompt=[
        "Image type: orthographic 3D model reference sheet of one single handheld tool, a beginner's scrap "
        "cutting torch for a toy-like game.",
        "Size and proportions: short and fat, about half as long as a small toy person is tall; the grip is "
        "thick enough for a mitten hand.",
        "From back to front: a small round brass pressure tank (#E2A030) with two navy straps; a chunky body "
        "in rust orange (#C45A32) with four big rivets; a round pressure gauge with one needle and no numbers "
        "on top; a short wide barrel with three brass rings (#D49B4B); a stubby navy nozzle (#141824) with a "
        "small glowing orange flame tip (#FF8C2A). Below: a curved navy grip with a big cream trigger "
        "(#EDE8DA). One thick coiled hose runs from the tank to the barrel.",
        "Signature detail: the gauge on top. It looks homemade from spare parts but proud.",
    ],
    camera=p.FOUR_VIEWS,
    parts="rings, rivets and hose coils",
    sheet=sheet("Selbstgebaut und stolz darauf.", "Länge 3, Höhe 2 Studs (Spielfigur 5)", "Druckanzeige oben",
                "60 % Rostorange #C45A32, 30 % Messing #D49B4B, 10 % Glut #FF8C2A", "beweglich: Zeiger, Spitze; fest: Rest",
                "Griff an der rechten Hand", "aus, schneidet, überhitzt", "Zittern 0,1 s beim Schneiden",
                "höchstens 1500 Dreiecke; 1 je Spieler",
                ["Griff, Abzug, Tank, Anzeige da?", "Keine Zahlen auf der Anzeige?", "Sieht wie ein Werkzeug aus, nicht wie eine Waffe?"]),
)

p.item(
    id="AUSR_rucksack", cat="ausruestung", file="AUSR_rucksack_modell_v1", upload=POSTER,
    name="Rucksack leer bis übervoll", zone="überall", task="Zeigt ohne Zahlen, wie voll man ist.",
    check="Viermal derselbe Rucksack nebeneinander, jedes Mal voller.",
    prompt=[
        "Image type: 3D model reference sheet showing one single backpack in four fill states.",
        "The backpack: a rounded boxy canvas pack in warm tan (#D89A5B) with a roll-top lid, two navy straps "
        "(#141824), one front pocket with a brass button (#E2A030) and four corner rivets.",
        "State 1, far left: empty, slightly slumped, lid closed. State 2: half full, rounder, one brass cog "
        "peeking out. State 3: full, bulging, lid half open, cog, silver pipe and blue coil sticking out. "
        "State 4, far right: overflowing, a tall heap of cogs, pipes, coils and one green crystal, straps "
        "stretched tight, one bolt popping off.",
    ],
    camera="Camera: exactly four objects side by side, all the identical backpack seen from the same "
           "three-quarter back view, on one shared ground line, identical scale, clear space between them.",
    parts="straps, rivets and scrap pieces",
    sheet=sheet("Ein Rucksack, der immer noch ein Teil mehr will.", "Höhe 3 (leer) bis 5 (übervoll) Studs",
                "Schrott ragt oben raus", "70 % Sandbraun #D89A5B, 20 % Nachtblau, 10 % Messing", "beweglich: ganzer Rucksack",
                "am Rücken des Avatars", "leer, halb, voll, überquellend", "wippt beim Laufen 0,4 s",
                "höchstens 2000 Dreiecke; bis 12 sichtbar",
                ["Viermal derselbe Rucksack?", "Von Stufe zu Stufe klar voller?"]),
)

p.item(
    id="BEUTE_start", cat="beute", file="BEUTE_start_blatt_v1", upload=POSTER,
    name="Erste Beute (6 Dinge)", zone="Zahnrad-Wüste", task="Heute einfarbige Klötze; wird dauernd gesehen.",
    check="Sechs kleine Dinge in einer Reihe: Münze, Kern, vier Schrottteile.",
    prompt=[
        "Image type: an item sheet with exactly six small collectible game items in one row.",
        "Item 1: a fat gold coin (#E2A030) standing upright with a raised rim and a small embossed cog, no "
        "symbols or numbers. Item 2: an energy core, a glowing cyan glass ball (#3CC8FF) held in a brass cage "
        "of three rings. Item 3: a scuttler part, a sand yellow leg segment (#E2AA46) with a cream coil "
        "spring. Item 4: a beetle gear, a chunky rust orange cog (#C86238) with seven rounded teeth and a "
        "brass hub. Item 5: a big bouncy spring in light blue (#6EBEE6) with white end caps. Item 6: a mender "
        "clock, a small cream pocket watch body (#F0DC96) with a green glass face (#50DC78) and two hands.",
        "Every item has a bold simple silhouette that stays readable when very small.",
    ],
    camera="Camera: one single wide picture, six items side by side in three-quarter front view, identical "
           "scale, nothing overlapping.",
    parts="items",
    sheet=sheet("Kleine Schätze, die man einfach einsammeln will.", "je 1 bis 2 Studs", "klare Umrisse",
                "je Ding eine Leitfarbe", "beweglich: drehen und hüpfen", "Mitte", "liegt, fliegt zum Spieler",
                "dreht 2 s; Einsaugen 0,3 s", "je höchstens 500 Dreiecke; viele gleichzeitig",
                ["Genau sechs Dinge?", "Jedes auch ganz klein erkennbar?", "Keine Zahlen oder Zeichen?"]),
)


def enemy(ident, name, task, check, body_lines, parts, mood, size, sign, colors, pivots, tris, accept):
    p.item(
        id=ident, cat="gegner", file=ident + "_modell_v1", upload=POSTER + " und dein Sandflitzer-Bild",
        name=name, zone="Zahnrad-Wüste", task=task, check=check,
        prompt=["Image type: orthographic 3D model reference sheet of one single small enemy robot. It belongs "
                "to the same desert robot family as the scuttler in the second uploaded picture, but has a "
                "completely different silhouette."] + body_lines,
        camera=p.FOUR_VIEWS, parts=parts,
        sheet=sheet(mood, size, sign, colors, "beweglich: Beine und Sonderteil; fest: Rumpf", pivots,
                    "Ruhe, Angriffs-Warnung, getroffen, zerfallen; Elite: größer mit Leuchtaugen",
                    "Laufen, Warnung 0,8 bis 1 s, Treffer 0,15 s, Zerfallen 0,6 s", tris, accept),
    )


enemy("CogBeetle", "Zahnrad-Käfer (Gegner)", "Langsamer dicker Gegner, 3 gleichzeitig.",
      "Ein breiter schwerer Käfer mit großem Zahnrad auf dem Rücken, vier Ansichten.",
      ["Size and proportions: a little taller than a small toy person, very wide and heavy; a big round "
       "beetle shell, six short thick legs.",
       "From top to bottom: one large flat brass cog (#E2A030) with eight rounded teeth lying on the back; a "
       "rust orange shell (#C86238) split down the middle by a navy seam, with big rivets; a small navy head "
       "low at the front with two round amber eyes and heavy brows; two chunky brass pincers; six stubby navy "
       "legs with round feet.",
       "Personality: slow, stubborn, grumpy tank."],
      "cog teeth, legs, pincers and rivets", "Dickkopf, der nie ausweicht.", "Höhe 5, Breite 7, Tiefe 8,4 Studs",
      "Zahnrad auf dem Rücken", "60 % Rost #C86238, 30 % Messing, 10 % Nachtblau", "Beine an der Hüfte, Zahnrad in der Achse",
      "höchstens 3000 Dreiecke; 3 gleichzeitig", ["Genau sechs Beine?", "Zahnrad auf dem Rücken?", "Breiter als hoch?"])

enemy("SpringJumper", "Sprungfeder (Gegner)", "Springt den Spieler an, 4 gleichzeitig.",
      "Ein kugeliger Roboter auf einer einzigen dicken Sprungfeder, vier Ansichten.",
      ["Size and proportions: as tall as a small toy person; a round ball body sitting on one single thick "
       "coil spring with a flat round foot plate. No legs and no arms except two tiny flapping fins.",
       "From top to bottom: a small white propeller cap that does not spin yet; a light blue ball body "
       "(#6EBEE6) with a horizontal navy seam; two very large excited eyes glowing cream; an open grinning "
       "mouth; two tiny white fins at the sides; a thick silver-blue coil (#8FA0BD) with exactly four turns; "
       "a round navy foot plate with a white rim.",
       "Personality: over-excited, giggly, cannot stand still."],
      "coil turns, fins and eyes", "Kichernder Flummi.", "Höhe 6, Breite 3,6 Studs", "eine einzige Sprungfeder",
      "60 % Hellblau #6EBEE6, 30 % Silberblau, 10 % Weiß", "Feder unten, Kugel oben", "höchstens 2500 Dreiecke; 4 gleichzeitig",
      ["Nur eine Feder, keine Beine?", "Vier Windungen?", "Fröhlich und frech?"])

enemy("DustDevilBot", "Staubwirbel (Gegner)", "Rennt geradeaus auf den Spieler zu, 4 gleichzeitig.",
      "Ein Kreisel-Roboter, unten schmal, oben breit, mit zwei Armen, vier Ansichten.",
      ["Size and proportions: a little taller than a small toy person; shaped like a spinning top, narrow "
       "point at the bottom, wide at the top.",
       "From top to bottom: a small orange glowing knob (#FF783C); a wide orange ring (#FF8A1F) with four "
       "scoop-shaped blades; a sand brown drum body (#B4966E) with a navy band; one fierce goggle visor with "
       "two cream eyes; two short bent scoop arms; a stack of two smaller navy rings; a pointed steel tip.",
       "Personality: hot headed, always charging, a bit dizzy."],
      "blades, rings and arms", "Heißsporn mit Drehwurm.", "Höhe 6, Breite 6,4 Studs", "Kreisel-Form",
      "60 % Sandbraun #B4966E, 30 % Orange, 10 % Nachtblau", "Ringe um die Hochachse", "höchstens 2500 Dreiecke; 4 gleichzeitig",
      ["Unten spitz, oben breit?", "Vier Schaufelblätter?", "Klar anders als die Sprungfeder?"])

enemy("ClockMender", "Uhrwerk-Heiler (Gegner)", "Heilt die anderen; soll man zuerst erkennen.",
      "Ein schwebender Sanitäts-Roboter mit Uhr und grünem Kreuz, vier Ansichten.",
      ["Size and proportions: about as tall as a small toy person; a round body that hovers above a single "
       "small wheel; taller than wide.",
       "From top to bottom: a green glass healing lamp (#50DC78) on a short stalk; a cream round head-body "
       "(#F0DC96) with a clock face on the belly without numbers and two brass hands; two kind half-closed "
       "green eyes and little round spectacles; a green plus sign badge on each side; two thin arms, one "
       "holding an oil can and one a wrench; a navy stem with one small wheel.",
       "Personality: fussy, caring old watchmaker."],
      "arms, badges and clock hands", "Besorgter alter Uhrmacher.", "Höhe 5, Breite 4 Studs", "grüne Lampe und Plus-Zeichen",
      "60 % Creme #F0DC96, 30 % Messing, 10 % Grün #50DC78", "Arme an der Schulter, Zeiger in der Mitte",
      "höchstens 2500 Dreiecke; 2 gleichzeitig", ["Grüne Lampe oben?", "Ölkanne und Schraubenschlüssel?", "Keine Zahlen auf der Uhr?"])

p.item(
    id="LAND_wueste_bausatz", cat="landschaft", file="LAND_wueste_bausatz_blatt_v1",
    upload="dein Wüsten-Insel-Bild (LAND_GearDesert_stimmung_v1)", name="Wüsten-Bausatz (8 Teile)",
    zone="Zahnrad-Wüste", task="Daraus wird die heute fast leere Insel voll gebaut.",
    check="Acht einzelne Deko-Dinge in zwei Reihen.",
    prompt=[
        "Image type: a prop kit sheet for the desert island shown in the uploaded picture, with exactly eight "
        "separate props in two rows of four.",
        "Row 1: a round green cactus (#35C94A) with two arms and screw-head blossoms; a spiky tin bush; a "
        "clump of coil spring grass; a palm tree with a ringed metal trunk and five broad leaves.",
        "Row 2: a group of three rounded orange rocks (#D89A5B); a half buried giant brass cog (#E2A030); a "
        "leaning wooden fence segment with three posts; a brass lantern on a short post with a warm glass.",
    ],
    camera="Camera: eight objects in a grid, each in the same three-quarter front view, nothing overlapping, "
           "wide space between them.",
    parts="props, leaves and posts",
    sheet=sheet("Werkstatt-Wüste: alles sieht gebaut aus, auch die Pflanzen.", "Gras 2 bis Palme 14 Studs",
                "Schraubenköpfe als Blüten", "Sand, Fels, Messing, Grün", "beweglich: Palmblätter wiegen",
                "unten in der Mitte", "Tag, Nacht", "Wiegen 3 s", "je höchstens 1500 Dreiecke; vielfach wiederverwendet",
                ["Genau acht Dinge?", "Jedes einzeln und vollständig zu sehen?", "Gleicher Stil wie die Insel?"]),
)

p.item(
    id="ICON_spiel", cat="extra", file="ICON_spiel_bild_v1", upload="dein Kraken-Bild (anker_vorlage_rostkrake.jpg) und dein Stil-Poster",
    name="Spiel-Symbol", zone="alle", task="Entscheidet, ob jemand auf das Spiel tippt.",
    check="Quadratisches Bild: riesiger Roboter-Krake, davor die kleine Figur mit Schneider.",
    prompt=[
        "Image type: a square game icon painting for a toy-like video game.",
        "Scene: a giant friendly-fierce rusty robot octopus fills most of the frame, big glowing eyes; in the "
        "lower front a small blocky salvager with an orange helmet (#FF8A1F) and a blue jacket (#1EA7FF) "
        "raises a glowing cutting torch; a few brass cogs and coins fly through the air.",
        "Composition: very bold, only two main characters, strong contrast, bright blue sky behind, readable "
        "at the size of a fingernail.",
    ],
    camera="Camera: one single square picture, low dramatic viewpoint, both characters fully inside the frame.",
    background="Background: bright blue sky with a soft sunburst, nothing else.",
    parts="characters and cogs",
    sheet=sheet("Klein gegen riesig, und man will mitmachen.", "quadratisch", "Riese und Winzling", "Blau, Orange, Gold",
                "-", "-", "-", "-", "-", ["Quadratisch?", "Auf Daumennagel-Größe erkennbar?", "Keine Schrift?"]),
)

p.write_sheets()
p.write_packet("02", "die ersten fünf Minuten",
               "Die Reihenfolge ist egal. Lade bei jedem Bild die genannte Vorlage mit hoch.")
print(len(p.ITEMS), "Bilder")
