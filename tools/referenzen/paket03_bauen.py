"""Baut Paket 03 (die Bosse): PAKET_03.md, PAKET_03.html und je ein Datenblatt.

Die Sphinx fehlt hier, ihr Bild ist schon abgenommen.
Aufruf im Projektordner: python -X utf8 tools/referenzen/paket03_bauen.py
"""

import paket01_bauen as p

p.ITEMS.clear()

SPHINX = "dein Sphinx-Bild (Boss_ClockworkSphinx_modell_v1)"


def boss(ident, name, zone, mood, sign, colors, size, moving, lines):
    p.item(
        id=ident, cat="bosse", file=ident + "_modell_v1", upload=SPHINX,
        name=name, zone=zone, task="Großer Kampf am Ende der Zone; heute ein Stapel Klötze und Kugeln.",
        check=sign + " Vier Ansichten.",
        prompt=["Image type: orthographic 3D model reference sheet of one single boss creature for a toy-like "
                "game, a big friendly-looking but challenging machine built from scrap."] + lines + [
                    "It has a strong simple silhouette that is recognisable from far away, and the parts that "
                    "move are clearly separate pieces."],
        camera=p.FOUR_VIEWS,
        parts="limbs, joints, rivets and plates",
        sheet=dict(mood=mood, size=size, sign=sign, colors=colors, moving=moving,
                   pivots="an jedem sichtbaren Gelenk", states="ruht, holt aus, greift an, getroffen, zerlegt",
                   anim="Ruhe 3 s, Ausholen 1 s, Schlag 0,3 s, Zerlegen 2 s",
                   tris="höchstens 12000 Dreiecke; 1 gleichzeitig",
                   accept=["In allen vier Ansichten dasselbe Wesen?", "Bewegliche Teile klar getrennt?",
                           "Von weitem am Umriss erkennbar?"]),
    )


boss("Boss_RustKraken", "Tiefen-Krake", "Schrotthafen", "Mürrischer Hafen-Riese, der seinen Schrott nicht hergibt.",
     "Eine Krake mit Taucherglocken-Kopf und sechs dicken Fangarmen.", "65 % Rostrot #C4543C, 25 % Gold #FFBE3C",
     "Höhe 18, Breite 26 Studs (Spielfigur 5)", "beweglich: sechs Arme, Augen, Ventil",
     ["A huge octopus whose head is an old round diving bell in rust orange (#C4543C) with brass port-hole eyes "
      "with yellow irises (#FFBE3C), heavy eyebrow plates and a valve wheel on top.",
      "Exactly six thick arms made of clearly separated round segments, each ending in a brass claw or an "
      "anchor, curled so all six are countable. A wide grille mouth under the eyes."])
boss("Boss_BogMother", "Moor-Mutter", "Säure-Sumpf", "Gemütlich-unheimliche Glucke, die kleine Helfer ausbrütet.",
     "Ein runder Kessel-Bauch auf vier Beinen mit Deckel-Hut.", "55 % Moosgrün #468250, 25 % Violett #BE5AFF",
     "Höhe 16, Breite 20 Studs", "beweglich: vier Beine, Deckel, Kelle",
     ["A broad motherly machine: a big round cauldron belly in moss green (#468250) standing on four short stumpy "
      "pipe legs, a tilted lid worn like a hat, two large sleepy violet glowing eyes (#BE5AFF).",
      "A window in the belly shows violet bubbling liquid. On the back three small round egg-shaped pods. One "
      "arm holds a huge ladle, the other is a short hose with a nozzle."])
boss("Boss_FrostForeman", "Frost-Vorarbeiter", "Eis-Fabrik", "Strenger Chef, der nie Feierabend macht.",
     "Ein breiter Eis-Golem mit Bauhelm und Riesenfäusten.", "55 % Stahlblau #82A0C8, 25 % Eis-Cyan #5AE6FF",
     "Höhe 20, Breite 18 Studs", "beweglich: Arme, Beine, Kiefer, Helmlampe",
     ["A tall broad-shouldered worker golem in steel blue (#82A0C8) with a rounded hard hat with a lamp, a thick "
      "frosty moustache made of icicle shapes and small cyan eyes (#5AE6FF) under heavy brows.",
      "Very large square fists, short legs with wide boots, a chest hatch with a cyan cold core, ice crystals "
      "growing on both shoulders and a clipboard plate strapped to the belt, without any writing."])
boss("Boss_MagmaSmith", "Magma-Schmied", "Lava-Schmiede", "Stolzer Schmied, der gern angibt.",
     "Ein Schmied mit Ofen-Bauch und großem Hammer.", "55 % Dunkelbraun #5A3C42, 30 % Glut-Orange #FF821E",
     "Höhe 20, Breite 18 Studs", "beweglich: Hammerarm, Ofenklappe, Beine",
     ["A stocky blacksmith machine in dark warm brown (#5A3C42): the belly is a round furnace with an open grille "
      "door glowing orange (#FF821E), a small head with a welding visor pushed up and two orange eyes.",
      "Right arm holds one oversized square forging hammer, left hand is a pair of large tongs. Two short chimney "
      "pipes on the back, a leather apron made of riveted plates."])
boss("Boss_StormAdmiral", "Sturm-Admiral", "Himmels-Inseln", "Eitler Kapitän eines fliegenden Kahns.",
     "Ein fliegendes Schiff mit Gesicht, Kapitänshut und zwei Kanonen.", "55 % Nachtblau #505A96, 25 % Gelb #FFDC50",
     "Höhe 18, Länge 26 Studs", "beweglich: zwei Propeller, zwei Kanonen, Hut, Segel",
     ["A small flying boat with a face: a rounded hull in deep blue (#505A96) with a friendly stern face on the "
      "bow, one round monocle eye and a huge yellow (#FFDC50) captain's hat with a cog badge.",
      "Two fat toy cannons on the sides, two large propellers underneath, one short mast with a billowing cream "
      "sail shaped like a cloud, no flags with symbols."])
boss("Boss_LeviathanBell", "Glocken-Leviathan", "Tiefsee-Wrack", "Uralt, langsam und sehr laut.",
     "Ein Tiefsee-Fisch, dessen Körper eine große Glocke ist.", "55 % Tiefblau #285A82, 30 % Meergrün #78FFE6",
     "Höhe 20, Länge 26 Studs", "beweglich: Schwanz, Flossen, Klöppel, Lampe",
     ["An ancient deep-sea creature whose body is a great ship's bell lying tilted, in deep teal blue (#285A82), "
      "with a wide grinning mouth along the bell rim and a hanging brass clapper inside as tongue.",
      "Two broad plate fins, a segmented tail ending in an anchor, one glowing sea-green (#78FFE6) lantern on a "
      "bent stalk above two round eyes."])
boss("Boss_GridWarden", "Netz-Wächter", "Neon-Ruine", "Pingeliger Torwächter, der alles sperren will.",
     "Ein kantiger Wächter mit Bildschirm-Gesicht und Schild.", "55 % Indigo #32325A, 30 % Pink #FF46C8",
     "Höhe 20, Breite 16 Studs", "beweglich: Arme, Schild, Antennen, Kopf",
     ["A guard robot in dark indigo (#32325A) whose head is a rounded old box monitor showing two simple glowing "
      "magenta eyes (#FF46C8), with two bent antennae.",
      "One arm carries a large hexagon shield plate with glowing magenta edges, the other a stubby baton with a "
      "round light. Cables as thick loose loops at the shoulders, two sturdy legs."])
boss("Boss_CoreSovereign", "Kern-Herrscher", "Reaktor-Kern", "Der Endgegner: erhaben, ruhig, riesig.",
     "Ein schwebender König mit leuchtendem Kern und Krone aus Ringen.", "50 % Schiefer #5A5064, 35 % Gold #FFDC3C",
     "Höhe 28, Breite 24 Studs", "beweglich: drei Ringe, zwei Hände, Krone, Augen",
     ["The final ruler: a floating machine king in slate (#5A5064) with a big glowing golden core ball "
      "(#FFDC3C) in the chest held by three large separate brass rings, a calm face with two golden eyes.",
      "A crown of five fat cog teeth, two huge floating hands not attached to the body, a short cape made of "
      "overlapping metal plates, no legs, pointed bottom."])
boss("Boss_SkyWhale", "Himmels-Wal (Welt-Boss)", "alle Inseln", "Sanfter Riese, der Beute aus den Wolken regnet.",
     "Ein dicker fliegender Wal mit Propellern statt Flossen.", "65 % Himmelblau #5A8CDC, 25 % Creme #FFFAF0",
     "Länge 40, Höhe 18 Studs", "beweglich: Schwanz, zwei Propellerflossen, Maul",
     ["A very round friendly flying whale built from riveted blue plates (#5A8CDC) with a cream belly (#FFFAF0), "
      "big kind eyes and a wide smiling mouth.",
      "Instead of side fins two round propellers, a plate tail fluke, a small chimney as blowhole and a little "
      "wooden cargo basket hanging under the belly."])
boss("Boss_GoldColossus", "Goldener Koloss (Welt-Boss)", "alle Inseln", "Prahlerisches Sparschwein von einem Riesen.",
     "Ein goldener Riese mit Münzschlitz auf dem Kopf.", "75 % Gold #E6B428, 15 % Hellgold #FFFAB4",
     "Höhe 30, Breite 24 Studs", "beweglich: Arme, Beine, Kiefer",
     ["A giant made of polished gold (#E6B428): a huge round belly with a vault door dial, a coin slot on top of "
      "a small head, a wide grin and two pale glowing eyes (#FFFAB4).",
      "Arms built from stacks of thick coins, big round fists, short column legs. No money symbols or numbers."])
boss("Boss_SlagHeart", "Schlacken-Herz (Welt-Boss)", "alle Inseln", "Schwelender Klumpen mit Temperament.",
     "Ein glühendes Herz aus Schlacke auf vier Spinnenbeinen.", "60 % Schlackenbraun #6E3C32, 30 % Glut #FF7828",
     "Höhe 22, Breite 26 Studs", "beweglich: vier Beine, Rohre, Augen",
     ["A big heart-shaped boiler of dark slag brown (#6E3C32) with glowing orange cracks (#FF7828), two fierce "
      "but cartoonish eyes and thick brows.",
      "It walks on four jointed pipe legs, three short smoking exhaust pipes stick out of the top like arteries, "
      "riveted bands hold it together."])
boss("Boss_Hafenkrabbe", "Schrott-Krabbe (Hafen)", "Schrotthafen", "Kleiner Angeber mit großen Scheren.",
     "Eine breite Krabbe mit zwei ungleich großen Scheren.", "60 % Rostorange #C45A32, 25 % Gelb #FFCD2D",
     "Höhe 7, Breite 12 Studs", "beweglich: zwei Scheren, sechs Beine, Stielaugen",
     ["A wide flat crab in rust orange (#C45A32) made from an old lidded tin, two stalk eyes with yellow "
      "(#FFCD2D) rims, a small worried mouth.",
      "One oversized claw and one small claw, each clearly separate with a joint, exactly six short legs, a bent "
      "pipe and a cork sticking out of the shell."])


if __name__ == "__main__":
    p.write_sheets()
    p.write_packet("03", "die Bosse",
                   "Lade bei jedem Bild dein Sphinx-Bild mit hoch, dann sehen alle Bosse gleich gezeichnet aus.")
    print(len(p.ITEMS), "Bilder;", "kuerzester Prompt", min(len(p.full_prompt(i).split()) for i in p.ITEMS), "Woerter")
