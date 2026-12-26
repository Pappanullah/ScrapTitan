# Studio-Welle 8: Talente, Stil, Starterpaket, Drohnen, Pass, Handel, Buch (Stand 26.12.2026)

## Vorher (Beweis B)
docs/neubau-360/fotos/ui_welle8_{talente,stil,starterpaket,drohnen,pass,handel,buch}_vorher_pc.jpg. Handy-Vorher-Fotos wurden nicht gemacht (M-1077).

## Umgesetzt
- StudsUi.skinTabs(body, count, ink, light): alle Reiter einer WindowKit.tabs-Reihe auf einmal in den Studs-Stil.
- SkillWindow (Talente): Rahmen, X-Knopf, vier Reiter. Zusatzhoehe PC 30, Handy 10.
- StyleWindow (Stil): Rahmen, X-Knopf, zwei Reiter.
- StarterPackWindow: Rahmen, X-Knopf, Kaufknopf nur mit echter Artikelnummer (der Zustand "Bald da" bleibt unveraendert, sonst dunkle Schrift auf dunkler Flaeche).
- DroneWindow (Drohnen): Rahmen, X-Knopf. Zusatzhoehe PC 40, Handy 12.
- SeasonPassModal (Pass), TradeModal (Handel): Rahmen, X-Knopf; eigene Reiter bleiben alt.
- CollectionController (Buch): Rahmen, X-Knopf, drei Reiter.
- Inhalte (Karten, Zeilen, Kaufknoepfe der Karten) bleiben im alten Look.

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
- PC: Bildrate 73; Reiter 141x50 (Talente), 296x50 (Stil), 242x50 (Buch); X-Knopf 48x48.
- iPhone 17 Pro quer: Skalierung 0,92 in allen sieben Fenstern, kleinste Tippflaeche 46 px, kein Knopf unter 44 px, keine Schrift unter 12 px, Bildrate 80.
- /smoketest PASS 40 / FAIL 0 / Fehler 0.
- Fotos: ui_welle8_<name>_{vorher_pc,nachher_pc,nachher_handy}.jpg.

## Offen
M-1077 bis M-1082 in docs/qualitaet/maengelliste.md.
