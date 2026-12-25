# Abstandsbericht v3: unser HUD gegen die Referenzen (Runde 2, Phase 0)

Stand 25.12.2026. Ausloeser: Urteil des Nutzers "immer noch haesslich, blocky, AI-Slop". Das ist der Befund, kein Geschmacksstreit. Dieser Bericht misst, wo der Abstand liegt. Gebaut wird erst danach.

Methode (Beweisstufe C, gemessen): `messskripte/abstand_v3.py` mit Ausschnitten aus `messskripte/abstand_ausschnitte.py`. 13 Referenz-Ausschnitte (Knoepfe, Leisten, Kacheln) aus den Slides in `docs/ui-referenzen`, 8 Ausschnitte aus unseren Entwuerfen (`docs/neubau-360/fotos/hud_nachher_handy_*_entwurf.jpg`). Alle Werte sind Verhaeltnisse (zur Hoehe oder zur Flaeche), weil der Massstab verschieden ist. Ergebnisse stehen in `messskripte/abstand_v3.json`.
Grenzen: Die Slides sind JPEG-Videobilder (1536x674). "Schichten" und "Textur" sind dadurch verrauscht und werden NICHT als Beleg benutzt (unbekannt, Ort: Original-Dateien der Packs, nicht vorhanden). Eckenradius ist grob. Die Referenz-Messung gilt nur fuer die 13 gewaehlten Ausschnitte.

## 1. Die 12 angesehenen Referenzen (je eine Zeile, Auge plus Messung)
| Nr | Bild | Befund (gesehen / gemessen) |
|---|---|---|
| 1 | 004 Slide 1, Handy-HUD | Dutzende kleine Elemente (ca. 26): Menue-Kacheln links mit grossen gerenderten Symbolen (Kiste, Pfeil, Stern, Buch), Boost-Knoepfe rechts, Skill-Knoepfe, Level-Leiste mit Stern-Marke. Kachel 75 px bei 674 px Bildhoehe (11 Prozent), Knopf 35 bis 58 px (5 bis 9 Prozent). Kontur 1,4 bis 2,7 Prozent der Hoehe. Volle Farbe: Gelb, Gruen, Lila, Cyan, Rot-Regenbogen. |
| 2 | 015 Slide 1, Menue-Spalte | Vier Hochkant-Kacheln mit Symbol gross im Zentrum und Beschriftung unten in weisser Schrift mit dicker Kontur. Reiter oben (BUY/HOME/SELL) in Gelb/Gruen/Cyan mit Diagonalstreifen-Textur. Hintergrund neutral dunkel. |
| 3 | 009 Slide 1, Shop | Band-Rot/Gelb mit Noppen-Textur, dunkler Innenrahmen, bunte Karten (Cyan, Lila, Rosa, Regenbogen) mit grossen Edelstein- und Truhen-Bildern. Gruene Kauf-Knoepfe 53 px, Kontur 4,7 Prozent, Sattigung 0,71, Schrift 57 Prozent der Knopfhoehe. |
| 4 | 001 Slide 1, Shop + HUD | Rotes Band mit Korb-Symbol, Regenbogen-Karten, Level-Leiste orange mit Noppenraster, drei gruene Knoepfe +5/+10/+25. Jede Flaeche hat Textur. |
| 5 | 005 Slide 1, Pets | Farbige Karten (Gelb, Lila, Blau, Gruen) mit Noppen, Seltenheit als weisse Pille, gruener Equip-Knopf mit Noppenraster. Schrift weiss, Kontur schwarz. |
| 6 | 007 Slide 1, Enthuellung | Karten mit Noppenraster, riesiges glaenzendes Herz-Symbol mit Glanzflecken und Doppel-Kontur, Strahlenkranz. |
| 7 | 012 Slide 1, Icon-Pack | Jedes Symbol: dunkle Aussenkontur, helle zweite Kontur, 3 bis 4 Farbstufen, Glanzpunkte, leichte Verzerrung. Zeigt, wie "Tiefe" aussieht. |
| 8 | 003 Slide 1, Anime-HUD | Schraege Tafeln (Parallelogramme), Geld-Tafel gruen mit Raster, Boost-Knoepfe mit Pfeilspitze, Menue 2x4 Kacheln mit Symbol, Level-Leiste lila mit Stern. Nicht ein einziges reines Rechteck. |
| 9 | 008 Slide 1, Daily Rewards | Drei Themes, Diagonalstreifen im Hintergrund, Kacheln mit Muenz- und Edelsteinbildern, Truhe, gruener Claim-Knopf. |
| 10 | 014 Slide 1, Muster | Unregelmaessige Fensterraender (gezackt), farbige Baender je Fenster, Rucksack-, Buch- und Geschenk-Symbole als Bildkacheln. |
| 11 | 002 Slide 1, Steal an Egg | Kleine, dichte Fenster mit Farbband (Gruen, Cyan, Lila), Symbol links im Band, gruene Knoepfe mit Rand. |
| 12 | 006 Slide 1, Neon-Fenster | Dunkles Fenster mit leuchtendem Farbrand, Upgrade-Karten mit Gold-Doppelrand und grossem Symbol, gruener Knopf. Auch hier: Symbol gross, Rand bunt. |

## 2. Zahlen: Referenz-Median gegen unser Median
Knoepfe: Referenz-Mediane aus 10 Ausschnitten, eigene aus 3 (SHOP, MEHR, KARTE). Tafeln und Leisten: Referenz aus 3 (Herz-, Level-Leiste, Geld-Tafel), eigene aus 5 (Geld, Beutel, Titel, Ziel, Boss).

| Kriterium | Referenz Knopf | Unser Knopf | Referenz Leiste/Tafel | Unsere Tafeln | Abstand |
|---|---|---|---|---|---|
| Kontur zu Hoehe | 0,026 (0,012 bis 0,053) | 0,056 (0,048 bis 0,097) | 0,033 | nicht messbar, ganze Tafel dunkel | Knopf: bei uns dicker, kein Mangel |
| Sattigung der Farbpixel | 0,72 | 0,72 | 0,65 | 0,59 | gleich |
| Helligkeit Licht minus Schatten | 0,07 | 0,37 | 0,15 | 0,00 | Knoepfe: bei uns MEHR Spreizung, Tafeln: keine |
| Dunkelanteil der Flaeche (V unter 0,30) | 0,14 | 0,23 | 0,30 | **0,76** | Tafeln: 2,5-fach |
| Anteil satter Farbflaeche (S ueber 0,5, V ueber 0,5) | 0,63 | 0,62 (MEHR: 0,02) | 0,25 | **0,08** | Tafeln: ein Drittel |
| Schrifthoehe zu Knopfhoehe | 0,53 | **0,26** | 0,70 | **0,33** | halb so gross |
| Schrift: dunkle Kontur um weisse Zeichen | 0,49 | 0,44 | 0,40 | 0,74 | gleich oder staerker |
| Elemente im HUD (gezaehlt) | 26 (004) und 25 (003) | 7 (Hafen), 6 (Kampf), 5 (Erkunden) | | | **ein Viertel** |
| Hoehe einer Menuekachel/Pille zur Bildhoehe | 5 bis 11 Prozent | Knopf 16, Pille 15 | | | **bei uns 1,5- bis 3-fach groesser** |
| Form der Tafeln | schraeg, gezackt, Reiter, Pfeilspitze (003, 014, 015) | nur runde Rechtecke | | | keine Formensprache |
| Symbole | gross, gerendert, Doppelkontur, Glanzpunkte (004, 007, 012) | kleines Auge, Rucksack, Muenze (klein, flach) | | | fehlt |
| Textur auf Flaechen | Noppen, Diagonalstreifen, Raster (001, 004, 005, 007, 008, 009, 015) | keine | | | fehlt (gesehen, B; Messung zu verrauscht) |

## 3. Die drei groessten Ursachen (Thesen) und ihre Tests
**These 1: Navy-Einheitsflaechen statt Material.** Unsere Info-Tafeln sind zu 76 Prozent dunkel und nur zu 8 Prozent satt, bei den Referenz-Leisten 30 und 25 Prozent. Test: Haette die These unrecht, laegen unsere Tafeln im Bereich der Referenz (15 Prozent Toleranz). Sie liegen 2,5-fach beziehungsweise ein Drittel daneben. **Bestaetigt (C).**
**These 2: Schrift ist halb so gross wie im Genre und hat keine Hierarchie.** Schrifthoehe zur Knopf-/Leistenhoehe: Referenz 0,53 bis 0,70, bei uns 0,26 bis 0,33. Die Knopfschrift ist zudem auf Orange und Gold Navy statt weiss mit schwarzer Kontur (Genre: weiss auf Gelb mit dicker Kontur, siehe 004 "+10K"). Test: Wuerde grosse Schrift nichts aendern, haette der Referenzwert keinen Einfluss auf das Bild; im Vergleichsbild springen die Zahlen der Referenz (67,67K, Level 6767, 147M) als erstes ins Auge, bei uns die Flaechen. **Bestaetigt (B, C).**
**These 3: Zu wenige, zu grosse, formlose Elemente ohne Bildsymbole.** 26 Elemente gegen 5 bis 7, Elementhoehe 1,5- bis 3-fach, kein Symbol grosser als 26 px, nur runde Rechtecke. Test: Die Referenz mit nur 5 Elementen (015 Menue-Spalte) wirkt trotzdem teuer, weil jede Kachel ein grosses Bildsymbol und eine Beschriftung mit Kontur hat; unsere 5 Elemente tragen keines. **Bestaetigt (B, C).**

## 4. Widerlegte Thesen (wichtig, damit nicht an der falschen Stelle gebaut wird)
- "Knoepfe haben zu wenig Sattigung": unser SHOP 0,78 gegen Referenz 0,72. **Widerlegt (C).**
- "Zu wenig Helligkeitsspreizung im Knopf": unser Wert 0,37 gegen 0,07 der Referenz. **Widerlegt (C).**
- "Kontur zu duenn": unsere Knopf-Kontur 5,6 Prozent der Hoehe gegen 2,6 Prozent. **Widerlegt (C).**
- "Zu wenig Schichten im Knopf": 13 gegen 16, Messung verrauscht (JPEG). **Nicht entschieden (unbekannt, Ort: Original-Packs).**
- Konsequenz: Der Knopf ist nicht das Problem. Das Problem sind Tafeln, Schrift, Symbole, Dichte, Form und Textur.

## 5. Folgen fuer Phase 1 bis 3 (Vorgaben)
1. Tafeln und Leisten bekommen Farbe nach Bereich und Material (Textur, Glanzstreifen, Doppelkontur). Dunkelanteil unter 0,35, satter Anteil ueber 0,2.
2. Zahlen und Titel: Schrifthoehe mindestens 0,5 der Elementhoehe, weiss mit dunkler Doppelkontur und hartem Schlagschatten, auch auf Gelb und Orange.
3. Mindestens 15 Elemente im Hafen-HUD (davon viele klein), Elementhoehe 5 bis 11 Prozent der Bildhoehe.
4. Gerenderte Symbole mit Doppelkontur und Glanzpunkt in jeder Kachel, Mindestgroesse 40 Prozent der Kachel.
5. Formensprache mit Schraegen, Pfeilspitzen, Reitern, Faehnchen statt nur Pillen.
6. Eigene Texturen (Noppen, Diagonalstreifen, Metallkorn), Herkunft dokumentiert.
