# Studio-Welle 5: Aufgaben-Fenster (Quests, Stand 26.12.2026)

## Vorher (vor der ersten Aenderung, Beweis B)
docs/neubau-360/fotos/ui_welle5_aufgaben_vorher_pc.jpg und ui_welle5_aufgaben_vorher_handy.jpg: gruenes Material-v5-Fenster, vier Reiter, drei Karten.

## Umgesetzt
- QuestWindow: Rahmen mit Titelband und X-Knopf (StudsUi.skinWindow), vier Reiter (skinTab, aktiv = hell), drei Tageskarten mit karte_01, Knoepfe mit gruener Platte (skinTextButton). Zustand je Knopf ueber _studsState: bereit = volle Platte, dunkle Schrift; offen/laeuft = abgedunkelte Platte, helle Schrift; abgeholt = goldene Schrift.
- Wochen- und Suche-Seite bleiben flache dunkle Flaechen (die breite Karte verzerrte das Kartenbild).
- Fenster in Studs-Stil 36 px hoeher (Handy 14 px), sonst ueberlappt der Abholen-Knopf die Anzeigen; am Handy begrenzt die Hoehe die Skalierung (Knoepfe sonst unter 44 px).
- Oeffnen im Test ueber das Spieler-Attribut QAOpenModal = "Quests" (Klicks im Studio-Test loesen keine Knoepfe aus).

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
- PC 1809x632: Reiter 138x54, Knoepfe 161x52, X 52x52, Bildrate 66 (Wochenseite offen, vor dem Rauchtest), /smoketest PASS 40 / FAIL 0 / Fehler 0.
- iPhone 17 Pro quer (750x381, Skalierung 0,85): X 44x44, Reiter 117x46, Knoepfe 137x46 bzw. 310x44, keine Schrift unter 14 px; Bildrate 52 bis 73 im Simulator.
- Fotos: ui_welle5_aufgaben_nachher_pc.jpg, _nachher_handy.jpg, _woche_pc.jpg, _woche_handy.jpg (Woche zeigt den bereiten "Claim!"-Zustand, echter Spielstand der Test-Sitzung).

## Offen
M-1066 bis M-1069 in docs/qualitaet/maengelliste.md.
