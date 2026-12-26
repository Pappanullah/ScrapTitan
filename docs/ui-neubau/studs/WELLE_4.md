# Studio-Welle 4: Karten-Fenster (Stand 26.12.2026)

## Vorher (vor der ersten Aenderung, Beweis B)
docs/neubau-360/fotos/ui_welle4_karte_vorher_pc.jpg und ui_welle4_karte_vorher_handy.jpg: blauer Rahmen mit cyanem Titelband, elf bunte Inselkacheln, Hinweiszeile unten.

## Umgesetzt
- ZoneMapWindow: Rahmen mit Titelband (fenster_01) und X-Knopf (xknopf_01) ueber StudsUi.skinWindow; "Hinreisen"-Knopf mit gruener Platte (knopf_01) ueber neue StudsUi.skinTextButton (Platte als Geschwister hinter dem Text, dunkle Schrift, helle Kontur entfernt).
- Am Handy ist die untere Zeile jetzt 52 statt 48 px hoch, damit der Reise-Knopf nach der Skalierung (0,94) mindestens 44 px misst.
- Die Inselkacheln bleiben unveraendert (bunte Kacheln mit den Insel-Symbolen); dafuer gibt es kein passendes Studs-Bild.

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
- PC 1809x632: Fenster 862x511, X-Knopf 52x52, Reise-Knopf 200x46, Bildrate 66 (Tagesszene mit Welt), /smoketest SMOKE_PASS 40, SMOKE_FAIL 0, Fehler 0.
- iPhone 17 Pro quer (750x381, Skalierung 0,94): Inselkacheln 120x57, X-Knopf 48,6x48,6, Reise-Knopf 134,7x46,8, keine Schrift unter 12 px, Bildrate 68 (Simulator).
- Fotos: docs/neubau-360/fotos/ui_welle4_karte_nachher_pc.jpg und ui_welle4_karte_nachher_handy.jpg.
- Der Reise-Knopf erscheint nur nach Auswahl einer Insel; Klicks im Simulator wählten keine Insel, deshalb wurde der Knopf im Foto per Skript eingeblendet (Text und Platte echt, Auswahllogik nicht erneut geprueft).

## Offen
M-1060 bis M-1063 in docs/qualitaet/maengelliste.md.
