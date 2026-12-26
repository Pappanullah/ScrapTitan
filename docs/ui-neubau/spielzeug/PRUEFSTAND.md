# Figma-Pruefstand Spielzeug-Stil

Datei: https://www.figma.com/design/dJPEn8nNO4yO2A3RLp5sJm (fileKey `dJPEn8nNO4yO2A3RLp5sJm`)

Alles aus Figma-Formen und eigenen SVG-Symbolen gebaut; kein Bild hochgeladen. Hintergrund ist ein Platzhalter.
Inhalt aus dem Code: Reiter aus `ShopWindow.luau`, Werte und Preise aus `Upgrades.luau` (Geldstand 500 ist ein Beispiel).
Schrift: Montserrat Black und Fredoka SemiBold als Ersatz, weil Figma kein Gotham hat; im Spiel GothamBlack und FredokaOne.

| Bild | Node | Stil |
|---|---|---|
| `figma/shop_pc_a.png` | 1:2 | A: Fenster flach #2A3170, helle Karten (Stilgesetzbuch) |
| `figma/shop_pc_b.png` | 1:137 | B: heller Rahmen, blaue Karten (wie Mockup) |
| `figma/shop_handy_b.png` | 1:272 | B auf 874x402, Knoepfe und Reiter 44 Punkte, Schrift ab 14 |

**Entscheidung 26.12.2026: Variante B** (heller Rahmen #4E59A6 nach #3A4286, blaue Karten). Damit ist M-1184/M-1189 festgelegt: zwei Fenstertoene.

## HUD (Stil B)

| Bild | Node | Groesse | belegte Flaeche |
|---|---|---|---|
| `figma/hud_pc.jpg` | 3:2 | 1920x1080 | 13 % |
| `figma/hud_pc_breit.jpg` | 3:136 | 1920x477 | 18 % |
| `figma/hud_handy.jpg` | 3:270 | 874x402 (2x) | 19 % |

In Figma durchsichtig gebaut, lokal ueber `docs/neubau-360/fotos/hud_szene_erkunden_sauber.jpg` gelegt (`hud_auf_foto.py`, nichts hochgeladen).
Gemessen in Figma: keine Ueberlappung, nichts ueber dem Rand, kleinste Schrift 14.
Nicht nachgebaut: Roblox-Leiste oben links, Stick, Sprungknopf, Lebensanzeige (Handy-Bild zeigt nur deren Platz).
Stand 26.12.2026: HUD abgenommen ("Passt so").

## Symbole (Mittelweg, Nutzerwunsch 26.12.)

Die selbst gezeichneten Symbole waren dem Nutzer zu eckig. Die Referenzpacks werden nicht nachgezeichnet (fremde Arbeit).
`symbole_veredeln.py` macht aus den eigenen Gemini-Symbolen `symbole_fein/` (41 Stueck): Aufkleber weg, Ecken rund, gleiche Navy-Kontur, gleiche Groesse.
`symbole_auflegen.py` legt sie lokal in die Figma-Bilder (Plaetze in `figma/plaetze.json`); nichts davon geht an Figma oder einen anderen Dienst.
Die Ergebnisse liegen in `figma/lokal/` und werden nicht committet, bis M-1026 (Gemini-Bedingungen) geklaert ist.

## Fenster, Fassung 2 (Stil B, nach "es geht noch schoener")

Farbiger Kopf je Fenster, Streifen und Punkte als Muster, weicher Glanz statt weisser Glanzpillen, tiefere Knopflippe,
Textschatten, Strahlen hinter Belohnungen. Das HUD hat dieselbe Behandlung (Glanz, Innenrand, Textschatten, Balkenstreifen).

| Fenster | Node | Kopf |
|---|---|---|
| Werkstatt (Knopf GEAR) | 7:2 | Orange |
| Karte | 7:137 | Cyan |
| Aufgaben | 7:243 | Gruen |
| Optionen Ton | 7:385 | Blau |
| Optionen Bild | 7:487 | Blau |
| Geschenk | 7:594 | Rot |
| Sammlung | 7:707 | Violett |
| Sieg | 7:826 | Gold |

Fassung 1 (Nodes 6:2 bis 6:414) bleibt in der Datei zum Vergleich.
Ein Inventar-Fenster hat das Spiel nicht; GEAR oeffnet die Werkstatt. Texte aus dem Code, Aufgaben und Zahlen sind Beispiele.
Gemessen in Figma: kleinster Knopf 46 hoch, kleinste Schrift 14, nichts ragt ueber den Rand, keine Ueberlappung von Texten und Symbolplaetzen.
Flickstellen in den Symbolen: Ursache M-1197, Ersatz ueber `GEMINI_PAKETE/PAKET_J.md`.
Stand: wartet auf die fuenf Bilder aus Paket J und das Bild-Ja. Offene Punkte: M-1191 bis M-1197. Die Pruefer-Runde fuer diese Fassung fehlt noch.

## Fenster, Fassung 3 (26.12., nach dem Bild-Ja zu Farben und Aufbau und "noch schoener")

Grosse gekippte Titelsymbole, Schliessknopf ueber der Ecke, Karten in Themen- und Seltenheitsfarben, Strahlen und Konfetti.
Symbole: 45 Stueck aus Paket J, geschnitten mit `symbole_schneiden_j.py` nach `symbole_j/` (lokal), aufgelegt mit `symbole_auflegen.py`.
Sie ersetzen `symbole_fein/`. HUD-Symbole groesser und leicht gedreht, Krake in der Titanleiste, Saegeblatt auf SCHNEIDEN.

| Fenster | Node |
|---|---|
| Werkstatt | 12:2 |
| Karte | 8:156 |
| Aufgaben | 8:314 |
| Optionen Ton | 8:476 |
| Optionen Bild | 8:607 |
| Geschenk | 8:755 |
| Sammlung | 12:210 |
| Sieg | 8:1044 |

Aus dem Code uebernommen: Ausruestung und Kosten (`GearConfig.luau`), Reisegebuehr (150 mal Inselwert), Tagesaufgaben
(`GadgetConfig.QUEST_ORDER`), Geschenkbetraege (`DailyRewardConfig.luau`), Sammlung 34 Eintraege (`IndexModal.luau`),
Siegmeldung (`RaidRewardService.luau`). Spielstaende (Geld, Stufen, Material) sind Beispiele.
Die Teilebilder der Sammlung sind Platzhalter (Krake); das Spiel zeichnet eigene Formen.
Stand: nicht im Spiel, nicht auf einem Geraet. Kurze Pruefer-Runde M-1202 bis M-1218 (nicht fuenf Beschwerden je Rolle).
