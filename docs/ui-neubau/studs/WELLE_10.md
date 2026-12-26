# Studio-Welle 10: Pass-Ring und Handel/Team-Zeilen (Stand 26.12.2026)

## Umgesetzt
- Pass (M-1085 behoben): Tier-Plakette, Belohnungstext und Knopf rutschen hinter den Ring links der zeile_01; der gelbe Streifen (RarityStrip) entfaellt.
- Handel und Team (Teil von M-1080): Anfrage-Karte, Spielerzeilen, Team-Status und Team-Zeilen bekommen zeile_01. Hilfsfunktion _skinRow in TradeModal rueckt Texte hinter den Ring und entfernt den Streifen. Die Reiter bleiben im alten Look (M-1080 offen).
- Prompt-Paket 10 geschrieben: GEMINI_PAKETE/PAKET_10.md (Querformat-Karten fuer Titel, Karten mit Schild in vier Zustaenden). Wartet auf "Paket 10 ist da" (M-1083, M-1084).

## Messung (Beweis B, Studio Test-Kopie)
- PC: Bildrate 73, /smoketest PASS 40 / FAIL 0 / Fehler 0.
- Handy iPhone 17 Pro quer: kleinster Pass-Knopf 48,6 px, Team-Zeile und Knopf lesbar.
- Die Handel-Spielerliste und Anfrage-Karte sind in Studio leer (kein zweiter Spieler); nur die Team-Zeile wurde gesehen (Beweis B), die anderen Zeilen nur per Code gelesen (Beweis D).
- Fotos: ui_welle10_{pass,team}_nachher_{pc,handy}.jpg, Pass-Vorher = ui_welle9_pass_nachher.

## Offen
M-1080 (Reiter), M-1083, M-1084, M-1086.
