# MATERIAL V4 "Schrottplatz-Arcade" (Stand 2026-12-25)

Ersetzt die Navy-Einheitsflaechen aus SYSTEM_V3. Begruendung und Messwerte: ABSTAND_V3.md.
Figma: Seite "Material v4" (56:2), Mustersatz "Mustersatz Richtungen" (57:2), Bausteine in
`werkzeuge/figma_bibliothek.js`.

## 1. Test der drei Richtungen (Beweis B + C)

Je Richtung ein Mustersatz: Hauptknopf, Rundknopf, Leiste mit Fuellung, Geld-Pille, Tafel, Symbole.
Messung mit `messskripte/abstand_v3.py` (Ausschnitte aus dem Bild des Mustersatzes).

| Teil | Referenz-Median | A Gummi | B Glas | C Metall |
|---|---|---|---|---|
| Knopf Dunkelanteil | 0,14 | 0,155 | 0,122 | 0,193 |
| Knopf satter Anteil | 0,63 | 0,56 | 0,62 | 0,54 |
| Knopf Saettigung | 0,72 | 0,69 | 0,71 | 0,68 |
| Leiste Dunkelanteil | 0,30 | 0,42 | 0,29 | 0,42 |
| Leiste satter Anteil | 0,25 | 0,23 | 0,34 | 0,20 |
| Tafel Dunkelanteil | 0,30 | 0,15 | 0,35 | 0,36 |
| Tafel satter Anteil | 0,25 | 0,67 | 0,25 | 0,20 |
| Schrifthoehe/Elementhoehe | 0,53-0,70 | 0,33-0,66 | 0,33-0,98 | 0,29-0,93 |

(Vorher, v3: Tafel Dunkelanteil 0,76, satter Anteil 0,08.)

Befund:
- Knoepfe: alle drei im Bereich der Referenz. A und C sehen "teurer" aus (Doppelkontur, Messingring), B glueht
  sehr schoen, wirkt aber auf hellem Himmel weich.
- Leisten: B trifft die Referenz am besten (dunkle Rinne, leuchtende Fuellung).
- Tafeln: A ist zu bunt (Dunkelanteil 0,15), B und C liegen bei der Referenz. C hat durch Messingrahmen, Nieten und
  Riffelblech die meiste Form und Textur.

## 2. Entscheidung: Mischung (Messwerte stuetzen sie)

| Baustein | Richtung |
|---|---|
| Knoepfe, Rundknoepfe, Pillen | A Gummi, Hauptknopf und Rundknopf zusaetzlich mit Messingring (C) |
| Leisten | B Rinne aus dunklem Glas, Fuellung mit Glow |
| Tafeln, Plaketten, Fenster | C Messingrahmen, Stahlplatte mit Riffel/Korn, Farbband nach Bereich, Nieten |
| Hervorhebungen (Aufgabe aktiv, Rekord, Boss) | B Glow |

Leitmotiv: ein Spielzeug-Werkstatt-Schrottplatz. Alles sieht aus wie dick lackiertes Gummi und Messing mit Nieten.

## 3. Schichtenrezept (jeder Knopf, Pflicht)

1. Bodenschatten (dunkle Farbe der Familie, 6 px tiefer)
2. Dunkle Aussenkontur Navy `#161233`, 4 px, mit Farb-Glow als Effekt (DROP_SHADOW Familienfarbe 0.5)
3. Zweite helle Innenkontur (Doppelkontur), Familienhell 0.9
4. Koerper, 3-stufiger Verlauf hell-mittel-satt (Familie[0], [1], [2])
5. Innenschatten unten (INNER_SHADOW, Familie[4], 0.7, y=-5)
6. Textur als Bildfuellung mit 0.45-0.55 Deckkraft (Schraffur oder Punkte)
7. Kantenlicht oben (2,5 px weiss 0.9)
8. Glanzbogen (weiss 0.6 nach 0, obere 40 Prozent)
9. Beschriftung: Verlauf Weiss nach Familienhell, Kontur Navy (Staerke 13 Prozent der Schriftgroesse, mindestens 3),
   harter Schlagschatten (Radius 0, y = 9 Prozent der Schriftgroesse)

## 4. Farbfamilien (je 5 Stufen: Licht, Hell, Mittel, Dunkel, Boden)

| Familie | 0 | 1 | 2 | 3 | 4 | Bereich |
|---|---|---|---|---|---|---|
| gruen | 8DF08F | 4FD85C | 27B03C | 17802A | 0F5C1E | Beutel, Kaufen, Erfolg |
| orange | FFD36B | FFAE2B | F28A0C | C45F00 | 7A3A00 | Menue, Shop, Hauptaktion |
| cyan | 8BE6FF | 3CC4FF | 1E9BE8 | 0F6BB8 | 0A4680 | Aufgabe, Karte |
| rot | FF9A9C | FF5F63 | EE3A3E | B8222A | 7A1219 | Boss, Gefahr |
| lila | E2A8FF | C277FF | A04CE8 | 7A2CB8 | 4F1A78 | Pass, Sammlung, selten |
| gold | FFF09A | FFD84A | F5B50F | C98A00 | 7A5200 | Geld |
| stahl | F0F5FB | CFDAE8 | A6B5C9 | 7587A0 | 46556B | Neutral, Einstellungen |
| rosa | FFC6D1 | FF8CA3 | F06380 | C03A5E | 7A2038 | Geschenk, Herz |
| Messing | FFF0A8 | F2CB5A | D9A93B | A97A18 | 6B4A08 | Rahmen, Ringe |

Regel je Bildschirm: eine Leitfarbe, ein Akzent, Neutrale (Stahl, Messing, Navy nur als Kontur).
Navy `#161233` ist ab jetzt nur Kontur und Schatten, nie Flaeche (Ausnahme: Leistenrinne, Fenster hinter Symbolen).

## 5. Schrift (geaendert gegenueber v3)

Fredoka One. Zahlen und Titel weiss mit Verlauf, dunkle Kontur, harter Schlagschatten, auch auf Gelb und Orange.
Schrifthoehe mindestens 0,5 der Elementhoehe bei Knoepfen und Pillen. Mindestgroesse 14 px nach UIScale.
Kontrast wird als Kontrast Schrift gegen Kontur gemessen (Navy gegen Weiss ueber 14:1).

## 6. Texturen (alle selbst erzeugt, kein Fremdmaterial)

Herkunft: `werkzeuge/texturen_bauen.py`, Python, Zufallszahlen und Formeln. 256x256 RGBA, kachelbar,
weiss = Licht, schwarz = Schatten, laufen auf jeder Farbe.

| Datei | Herkunft | Einsatz |
|---|---|---|
| funken | selbst erzeugt, texturen_bauen.py | Glas, Glow-Flaechen |
| gefahrenstreifen | selbst erzeugt, texturen_bauen.py | Warnbanner, Boss |
| metallkorn | selbst erzeugt, texturen_bauen.py | Messingrahmen, Stahl |
| nieten | selbst erzeugt, texturen_bauen.py | Plaketten |
| punkte | selbst erzeugt, texturen_bauen.py | Gummi-Knoepfe, Tafeln |
| riffelblech | selbst erzeugt, texturen_bauen.py | Stahlplatten |
| schraffur | selbst erzeugt, texturen_bauen.py | Knoepfe, Leistenfuellung |
| wellblech | selbst erzeugt, texturen_bauen.py | Baender, Plaketten |

## 7. Symbolset (26 Stueck, selbst erzeugt)

Herkunft: `werkzeuge/symbole_bauen.py` mit `werkzeuge/icon_lib.py` (Python, einfache Formen, Aufblas-Licht,
Doppelkontur, Glanzpunkte). 256x256 PNG, Ordner `symbole/`:
beutel, blitz, drohne, edelstein, fahne, funke, geschenk, haken, hammer, herz, karte, kreuz, lupe, muenze,
mutter, pfeil, rucksack, schaedel, schloss, schluessel, shop, stern, titan, truhe, wecker, zahnrad.
Gewicht einheitlich: Aussenkontur 5 px (von 256), helle zweite Kontur, Schatten, mindestens ein Glanzpunkt.
Bekannte Schwaeche: `beutel` wirkt wie Glocke (Mangel M-0865, Nachbesserung offen).

## 8. Umsetzung in Roblox (Vorgabe fuer Phase 6)

Frame + UICorner + UIStroke (Aussenkontur) + zweiter Frame (Hellkontur) + UIGradient (Koerper) + ImageLabel mit
Kachel-Textur (ImageTransparency 0.5) + Frame Glanz mit UIGradient (Transparenz). Symbole als ImageLabel.
Hochladen der Bilder erst nach dem Satz "Upload jetzt <Dateiname>". Bis dahin Platzhalter-Struktur ohne Asset-ID.

## 9. Leistungsbudget

Knoten je Bildschirm unter 400, Verlaeufe je Ebene unter 60, Textur-Ebenen je Knopf hoechstens 2.
