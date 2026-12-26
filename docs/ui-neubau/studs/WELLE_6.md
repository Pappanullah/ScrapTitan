# Studio-Welle 6: Optionen-Fenster (Stand 26.12.2026)

## Vorher (vor der ersten Aenderung, Beweis B)
docs/neubau-360/fotos/ui_welle6_optionen_vorher_pc.jpg und ui_welle6_optionen_vorher_handy.jpg: blaues Fenster mit cyanem Band, zwei Reiter, Schalter und Regler.

## Umgesetzt
- SettingsWindow: Rahmen und X-Knopf (StudsUi.skinWindow), zwei Reiter (skinTab), Sprach-Knopf mit gruener Platte (skinTextButton). Zeilen, Schalter und Regler bleiben unveraendert (Kit-Bausteine; eigene Schalter-Bilder gibt es noch nicht).
- Oeffnen im Test ueber QAOpenModal = "Settings".

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
- PC 1809x632: X 52x52, Reiter 302x54, Zeilenschalter 310x56, Sprach-Knopf 140x56, Bildrate 70, /smoketest PASS 40 / FAIL 0 / Fehler 0.
- iPhone 17 Pro quer (750x381, Skalierung 0,91): X 47x47, Reiter 274x49, Zeilen 282x51, Sprach-Knopf 127x51, keine Schrift unter 14 px, Bildrate 75 im Simulator.
- Fotos: ui_welle6_optionen_nachher_pc.jpg, _nachher_handy.jpg, _bild_pc.jpg (zweite Seite).

## Offen
M-1070 bis M-1072 in docs/qualitaet/maengelliste.md.
