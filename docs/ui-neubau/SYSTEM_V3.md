# SYSTEM V3 (UI-Gipfel, Welle 2)

Stand 25.12.2026. Spezifikation des Design-Systems v3 fuer SCRAP TITAN. Grundlage: `PRINZIPIEN.md` (87 Prinzipien), `ANALYSE_REFERENZEN.md`, Figma-Variablen v2 (Datei "Scrap Titan UI Kit", Sammlungen "Farben" und "Masse"), Code-Stand `src/client/ui/UiTheme.luau`. Bewegung steht in `BEWEGUNG_V3.md`, Ideen in `IDEEN_V3.md`.

## 0. Regeln fuer dieses Dokument

- Freigabe-Gesetz: Ins Spiel (`src/`) kommt nichts, bevor der Nutzer nach Vorher/Nachher-Bildern ausdruecklich "schoen" sagt. Dieses Dokument ist Entwurf (Stufe D). Zahlen, die ich gerechnet habe, tragen "C" (Rechenskript `messskripte/kontrast_v3.py`, wiederholbar); Entwurfswerte tragen "D"; Vermutungen "E".
- Alle 12 Gesetze aus `CLAUDE.md` gelten. Insbesondere: keine Glyphen (Symbole sind gezeichnet), nur echte `UiTheme.COLORS`-Keys, Navy-Kontur auf jedem Objekt, harter Versatzschatten (kein weicher), Licht von oben links, `LightInfluence = 0`, LowVfxMode/DisableCameraShake/MuteAudio/HideDamageNumbers respektieren.
- Neue Tokens werden zuerst in `UiTheme.luau`-Kommentar dokumentiert und erst nach "schoen" angelegt (Abschnitt 11). Bis dahin nur Figma-Variablen.

## 1. Farbe als System (3.1)

### 1.1 Neutral-Geruest (gemeinsam fuer alle Bereiche), gemessen aus Figma-Variablen v2

| Rolle | Figma-Variable | Hex | Code-Key (heute) |
|---|---|---|---|
| Kontur auf allem | kontur/dunkel | #0E111E | OUTLINE (14,17,30) |
| Fenster oben/unten | flaeche/fenster-oben, -unten | #35559F / #25427F | (kein Key, Verlauf) |
| Karte | flaeche/karte | #1B274F | BG_DARK (24,30,56) ist #181E38, nahe; BG_PANEL #1C2340 |
| HUD | flaeche/hud | #161C3E | BG_VOID #101326 / BG_DARK |
| Reiter aus | flaeche/reiter-aus | #1B2A57 | - |
| Eingabefeld | flaeche/feld | #101830 | BG_VOID |
| Pille | flaeche/pille | #2A3868 | BG_ELEVATED #262F54 |
| Text | text/haupt, text/gedaempft, text/dunkel | #FFFFFF, #A9B8E0, #0E111E | TEXT_MAIN, TEXT_DIM #C4CEE8, OUTLINE |

Hinweis (ehrlich): Figma-v2 und `UiTheme.COLORS` stimmen bei den Neutralfarben nicht exakt ueberein (z. B. TEXT_DIM #C4CEE8 im Code, #A9B8E0 in Figma). Beim Einbau zieht der CODE-Wert, die Figma-Variable wird angepasst (Entscheidung Welle 3: Figma folgt dem Code, damit nichts im Spiel umgefaerbt werden muss).

### 1.2 Farbfamilien mit 5 Stufen (Licht, Hell, Mittel, Dunkel, Boden), C

Hell = Verlaufsanfang (oben), Dunkel = Verlaufsende (unten), Mittel = 50/50-Mischung, Licht = Hell mit 50 Prozent Weiss (Kantenlicht, Glanzpunkt), Boden = Knopfboden. Gold und Rosa haben kein Boden-Token in v2: Boden = Dunkel um 35 Prozent abgedunkelt.

| Familie | Licht | Hell | Mittel | Dunkel | Boden | weiss/Mittel | navy/Mittel |
|---|---|---|---|---|---|---|---|
| Gruen | #A6E3AC | #4CC85A | #35A645 | #1E8530 | #14602A | 3,14 | 5,99 |
| Orange | #FFE0A6 | #FFC04D | #F09E26 | #E07B00 | #A85A00 | 2,18 | 8,61 |
| Cyan | #A6E8FF | #4DD2FF | #30A2DC | #1272B8 | #0C5488 | 2,87 | 6,56 |
| Rot | #FFBCBE | #FF7A7C | #F2595C | #E5383B | #A02427 | 3,30 | 5,69 |
| Lila | #ECCCFE | #D898FD | #BE72F2 | #A44BE6 | #6F2AA8 | 3,05 | 6,15 |
| Stahl | #E4EAF2 | #C9D4E6 | #ACBACE | #8FA0B5 | #5C6B81 | 1,97 | 9,55 |
| Gold | #FFF0BC | #FFE27A | #F0C145 | #E0A010 | #92680A | 1,69 | 11,11 |
| Rosa | #FFC6D1 | #FF8CA3 | #F06380 | #E03A5E | #92263D | 3,09 | 6,09 |

Figma-Umsetzung (Welle 3): je Familie 5 Variablen `farbe/<familie>/licht|hell|mittel|dunkel|boden` in einer neuen Sammlung "Farben v3" (Scopes: FRAME_FILL, SHAPE_FILL; code syntax `var(--farbe-gruen-hell)`), die v2-Namen bleiben bis "schoen".

### 1.3 Eine Farbwelt je Bereich (gemeinsames Neutral-Geruest)

| Bereich | Kopf- und Akzentfamilie | Begruendung |
|---|---|---|
| Werkstatt, Upgrades | Orange (warm) | Blech, Funken; heute schon Standardkopf |
| Shop | Orange mit Gold-Akzent (Golden-Orange) | Wert und Geld; Preis in Gold |
| Karte, Zonen | Cyan | Entdecken, Wasser, Orientierung |
| Talente, Stil, Sammlung | Lila | Seltenes, Persoenliches |
| Aufgaben, Pass, Geschenk | Gruen (Fortschritt) mit Gold fuer Belohnung | Erfolg |
| Gefahr, Verwerfen, Verkaufen-Bestaetigung | Rot | Warnung; immer mit zweitem Kanal (Symbol, Text) |
| Einstellungen, Drohnen | Stahl | neutral, technisch |

### 1.4 Modi (Standard, Tag, Nacht, Farbenblind) als Variablen-Modi

Entwurf (D), Werte werden in Welle 3 pro Bildschirm neu gemessen:

| Modus | Regel | Pruefung |
|---|---|---|
| Standard | Werte aus 1.1 und 1.2 | gemessen (C) |
| Tag | Fenster-Flaechen +6 Prozent Helligkeit, Kopf -4 Prozent Saettigung (heller, ruhiger gegen helle Welt) | Weiss/Fenster-oben bleibt mindestens 5,3 (C, Worst-Case 12 Prozent Weiss-Mischung) |
| Nacht | Fenster-Flaechen -15 Prozent Helligkeit, Kopf -8 Prozent Helligkeit; Text unveraendert | Weiss/Fenster steigt, Kontur bleibt |
| Farbenblind | 1) Seltenheit: Form ist Pflicht (Gesetz) und bekommt im Modus zusaetzlich ein Muster im Rahmen (Strichel, Punkte, Welle). 2) Erfolg/Gefahr: zusaetzliches gezeichnetes Symbol an jedem Text. 3) Erfolg-Gruen wandert nach Blaugruen (#2EC4B6, D), Gefahr nach Orangerot (#FF7A45, D) | CVD-Simulation unten |

CVD-Simulation (C, Machado 2009, Staerke 1,0, Farbabstand Delta E ueber Lab, kritisch unter 12), Seltenheit mittlerer Ton:
- Normal: kleinster Abstand Gewoehnlich/Selten 28,0. Alle 21 Paare ueber 28.
- Deuteranopie: kritisch nur Gewoehnlich/Secret-Rosa (11,8). Protanopie: kritisch nur Ungewoehnlich/Legendaer (10,1). Tritanopie: keine.
- Erfolg/Gefahr: Deuteranopie 21,2, Protanopie 51,8, Tritanopie 118,6: ausreichend, trotzdem Symbol Pflicht.
- Folge: Form der Eckmarke (Gesetz) ist nicht Kosmetik, sondern traegt die Unterscheidung bei 2 von 21 Paaren. Secret wird nach Nutzerentscheid ohnehin Navy mit Regenbogenrand (nicht mehr Rosa): die Paare mit Secret entfallen.

### 1.5 Kontrast-Messung (C), real aus den Figma-Werten gerechnet

Ziel: Text 4,5 zu 1, grosse Schrift (ab 24 px normal oder 18,66 px fett) 3 zu 1.

| Kombination | Wert | Urteil |
|---|---|---|
| Weiss auf Fenster oben / unten | 7,12 / 9,70 | ok |
| Weiss auf Karte / HUD / Feld / Pille / Reiter-aus | 14,49 / 16,54 / 17,57 / 11,27 / 13,86 | ok |
| Gedaempft (#A9B8E0) auf Fenster-oben | 3,60 | FEHLT (unter 4,5) |
| Gedaempft auf Fenster-unten / Pille / Karte / HUD | 4,91 / 5,70 / 7,33 / 8,36 | ok |
| Akzent-Text Lila auf Karte / Fenster-unten | 4,36 / 2,92 | FEHLT; Lila-Text nur als Stufe "Hell" (6,78 auf Karte) oder "Licht" |
| Akzent-Text Gefahr (#FF6B6B) auf Fenster-unten | 3,50 | FEHLT; auf Karte/HUD 5,22 / 5,96 ok |
| Cyan, Gold, Erfolg, Orange als Text auf Karte | 7,36 / 10,27 / 11,40 / 7,45 | ok |
| Weiss auf Knopf OBEN (Hell) | Gruen 2,16, Orange 1,63, Cyan 1,75, Rot 2,52, Lila 2,14, Stahl 1,50 | tragen nur ueber die Kontur |
| Weiss auf Knopf UNTEN (Dunkel) | Gruen 4,72, Orange 3,00, Cyan 5,09, Rot 4,23, Lila 4,44, Stahl 2,67 | teils ok |
| Weiss auf Knopf MITTE | siehe 1.2 | Gruen 3,14, Rot 3,30, Lila 3,05, Rosa 3,09 ok fuer grosse Schrift; Orange 2,18, Cyan 2,87, Stahl 1,97, Gold 1,69 FEHLEN |
| Navy (#0E111E) auf Knopf MITTE | 5,99 bis 11,11 | durchweg ok |
| Weiss auf Kontur (#0E111E) | 18,79 | ok |
| Seltenheits-Karten, weiss auf Verlauf oben/unten | Gewoehnlich 1,81/3,47, Legendaer 1,28/2,28 | Name steht deshalb auf dunkler Namensplatte, nie direkt auf der Seltenheitsfarbe |

Regeln daraus (D, verbindlich ab Welle 3):
1. **Knopfschrift:** Familien Gruen, Rot, Lila, Rosa: weisse Schrift mit Navy-Kontur (grosse Schrift, Stufe mindestens 18 fett). Familien Orange, Cyan, Stahl, Gold: Navy-Schrift ohne weisse Kontur (navy/Mittel 6,56 bis 11,11) oder weiss mit Kontur erst nach Verdunklung der Mitte (Orange 16 Prozent, Cyan 4 Prozent). Entscheidung: Orange/Gold/Stahl = Navy-Schrift, Cyan = weiss mit Kontur, damit sich Orange (SHOP, Werkstatt) lesbar vom Rest abhebt.
2. **Gedaempfter Text** nur auf Karte, HUD, Feld, Pille und Fenster-unten, nie auf dem Fensterkopf-Verlauf oben.
3. **Akzent als Text** nur Stufe Hell oder Licht, nie die Knopffarbe; auf Fenster-unten zusaetzlich nur Gold, Orange, Cyan, Erfolg.
4. **Namen auf Seltenheitskarten** immer auf dunkler Platte (Navy, 80 Prozent Deckkraft), nie direkt auf der Seltenheitsfarbe.
5. **Jede Text-Grund-Kombination** wird in Welle 3 am gerenderten Figma-Bild nachgemessen (Skript `messskripte/kontrast_v3.py` liest Hex-Paare), nicht geschaetzt.

Konsequenz fuer den Stand v2 (eigener Fehler, ehrlich): Meine v2-Knoepfe in Orange, Cyan und Stahl haben weisse Schrift mit Mittel-Kontrast 1,97 bis 2,87; sie sind nur ueber die Kontur lesbar, wie die Referenzen. Das erfuellt unser eigenes Ziel nicht und wird in v3 korrigiert.

### 1.6 Atmosphaere: Fensterfarbe folgt der Umgebung (D, mit Messwert C)

- Mischung der Zonenfarbe in `flaeche/fenster-oben/unten`: Standard 0 Prozent, hoechstens 12 Prozent, nur Fenster-Flaeche (nicht Kontur, nicht Text, nicht Knopf).
- Worst-Case gemessen (C), Weiss auf Fenster-oben bei 12 Prozent Mischung: warm 6,49, kalt 5,82, gruen 6,18, lila 6,58, rot 6,82, Tag-Weiss 5,35. Alles ueber 4,5, die Lesbarkeit bleibt.
- Zonenfarben: Hafen warm (#FF8A3D), Wasser/Karte kalt (#3DDCFF), Giftzone gruen, Tiefe lila, Boss rot. Tageszeit: Tag +6 Prozent Helligkeit (Modus Tag), Nacht Modus Nacht; Wechsel ueber 1,2 s Tween, damit nichts springt.
- Gedaempfter Text wird bei Tint nicht auf Fenster-oben gesetzt (Regel 2): damit bleibt er sicher (auf Karte 7,33 und mehr).

## 2. Material, Licht und Textur (3.2)

### 2.1 Licht-Gesetz fuer jedes Objekt (Licht oben links)

1. Hauptlicht: Verlauf hell (Hell) oben nach dunkel (Dunkel) unten, Helligkeitsabstand 30 bis 40 Prozent (Referenzen 35 bis 45, P-15).
2. Kantenlicht: 1 bis 2 px Rand in der Stufe "Licht", nur oben und links (zwei schmale Frames oder UIStroke mit UIGradient 135 Grad).
3. Schattenseite: 1 bis 2 px Rand in der Stufe "Dunkel" unten und rechts.
4. Reflexpunkt: genau ein Glanzpunkt in der Stufe "Licht" (nie reines Weiss, P-16), oben links im oberen Drittel.
5. Glanz: genau ein diagonaler Balken (Hell mit 25 Prozent Deckkraft) im oberen Drittel.
6. Versatzschatten: hart, 4 bis 6 px nach unten und rechts, Farbe Boden-Stufe bzw. Navy mit 55 Prozent Deckkraft; kein weicher Schatten (P-18).
7. Kontur: Navy `#0E111E`, Fenster 4, Karte und Knopf 3, Icon 2 bis 3 px (P-11).

### 2.2 Sechs Materialien als Rezepte

| Material | Wofuer | Verlaufsfolge | Glanzform | Kantenlicht / Innenschatten | Muster | Rauschen | Verhalten bei Druck |
|---|---|---|---|---|---|---|---|
| Lackiertes Blech | Knoepfe | Hell -> Mittel -> Dunkel (3 Haltepunkte 0/45/100 Prozent) | Diagonalbalken oben | Licht oben links 2 px / Dunkel unten rechts 2 px | keins | 0 | Boden sinkt 4 bis 6 px, Glanz bleibt, Verlauf wird 8 Prozent dunkler |
| Gebuerstetes Metall | Fensterrahmen, Kopfband | Stahl-Hell -> Stahl-Mittel, Rahmenfarbe als Tint 20 Prozent | schmaler Streifen ueber den ganzen Kopf | Licht 2 px oben | feine Horizontalstreifen 1 px alle 4 px, Kontrast 6 Prozent | 0 | statisch |
| Gummi | Griffe, Reiterbasis, Schieber-Knauf | Dunkel -> Boden, matt | kein Glanz, nur Kantenlicht 1 px | Licht 1 px | Reifenprofil: Rauten alle 12 px, Kontrast 8 Prozent | 0 | Knauf quetscht 4 Prozent (Squash) |
| Glas | Karten-Streifen, Sichtfenster, Slots | Navy 70 Prozent Deckkraft -> Navy 90 | breiter Schraegbalken, 12 Prozent | Licht 1 px oben | keins | 0 | Sichtfenster bleibt ruhig |
| Leder/Stoff | Beutel, Rucksack-Leiste | Orange/Braun-Mittel, matt | kein Glanz | Naht: gestrichelte Linie 2 px in Dunkel, Strich 6 px / Luecke 4 px | Webmuster Karo alle 8 px, Kontrast 6 Prozent | 0 | Fuellung wippt 2 px |
| Leuchtmasse | Energie, Seltenheit, Fund | Licht im Kern -> Hell am Rand (radial) | Halo 8 bis 12 px, Deckkraft 35 Prozent | kein | langsame Pulsation (siehe Bewegung "Atmen") | 0 | Halo +30 Prozent kurz beim Treffen |

### 2.3 Texturen nativ in Roblox (kein Bild, ausser Rauschen)

- UIGradient-Stapel: Verlauf, Glanz, Kantenlicht; je Objekt 2 bis 3 Gradienten.
- Streifen: halbtransparente Frames im Raster (nur in Kopfband und Glas), Muster 6 bis 10 Prozent Kontrast (Stilgesetz), Periode ein Wert je Fenster (Handy 750 breit: 24 px, D).
- Punktraster/Nieten: Nieten nur an Fensterecken und Titelplakette (4 bis 8 je Fenster, nicht flaechendeckend), als kleine Frames mit UICorner.
- Kratzer: 3 bis 5 duenne Linien (Frames 2 px) pro Fenster, feste Positionen, 10 Prozent Deckkraft, nur Standardmodus.
- Rauschen: ein einziges kleines Kachelbild (64x64) ueber die erlaubten Asphalt-Dateien (`AsphaltPbrAssets.luau`), Deckkraft 4 Prozent, nur auf Fensterkopf. Noch nicht angelegt (Entscheidung nach "schoen").
- Budget (E, Schaetzung aus dem Aufbau, im Studio zu messen): Knopf mit Boden, Flaeche, Glanz, Kante, Text = ca. 11 Instanzen; Karte mit Platte, Marke, Symbol, Streifen, Preis = ca. 26; Fenster mit Rahmen, Kopf, Plakette, 4 Nieten, 8 Karten = ca. 330. Ziel unter 400 je offenem Fenster. Reicht knapp: darum Texturen strikt begrenzen.
- LowVfxMode: Nieten, Kratzer, Rauschen, Streifen, Glanz-Animation und Parallax aus; Verlauf, Kontur, Kantenlicht, Versatzschatten bleiben. Die Flaechen bleiben schoen (Prinzip P-82).

### 2.4 Tiefe: mindestens 4 Ebenen je Fenster

1. Abdunklung des Hintergrunds (60 Prozent, Fund 68 Prozent).
2. Fensterrahmen mit Versatzschatten.
3. Tablett (Koerperflaeche) mit Karten.
4. Schwebende Plaketten (Titelplakette, Preisplakette, NEU-Band, Eckmarke), 6 bis 10 px ueber der Karte, mit eigenem hartem Schatten.
5. Optional Ebene 5: Fund-Hero oder Titan-Vorschau.

Parallax (OPTION, abschaltbar, E): Ebene 4 bewegt sich 3 px, Ebene 3 1,5 px, Ebene 2 0 px bei Neigung von Maus/Finger (Mausposition relativ zur Fenstermitte); nur auf PC und Tablet, nie auf dem Handy-Standard; aus im LowVfxMode und bei "Reduzierte Bewegung".

## 3. Typografie (3.3)

Schrift: Fredoka One (Figma) = `Enum.Font.FredokaOne` (Roblox). Weiss, Navy-Kontur, kleiner harter Schatten nach unten.

| Stufe | px | Zweck | Kontur | Schatten | Zeilenhoehe |
|---|---|---|---|---|---|
| 14 | 14 | Nebentext, Beschriftung auf Kachel, Mindestgroesse | 2 | 0 | 1,2 |
| 16 | 16 | Fliesstext, Listenzeile, Quote | 2 | 0 | 1,2 |
| 18 | 18 | Knopf, Namen auf Karten | 2,5 | 1 | 1,15 |
| 22 | 22 | Kartentitel, Reiter, Preise | 3 | 1 | 1,1 |
| 28 | 28 | Fenstertitel | 3 | 2 | 1,1 |
| 36 | 36 | Geld, grosse Werte | 4 | 2 | 1,0 |
| 48 | 48 | Fund-Banner, Stufentitel | 5 | 3 | 1,0 |

- Stufenverhaeltnis 14 : 16 : 18 : 22 : 28 : 36 : 48 = 1 : 1,14 : 1,29 : 1,57 : 2,0 : 2,57 : 3,43. Geld (36) zu Nebentext (14) = 2,57, in der Spanne der Referenzen (2,5 bis 4,2, P-26). Mindestgroesse 14 px = 3,7 Prozent der Handyhoehe 381 (P-28).
- Konturdicke: 13 bis 15 Prozent der Schrifthoehe (P-25).
- Zahlen (P-29, P-31):
  - Tausendertrennung nach Sprache (DE Punkt, EN Komma). Kurzform ab 10.000: K, M, B, T. Beispiel 1.250 und 12,5K.
  - Zuwachs gruen mit gezeichnetem Aufwaerts-Pfeil, Verlust rot mit Abwaerts-Pfeil (Bild, kein Textzeichen).
  - Zeit MM:SS, ab einer Stunde H:MM:SS; Einheit steht beim Wert (P-30).
  - Vorher > Nachher: "360" Pfeil-Bild "440", Nachher gruen.
- DE und EN: DE-Texte sind oft 30 Prozent laenger. Regel: Jedes Textfeld bekommt Platz fuer den laengeren Text plus 10 Prozent; die laengste Uebersetzung je Element wird in Phase D mit `TextService:GetTextBoundsAsync` gemessen (Messplan) und in einer Tabelle je Fenster festgehalten. `TextScaled` ist verboten (Groessen-Sprung), `TextTruncate` nur bei Namen.
- Textanimation (Details `BEWEGUNG_V3.md`): Zahlen rollen hoch (Zaehleffekt), Zuwachs fliegt als "+1.250" zur Geld-Pille, Titel schwingen leicht ueber.

## 4. Form und Raster (3.4)

- Raster: 8 px mit 4-px-Halbschritten. Variablen `abstand/xs=4, s=8, m=12, l=16, xl=24` existieren. Ein Gap je Fenster (P-39), 8 bis 11 Prozent der Kartenhoehe.
- Radien (Figma v2 existiert): Fenster 24, Karte 18, Knopf 16, Pille 20, klein 10. Bewusste Abweichung von den Referenzen (diese haben fast eckige Fenster): Candy-Scrap-Stil ist runder. Entscheidung D: bleibt, weil Radius/Hoehe des Fensters (24 von 381 = 0,06 am Handy) noch klein ist.
- Konturen: `strich/dick=4`, `mittel=3`, `duenn=2`.
- Tippflaechen: mindestens 44 px, Hauptknopf mindestens 56. Unsichtbare Vergroesserung: Schalter 56x32 auf 56x44, Haken 36 auf 44, Regler-Knauf 16 auf 44 Hoehe.
- Sicherheitsrand mindestens 3 Prozent (Handy 750x381: 22 px waagrecht, 11 px senkrecht; die Figma-Bildschirme nutzen 24/12).
- Roblox-eigene Leisten (bisher Vermutung, Stufe E): oben links Menu-Knopf und Chat auf dem PC, am Handy Notch und Home-Streifen. Nicht schaetzen: im Spiel mit `GuiService:GetGuiInset()`, `ScreenGui.ScreenInsets` und `GuiService.SafeZoneOffsets` messen und je Geraet in `BEWEISE.md` eintragen. Bis dahin: oben links 64 x 64 px frei lassen (Schaetzung, E).
- Ergonomie (Handy Querformat, E, zu pruefen am echten Geraet = Stufe A):

| Zone | Lage in 750x381 | Inhalt |
|---|---|---|
| Daumen rechts, Kern | rechts 28 Prozent Breite, untere 62 Prozent Hoehe (x 540 bis 750, y 145 bis 381) | Hauptaktion (Schnitt, Einsammeln, Kaufen), groesstes Ziel |
| Daumen links, Kern | links 24 Prozent Breite, untere 62 Prozent (x 0 bis 180, y 145 bis 381) | Bewegung (Roblox-Steuerung), nichts Wichtiges darueber |
| Mitte unten | x 250 bis 500, y 290 bis 381 | Leiste (Beutel, Fortschritt), selten tippen |
| Oben Mitte/links/rechts | y 0 bis 100 | Anzeigen (Geld, Titel), seltene Handlungen (Einstellungen, Mehr) |
| Totzone | Mitte, y 100 bis 290 | Spielwelt, kein UI ausser Hinweisen (Pfeile) |

## 5. Symbole (3.5)

- Zeichenstil: Navy-Kontur in Lock-Dicke (3 Prozent der Symbolbreite, auf 64 px = 2 px), 3 Toene (Hell, Mittel, Dunkel) + ein Glanz + ein Glanzpunkt, Licht oben links, 64-px-Raster, Pruefung bei 24 und 48 px. Ein Bild je Sache durch alle Fenster.
- Bestand (Figma "Icons", v2): Saege, Beutel (orange = SHOP), Stiefel, Magnet, Muenze, Zahnrad, Shop (gruen, widerspricht Gesetz, wird entfernt), Mehr, Haken, Pfeil, Rucksack (gruen = Bag), Krone-Zahnrad.
- Fehlend, in Welle 3 zu zeichnen (Namen): Talente, Stil, Pass, Sammlung, Handel, Secret, Tauschen, Werkzeug, Drohne neu, Titan-Auge als Bullauge, Schloss, Pfeil auf/ab (Zuwachs/Verlust), Fragezeichen-Silhouette, Kaufen-Wagen entfaellt (SHOP-Tasche reicht).
- Seltenheit immer Farbe PLUS Form (Gesetz):

| Stufe | Form (Eckmarke) | Farbfamilie | Besonderheit |
|---|---|---|---|
| Gewoehnlich | Kreis | grau (Karte gewoehnlich) | - |
| Ungewoehnlich | Quadrat | Gruen | - |
| Selten | Raute | Cyan/Blau | - |
| Episch | Sechseck | Lila | - |
| Legendaer | Stern, golden gefuellt | Gold | Glanzstreifen alle 4 bis 6 s |
| Mythisch | Funke | Rosa | Holo-Streifen (verschiebbarer UIGradient, 3 Farben) |
| Secret | Navy-Raute mit Regenbogenrand | Navy #0E111E, Rand Regenbogen | Rand animiert (rotierender UIGradient), nur hier |

  Secret-Entwurf (Karte, Marke, Fund) wird in Welle 3 vollstaendig gebaut. Hinweis Code: `UiTheme.COLORS.RARITY_SECRET` ist heute Rosa (255,92,200); Bedeutung und Wert aendern sich mit der Umsetzung (Nutzerentscheid 25.12.), `RARITY_COMMON` bleibt.

## 6. Bewegung (3.6)

Eigene Datei: `BEWEGUNG_V3.md` (Bewegungssprache mit 9 Namen, TweenInfo-Tabelle, Mikrointeraktionen fuer jedes Element, Fenster- und Belohnungsablaeufe, Rueckfaelle, Messplan).

## 7. Ton und Haptik (3.7)

Quelle fuer Toene: nur `src/shared/config/AsphaltAudioAssets.luau` bzw. die vorhandenen Slots in `Sounds.luau`; Neues wird als Platzhalter benannt (`SoundKey` erst bei Umsetzung ergaenzen). Nichts kopieren. `MuteAudio` schaltet alles ab, `FeedbackController.setVolumeMultiplier` gilt.

| Ereignis | Vorhandener SoundKey | Platzhalter (neu) | Lautstaerke relativ | Anmerkung |
|---|---|---|---|---|
| Tippen | UI_CLICK | - | 0,35 | Tonhoehe +-10 Prozent zufaellig |
| Kaufen | UPGRADE_BUY | - | 0,55 | |
| Fehler / nicht leistbar | - | UI_DENY (tief, kurz) | 0,45 | kein Alarmton |
| Fenster auf | - | UI_OPEN | 0,30 | |
| Fenster zu | - | UI_CLOSE | 0,25 | etwas kuerzer |
| Reiterwechsel | UI_CLICK | - | 0,25 | Tonhoehe 1,15 |
| Muenzen-Kaskade | CASH_SELL | COIN_STEP | 0,40 | Tonhoehe je Muenze +1 Halbton, hoechstens 8 Stufen, dann halten |
| Seltenheit je Stufe | MYTHIC_DROP (ab Mythisch) | RARITY_1 bis RARITY_7 | 0,5 bis 0,9 | aufsteigende Tonleiter (C-Dur: C, D, E, G, A, hohes C, Akkord), je Stufe laenger |
| Level-Up | - | LEVEL_UP | 0,6 | |

Lautstaerke-Hierarchie (D): Fund 0,9 > Kaufen 0,55 > Muenzen 0,40 > Tippen 0,35 > Fenster 0,30 > Reiter 0,25. Nie mehr als 3 UI-Toene gleichzeitig; `Sound`-Instanzen wiederverwenden (Pool, hoechstens 24 gesamt, VFX-Gesetz sinngemaess).

Haptik: Roblox bietet `HapticEffect` mit den Typen `UIHover`, `UIClick`, `UINotification`, `GameplayExplosion`, `GameplayCollision` und `Custom`; die Doku nennt Controller und Handys (Stand Doku 18.12.2026). `HapticService` ist veraltet (abgeloest). Ob ein bestimmtes Handy tatsaechlich vibriert, ist **unbekannt** und nur am Geraet pruefbar (Stufe A, `IsVibrationSupported` abfragen). Plan, nur wo es geht (Entwurf):

| Staerke | Typ | Einsatz |
|---|---|---|
| leicht | UIClick | Tippen auf Knopf, Reiter |
| mittel | UINotification | Kauf bestaetigt, Aufgabe fertig, seltener Fund (Selten/Episch) |
| stark | GameplayCollision | Legendaer/Mythisch/Secret-Fund (einmalig, kurz) |

Keine Vibration bei Hover, Fehlern oder Tippen im Dauerfeuer; Option "Vibration" in den Einstellungen (Standard an, nur sichtbar wenn unterstuetzt).

## 8. UX und Spielgefuehl (3.8)

### 8.1 Erste 60 Sekunden (Skill wow-erster-blick; Zielwerte D, gemessen wird am frischen Profil in Welle 4)

| Zeit | Ereignis | UI fuehrt ohne Text |
|---|---|---|
| 0 bis 5 s | Spawn am Hafen | Eine Aufgabe sichtbar, pulsierender Pfeil zum ersten Schrott; sonst nichts |
| 5 bis 15 s | erster Schnitt | Daumen-Hauptknopf rechts unten mit Handzeichen |
| 15 bis 30 s | erste Belohnung | Muenzen fliegen in Bogen zur Geld-Pille, Pille klopft |
| 30 bis 45 s | erster Kauf | SHOP-Knopf bekommt Strahlenkranz (einziger), Preis sichtbar, leistbar |
| 45 bis 60 s | erstes Wow | erster Upgrade-Effekt sichtbar am Titan; Rekord-Plakette "Dein erster" |

Messpunkte werden mit Zeitstempeln im Studio aufgenommen. Bis dahin ist die Tabelle Entwurf.

### 8.2 Kontextabhaengiges HUD (hoechstens 8 Bausteine je Zustand, P-42)

| Zustand | Gross | Klein | Weg |
|---|---|---|---|
| Kampf | Leben, Aufgabe, Hauptaktion | Beutel, Kompass | Geld, Shop, Mehr eingeklappt |
| Hafen | Geld, SHOP, Verkaufen | Aufgabe, Beutel, Mehr, Karte | Kampfleiste |
| Erkunden | Karte, Beutel | Geld, Aufgabe, Mehr | Shop-Strahlen, Angebote |

Wechsel per Tween 220 ms, kein Springen; Bausteine blenden aus, statt sich zu verschieben.

### 8.3 Fortschritt, Fairness, Fehlerfreundlichkeit

- Fortschritt: Leisten mit Teilstrichen (10 Segmente), Zahl, Meilenstein-Marker, "noch X bis Y"; Upgrade-Karten Stufenpunkte (bis 5), Vorher > Nachher mit gezeichnetem Pfeil (P-61, P-62).
- Fair: Preise immer sichtbar, kein Countdown-Zwang, keine Dauer-Angebote im HUD, rote Punkte nur bei echtem Grund (P-65, P-66). Eltern-Sicht pruefen (Skill pruefer-rollen, ELTERNTEIL). Zufallskaeufe zeigen Wahrscheinlichkeiten (P-64) und pruefen PolicyService (Best-Practice "Paid random items").
- Fehlerfreundlich: Nicht leistbar zeigt, was fehlt ("Dir fehlen $1.200") und bietet den naechsten sinnvollen Schritt (Weg zu Geld). Teure Kaeufe (Schwelle 10 Prozent des Kontostands, D) bekommen Bestaetigung; kein Rueckgaengig bei bereits ausgezahlten Zufallsergebnissen.

## 9. Leistung und Technik (3.10)

### 9.1 Budget je offenem Fenster (Ziel, gemessen wird im Studio, nicht geschaetzt; Stufe E bis dahin)

| Groesse | Grenze |
|---|---|
| Instanzen | unter 400 |
| gleichzeitige Tweens | hoechstens 40 |
| Partikel-Pools (VFX) | je Pool hoechstens 24 (Gesetz) |
| UIGradient je Fenster | hoechstens 60 |
| Bilder je Fenster | hoechstens 12 (nur Icons, Rauschen 1) |
| Kein `GetDescendants()` in RenderStepped/Heartbeat | Gesetz |

Messung: Skill studio-pruefung (Play, Instanzen zaehlen, MicroProfiler bei Bedarf, Bildrate), Geraetesimulator (kleinstes Geraet und groesstes, Hoch- und Querformat, Notch).

### 9.2 UIScale-Konzept

- Layout in Skalierung (UDim2 Scale) plus `UIAspectRatioConstraint`; Fenster haben EINEN `UIScale` je Fenster aus `UiTheme.computeResponsiveModalScale` (existiert, klemmt zwischen 0,52 und max(1, Hoehe/760) bis 1,45).
- Einheiten in Skalierung; feste Pixelwerte nur fuer Kontur, Schrift (Stufen) und Mindest-Tippflaechen (mit `UIScale` mitskaliert).
- Testmatrix: 750x381, 2436x1125, 1920x477, 1920x1080 (1080p), iPad, 4K (3840x2160). Pro Fenster je ein Bild und die Messung "kleinste Schrift, kleinste Tippflaeche" nach Skalierung (muss 14 und 44 px halten).

### 9.3 Komponenten-Module (src/client/ui, ein Modul je Baustein, nur ueber UiTheme-Tokens)

| Modul (neu) | Aufgabe | Tokens | Vorhanden als Basis |
|---|---|---|---|
| `components/Knopf` | Knopf mit 6 Farben x 7 Zustaenden (Normal, Hover, Gedrueckt, Gesperrt, Fehler, Erfolg, Laden) | Familie Hell/Mittel/Dunkel/Boden | `UiTheme.addButtonJuice`, `UiKit.skinButton` |
| `components/Reiter` | Reiter aktiv/inaktiv | flaeche/reiter-aus, Leuchten | `WindowKit` |
| `components/Karte` | Karte 7 Stufen x 4 Zustaende, Stufenpunkte | karte/<stufe>, Marke | `UiTheme.createRarityCard`, `UiKit.card` |
| `components/Leiste` | Leiste mit Segmenten, Zahl, Meilensteinen | Familie | `UiKit.bar` |
| `components/Fensterrahmen` | Rahmen mit Kopf, Plakette, Nieten, Schliessen | Kopffamilie | `UiTheme.createModalShell`, `WindowKit` |
| `components/Banner` | Fund-/Meldungsbanner | Gold/Rot/Cyan | `FeedbackController.showGlobalBanner` |
| `components/Hinweis` | Hinweisleiste Info/Erfolg/Fehler/Belohnung | status/* | `ToastView` |

Regeln: jedes Modul liefert `create(parent, props) -> handle` mit `destroy()`; Verbindungen in einem Cleanup-Objekt (`Trove` nur ueber `Shared:WaitForChild("utils"):WaitForChild("Trove")`); `MainHud.init()` bekommt KEINE neuen aeusseren locals (Gesetz 5), alles als Modul-Helper oberhalb von `init()`. Neue Tokens zuerst in `UiTheme.luau` mit Kommentar; nur real existierende `COLORS`-Keys verwenden (heute: BG_VOID, BG_DARK, BG_PANEL, BG_ELEVATED, BG_CARD, BG_GLASS, OCHRE, ACCENT_AMBER, ACCENT_GOLD, CYAN, ACCENT_CYAN, RED, ACCENT_DANGER, GREEN, ACCENT_SUCCESS, PURPLE, ACCENT_MAGENTA, TEXT_MAIN, TEXT_DIM, OUTLINE, RARITY_COMMON, RARITY_SECRET, METAL_COPPER, METAL_BRASS).

## 10. Neue Einstellungen (Entwurf, erst nach "schoen")

`SettingsConfig` kennt heute `MuteAudio`, `DisableCameraShake`, `HideDamageNumbers`, `LowVfxMode`. Es fehlen: `ReducedMotion` (streicht Ueberschwingen, Schweben, Parallax, Atmen), `Vibration`, `Parallax` (Standard aus auf Handy), `ColorBlindMode`, `UiTint` (Umgebungstoenung an/aus). `SCHEMA_VERSION` wird NICHT geaendert (Gesetz 10): neue Schluessel werden als optionale Felder mit Standardwert gelesen, nicht per Schema-Sprung.

## 11. Entscheidungen, Offenes, Messplan

| Nr | Punkt | Stand |
|---|---|---|
| 1 | Figma-v2-Neutralfarben an Code anpassen (TEXT_DIM #C4CEE8) | entschieden (D), in Welle 3 |
| 2 | Knopfschrift: Orange/Gold/Stahl Navy, Cyan/Gruen/Rot/Lila weiss mit Kontur | entschieden (D) |
| 3 | Secret = Navy mit Regenbogenrand; `RARITY_SECRET`-Wert aendern | Nutzerentscheid, Umsetzung nach "schoen" |
| 4 | Fensterbreite PC 65 bis 68 Prozent, Symbole 40 bis 45 Prozent der Kartenhoehe | Ziele (D), Bildschirme in Welle 4 |
| 5 | Roblox-Leisten (oben links PC, Notch) | UNBEKANNT, im Spiel messen |
| 6 | Instanz- und Tween-Budget, Bildrate Handy | UNBEKANNT, Studio-Messung (Skill studio-pruefung); echtes Handy = Stufe A |
| 7 | Laengste DE-Texte je Element | UNBEKANNT, `GetTextBoundsAsync` in Phase D |
| 8 | Vibration auf konkreten Handys | UNBEKANNT, Geraetetest |
| 9 | Rauschen-Kachelbild ueber Asphalt-Datei | offen, nach "schoen" |
| 10 | ReducedMotion/Vibration/Parallax/ColorBlindMode/UiTint als Einstellungen | Entwurf (Abschnitt 10) |

Reproduzierbar: `docs/ui-neubau/messskripte/kontrast_v3.py` (Kontrast, 5 Stufen, Atmosphaere, CVD).
