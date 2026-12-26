# Studio-Welle 7: Mehr-Menue, Tagesbelohnung (Geschenk), Sammlung (Stand 26.12.2026)

## Vorher (vor der ersten Aenderung, Beweis B)
docs/neubau-360/fotos/ui_welle7_{mehr,geschenk,sammlung}_vorher_{pc,handy}.jpg: blaue Material-v5-Fenster mit farbigem Band.

## Umgesetzt
- StudsUi.skinWindow bekommt einen optionalen Parameter extraHeight (zusaetzliche Fensterhoehe, weil der Rahmen Platz frisst).
- StartHud (Mehr-Menue): Rahmen und X-Knopf; die sechs bunten Kacheln mit Symbolen bleiben. Zusatzhoehe PC 20, Handy 8.
- DailyWindow (Geschenk): Rahmen, X-Knopf, gruene Platte im Abholen-Knopf (skinTextButton). Die sieben Tageskarten bleiben (Zustandsfarben, Truhenbilder).
- IndexWindow (Sammlung): Rahmen, X-Knopf, drei Reiter (skinTab). Zusatzhoehe PC 40, Handy 10. Kartenraster bleibt.
- Oeffnen im Test: QAOpenModal = "Daily" bzw. "Index", Mehr-Menue mit Taste N.

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
- PC: Mehr-Kachel 155x134, Bildrate 70, /smoketest PASS 40 / FAIL 0 / Fehler 0.
- iPhone 17 Pro quer: Geschenk X 46x46, Abholen 537x51 (Skalierung 0,88); Sammlung X 45x45, Reiter 163x46 (0,86); Mehr-Kacheln 138x114 (0,89), keine Schrift unter 12 px.
- Fotos: ui_welle7_{mehr,geschenk,sammlung}_nachher_{pc,handy}.jpg.

## Offen
M-1073 bis M-1076 in docs/qualitaet/maengelliste.md.
