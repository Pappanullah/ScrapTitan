# Studio-Welle 3: Werkstatt-Fenster (Inventar), Stand 25.12.2026

Hinweis: Ein Fenster namens Inventar gibt es im Spiel nicht. Gemeint ist das Werkstatt-Fenster (Knopf GEAR, Taste H): Vorrat, sechs Ausruestungsteile mit Seltenheits-Slot und Upgrade-Knopf. Das ist der Platz, an dem die Slot-Bilder gebraucht werden.

## Vorher (vor der ersten Aenderung, Beweis B)
docs/neubau-360/fotos/ui_welle3_werkstatt_vorher_pc.jpg und ui_welle3_werkstatt_vorher_handy.jpg: blauer Rahmen, oranges Titelband, runde Slot-Kaesten im alten Kit, gruene Kaufknoepfe mit Preis und Zutaten.

## Umgesetzt
- GearController: Fenster mit StudsUi.skinWindow (Rahmen fenster_01, X-Knopf xknopf_01); Upgrade-Knoepfe mit StudsUi.skinPrice (knopf_01, Hoehe passend zur Zeile); nicht bezahlbar = dieselbe Platte dunkel getoent mit roter Zahl, bezahlbar = gruen mit dunkler Zahl; "Voll ausgebaut" als eigenes Textfeld ueber der Platte.
- StudsUi.slot(parent, level, size): Seltenheits-Slot (Stufe 1 gewoehnlich bis 5 mythisch, Stufe 0 = leer: derselbe graue Rahmen abgedunkelt) mit Innenfeld fuer das Symbol. Symbole: Saege sym_wk_05, Rucksack sym_menue_02, Stiefel sym_skill_03, Magnet sym_skill_05; Helm und Weste bleiben beim alten Bild (kein Studs-Symbol vorhanden).
- StudsUi.skin: ZIndex der Haut jetzt je nach ZIndexBehavior des Bildschirms (Global: gleich wie die Flaeche, Sibling: 0). Ursache: GearGui laeuft mit Global, die Haeute lagen zuerst hinter dem Inhalt und waren unsichtbar (Fehler gefunden im ersten Handy-Foto).
- Rueckfall auf den alten Look, wenn ein Bild fehlt: solange slot_01 keine Kennung hat, bleiben die Slots der Stufen 0 und 1 im alten Kit-Look (siehe unten).

## Wichtig: Upload fehlt
slot_01 (Rahmen gewoehnlich/leer, 341x333, PARTS-Eintrag schon da) ist NICHT hochgeladen (M-1042). Ohne dieses Bild zeigen die Stufen 0 und 1, also genau der Stand eines neuen Spielers, weiter den alten Slot. Stufe 2 bis 5 zeigen schon die Studs-Slots (slot_02 bis 05). slot_06 (Geheim) wird in diesem Fenster nicht gebraucht. Die Listenzeilen zeile_01 bis 03 (1634x175) lagen bereit, sind aber ebenfalls nicht hochgeladen; die Zeilen bleiben vorerst die dunklen Kaesten.

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
Fuer die Layoutpruefung wurde in der Studio-Kopie slot_01 mit der Kennung von slot_02 belegt (nur Test, steht nicht im Repo; die Slots zeigten deshalb im Foto alle blau).
- PC 1809x632: Fenster 902x551, Upgrade-Knopf 224x62, X-Knopf 52x52, keine feste Schrift unter 14 px, Bildrate 84, /smoketest SMOKE_PASS 40, SMOKE_FAIL 0, Fehler 0.
- iPhone 17 Pro quer (750x381, Skalierung 0,91): Upgrade-Knopf 189x49, X-Knopf 47x47, Bildrate 89 (Simulator), 199 Knoten im Fenster.
- Fotos: docs/neubau-360/fotos/ui_welle3_werkstatt_nachher_pc.jpg und ui_welle3_werkstatt_nachher_handy.jpg.

## Offen
Siehe M-1054 bis M-1059 in docs/qualitaet/maengelliste.md.

## Nachtrag 26.12.2026: slot_01 und Listenzeilen eingebaut (Nutzer: "Ja, lade slot_01 und die drei Zeilen hoch")
- Hochgeladen: slot_01, zeile_01, zeile_02, zeile_03 (Kennungen in AsphaltPbrAssets.StudsUi und ASSETS.md).
- GearController: jede Zeile bekommt ueber StudsUi.skin die Haut zeile_01 (normal); bei ausgebautem Teil wird per neuer StudsUi.swapImage auf zeile_02 (Gold) getauscht. zeile_03 (gesperrt) ist noch nirgends gebraucht.
- Stufe 0 und 1 nutzen jetzt das echte slot_01 statt des alten Slots.
- Messung (Beweis B, Studio Test-Kopie): PC 1809x632 Bildrate 62, Smoketest PASS 40 / FAIL 0 / Fehler 0; iPhone 17 Pro quer Zeilenhaut 494x56 (6 Zeilen), Bildrate 67.
- Fotos: docs/neubau-360/fotos/ui_welle3_werkstatt_final_pc.jpg und ui_welle3_werkstatt_final_handy.jpg.
- Mangel M-1064: Zeilenhaut am Handy nur 56 px hoch, Ringe/Kapseln des Bildes wirken gestaucht; Zeile "ausgebaut" (zeile_02) im Foto nicht gesehen.
