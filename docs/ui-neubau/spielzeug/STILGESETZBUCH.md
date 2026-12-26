# STILGESETZBUCH Spielzeug-Stil (Schritt 0, Entwurf, wartet auf das Ja des Nutzers)

Stand 26.12.2026. Gemessen an: UI Essentials Icon Pack (Blatt 2/2, 1600x1200, 45 Icons vermessen), `docs/ui-referenzen/001_studs-ui-pack-2` (slide_01 bis 06, 1536x674, Fenster 602x408), `00_eigene-vorlagen` (Notizen). Alles Fremdmaterial wurde nur lokal gemessen, nichts hochgeladen, nichts ins Spiel kopiert.

Genauigkeit: Folien sind JPEG und verkleinert, Pixelwerte aus Folien gelten plus/minus 2 px (Beweisstufe B, Naeherung). Icon-Werte sind Mittelwerte ueber 45 Icons (Beweisstufe C, gerechnet). Was nicht belegbar ist, steht als "unbekannt" mit Ort.

## 1. Messwerte Referenz und Sollwerte

Einheit u = Hoehe des Objekts. Alle Anteile gelten fuer die kleinere Seite bzw. Hoehe, damit nichts gestreckt wird.

| Merkmal | Referenz (gemessen) | Soll (Spielzeug-Stil) |
|---|---|---|
| Kontur Symbole | 3,4 Prozent der groessten Icon-Seite (p10 3,0, p90 3,8), Farbe #141330 (Navy-Schwarz, nie #000000) | 3,4 Prozent, #141330, innen und aussen gleich dick, nie unter 2 px |
| Kontur Knoepfe | ca. 6 Prozent der Hoehe, Farbe = sehr dunkler Ton der eigenen Farbe (Limette: #5A3A09, Violett: #161014) | 6 Prozent, Ton = Mittelfarbe mit V mal 0,22, nie unter 2 px |
| Kontur Fenster | 4 px bei 408 px Hoehe = 1,0 Prozent, Titelband gleiche Kontur | 1,0 Prozent der Fensterhoehe, mindestens 3 px, #141330 |
| Untere Lippe Knoepfe | ca. 9 Prozent der Hoehe (Limette 4 px bei 42 px), dunklerer Ton | 9 Prozent, Ton = Tief-Farbe der Palette |
| Gemini-Genauigkeit (Paket A) | Farben im Mittel 1,7 bis 9 vom Soll, Masse ungenau (Seitenverhaeltnis plus/minus 15 Prozent, Kontur plus/minus 30 Prozent) | Farben aus Bildern uebernehmen, Masse (Kontur, Radius, Seitenverhaeltnis) im Code selbst setzen |
| Verlauf Knoepfe | Limette oben #EBFB14, Mitte #A3FF30, unten #51BC20 (Luminanz 0,90 zu 0,61); Violett oben #BB5BFF, unten #9235E6 (0,48 zu 0,34) | 3 Haltepunkte: oben Hell, 55 Prozent Mittel, unten halber Weg Mittel-Tief; Luminanz-Differenz 0,15 bis 0,30 |
| Verlauf Symbole | Luminanz oben 0,578, unten 0,480 (Differenz 0,10), Fuellung sonst fast flach mit hellen und dunklen Flaechen | Differenz 0,08 bis 0,12, dazu 1 helle und 1 dunkle Flaeche je Symbol |
| Glanz Symbole | 1 Glanzfleck je Symbol, 3,9 Prozent der Symbolflaeche, weiss ab 225, Hoehe im Symbol 0,44 (obere Haelfte) | genau 1 Fleck, 3 bis 5 Prozent, rund oder tropfenfoermig, obere Haelfte, links |
| Glanz Knoepfe | diagonale helle Streifen (Eindruck), helle Kante oben 1 px | 2 diagonale Streifen weiss 25 bis 30 Prozent Deckkraft, Kante oben 1 px weiss 75 Prozent |
| Eckenradius | Fenster unter 1 Prozent (fast eckig), Knoepfe ca. 5 Prozent, Schliessen-Knopf ca. 8 Prozent, Kachel im Icon Pack ca. 12 Prozent | Fenster 1,5 Prozent, Knoepfe 5 Prozent, Schliessen und Slots 8 Prozent, Plaketten 8 Prozent. Keine 45-Grad-Fasen mehr (die waren der alte Schrott-Stil) |
| Titelband | 72 px = 17,6 Prozent der Fensterhoehe (602x408); Symbol links ueberlappt das Band; X-Knopf 50x48 = 8,3 Prozent der Fensterbreite | 17,6 Prozent, Symbol ueberlappt Band, X-Knopf 8 Prozent der Breite, mindestens 44 px |
| Symbol-Leinwand | Kachel 150, Teilung 166, Luecke 16; Motiv 85 Prozent der Kachel (min 82, max 88), Randabstand im Mittel 8,9 Prozent, Schwerpunkt-Versatz unter 0,3 Prozent | Leinwand 256x256, Motiv 82 bis 88 Prozent (210 bis 225 px), Rand mindestens 8 Prozent, Schwerpunkt in der Mitte plus/minus 0,5 Prozent |
| Lichtrichtung / Perspektive | von oben links, leicht von oben, aufgeblasen (Volumen), kein Schlagschatten am Symbol | gleich: oben links, kein Schlagschatten am Symbol; Knoepfe und Fenster mit Lippe statt Schatten |
| Muster | dezente Noppen im Titelband und auf Karten (001), diagonaler Glanz | Noppen nur im Band (Abstand 8 Prozent der Bandhoehe, Deckkraft 12 Prozent), nie auf Buttons oder Text |
| Schrift | fette Blockschrift, weiss, dunkle Kontur ca. 9 Prozent der Versalhoehe (2 bis 3 px bei 25 px), Schatten 2 bis 3 px nach unten; Zahlen gelb oder weiss. Genaue Schriftfamilie: unbekannt (Ort: Quelle der Folien nicht angegeben) | GothamBlack fuer Titel, Knoepfe und Zahlen (naechste Uebereinstimmung im Sichtvergleich mit 6 Schriften, Beweisstufe B, `schriftprobe_01.jpg`), FredokaOne fuer kleine Fliesstexte; weiss, Kontur 9 Prozent, Schatten 10 Prozent nach unten, Zahlen #FFD23F; Schrift mindestens 14 px |
| Innenflaeche | 001: dunkelgruen/grau mit hellen Karten; eigene Vorlagen: #101030 bis #101050 (sehr dunkel) | Fensterkoerper flach Indigo #2A3170 in allen Fenstern (Aenderung 26.12.: getoente Koerper in Fensterfarbe wirken bei Rot und Orange braun, Beweis D gerechnet), Rahmen und Band tragen die Fensterfarbe; helle Karten darauf; sehr dunkle Brunnen (#1B2250) nur fuer Slot-Felder |
| Kontrast Schrift | weisse Schrift auf Band: gemessen 2,9 zu 1 ohne Kontur (schwach, eigene Vorlagen) | gemessen wird gegen die Kontur: weiss gegen #141330 = 17 zu 1; Fliesstext mindestens 4,5 zu 1 gegen den Untergrund |
| Abstaende und Tippflaechen | unbekannt (Folien zu klein) | 4-px-Raster, Mindestabstand 12 px, Tippflaeche mindestens 44 px, bei Handy-Skalierung mindestens 44 px nach Skalierung |

## 2. Palette (Mittel = gemessen, Hell und Tief = abgeleitet nach Regel)

Regel: Hell = Mittel mit Saettigung mal 0,85 und Helligkeit plus 0,08. Tief = Mittel mit Saettigung plus 0,08 und Helligkeit mal 0,62 (fuer Lippe und Kontur-Innenseite; der Verlauf unten liegt auf halbem Weg Mittel-Tief).

| Farbe | Aufgabe (fest) | Hell | Mittel | Tief |
|---|---|---|---|---|
| Rot | Gefahr, Schliessen, Gesperrt | #F86250 | #E4422E | #8D1F11 |
| Orange | Aktion, Shop-Band | #FFA341 | #F08A1E | #955007 |
| Gold | Premium, Muenzen, Sterne | #FFD240 | #F0BE1D | #957306 |
| Limette | Kaufen mit Geld | #A0E85F | #86D441 | #4E831E |
| Gruen | Erfolg, Fertig, Abholen | #6CDB55 | #50C738 | #297B19 |
| Cyan | Sozial, Team | #74D5FF | #55BFED | #297393 |
| Blau | Info, Auswahl | #41B5FF | #1D9DEF | #065D94 |
| Violett | Magie, Premium-Kauf | #C551FD | #AC2FE9 | #671290 |
| Pink | Sonderangebot, Neu | #FF78A6 | #EB598A | #922C4E |
| Neutral | Kontur, Text-Kontur | - | #141330 | - |
| Neutral | Weiss, Schrift | - | #FFFFFF | - |

Direkt gemessene Knopf-Verlaeufe (haben Vorrang vor der Regel): Limette #EBFB14, #A3FF30, #51BC20. Violett #BB5BFF, #B44BFD, #9235E6. Haeufigste Fuellfarben im Icon Pack nach Flaeche: Blau #1D9DEF 17,8 Prozent, Gold #F0BE1D 16,3, Rot #E4422E 10,8, Dunkelblau #0760CE 9,1, Hellgruen #89D84B 8,6, Pink #EB598A 7,6, Karmin #B71B3F 7,3, Himmelblau #55BFED 4,9. Saettigung im Mittel 0,72, Helligkeit 0,86.

## 3. Unterschied zum bisherigen Stil (SCHROTTWERK, Waves 1 bis 10)

| Merkmal | Bisher | Neu |
|---|---|---|
| Ecken | 45-Grad-Fasen | kleine Rundung (1,5 bis 8 Prozent) |
| Kontur | #14100C, 3 Prozent | #141330, 3,4 Prozent Symbole, 6 Prozent Knoepfe, 1 Prozent Fenster |
| Material | Stahl, Kupfer, Messing, Rauten-Platte, Nieten | Plastik und Gummi, glatt, Glanz, nur dezente Noppen im Band |
| Farbe | Grau und Stahl dominieren | Gesaettigte Vollfarben, jede Funktion eine feste Farbe |
| Innenflaeche | sehr dunkles Blau mit Rautenmuster | mittlerer Ton in Fensterfarbe, helle Karten |

## 4. Aehnlichkeitsbudget (Urheberrecht)
- Stilwerte (Konturanteil, Farbwelt, Verlauf, Glanzlogik, Radien, Proportionen) werden uebernommen: Ziel 90 bis 95 Prozent gleiche Wirkung.
- Jede Form wird neu gezeichnet, nichts abgepaust, ausgeschnitten oder umgefaerbt. Kein Symbol darf in Motiv, Winkel und Detail einem Referenzsymbol gleichen. Jedes Symbol bekommt ein Spielthema-Merkmal (Zahnradzacken, Schraubenkopf, Roboter-Augen, Funken).
- Pruefung vor dem Einbau: Sichtvergleich Symbol gegen naechstes Referenzsymbol, dazu Kontur-Umriss-Vergleich per Skript (Umriss darf nicht deckungsgleich sein). Nicht belegbar ohne Skript = noch nicht geprueft.

## 5. Offen
- Schriftfamilie der Referenz unbekannt; GothamBlack passt im Sichtvergleich am besten (Probe `schriftprobe_01.jpg`), Beweisstufe B.
- Abstaende der Referenz-Fenster nicht messbar (Folien zu klein).
- Lizenz Gemini-Ausgaben weiter ungeprueft (M-1026).
- Vergleichsblatt: `vergleichsblatt_01.png` (lokal beim Nutzer, enthaelt Fremdausschnitte, nicht fuer den Commit).
