# Phase 8: Inhalt – Stand 15.12.2026 (Prüfung und Rechnung, keine Codeänderung)

Gespielt in Studio (Stufe B für Aussehen, Zahlen aus der Konfiguration im laufenden Spiel gelesen = C). Titanen per Chat-Befehl `/spawntitan mk1..mk5` (Testbefehl, Stufe C), Bilder mit festem Kamerapunkt (0/22/40 → 0/13/0).

## Eigener Fehler
Mein erster Versuch hat `TitanSpawnerService` per `require` ein zweites Mal geladen und dadurch einen zweiten `ActiveTitan` (MK5) neben dem echten erzeugt. Erkannt an zwei Modellen gleichen Namens, das falsche sofort gelöscht (nur in der Test-Sitzung, nichts gespeichert). Danach nur noch über den Chat-Befehl gespawnt.

## Titanen (gesehen, Stufe B)
| Klasse | Aussehen | Teile | Summe HP | Summe Wert | Gewicht kg | Geld-Faktor | Spawn-Gewicht |
|---|---|---|---|---|---|---|---|
| MK-I Rost-Krake | eigenes Modell (8 Fangarme) | 16 | 1120 | 464 | 144 | 1,0 | 52 |
| MK-II Uhrwerk-Engel | blauer Roboter, Flügel-Zacken | 18 | 1515 | 750 | 203 | 1,5 | 24 |
| MK-III Tiefsee-Riese | grüner Roboter, Bohrer-Hände | 20 | 1870 | 1043 | 241 | 2,5 | 13 |
| MK-IV Tiefsee-Koloss | lila Roboter, Stacheln | 20 | 2025 | 1223 | 247 | 3,5 | 7 |
| MK-V Sonnen-Riese | grauer Roboter, gelbe Sonnen-Strahlen | 20 | 2220 | 1478 | 253 | 5,0 | 4 |
Titan-Kern: 250 Wert, 100 HP, 18 kg.

## Mängel (neu)
1. MK-II bis MK-V haben dieselbe Körperform und dieselbe Größe; nur Farbe und Aufsätze unterscheiden sich. Auftrag §6 verlangt „jeder mit eigenem Aussehen“. Nur die Krake ist ein eigenes Modell (Stufe B).
2. Alle fünf Titanen sind gleich groß; der „Mythische“ wirkt nicht größer als der Standard-Titan (Stufe B).
3. Es gibt nur einen Titan pro Server zur Zeit und die Stufe steigt mit den Server-Siegen (`_stage`). Wer allein ist, sieht in den ersten Minuten fast nur Krake und Engel (Stufe D, `TitanSpawnerService.luau:1896`).
4. Tasche: Ab Stufe 8 (320 kg) ist sie größer als alle Teile eines Titans zusammen (höchstens 271 kg mit Kern). Stufen 8–16 kosten 9.200 bis 1.000.000 und bringen aus einem Titan allein nichts (Stufe D; Verdacht, solange nicht geprüft ist, ob Welt-Schrott zusätzlich den Beutel füllt).
5. Grundwert je kg: MK-I 3,2 · MK-II 3,7 · MK-III 4,3 · MK-IV 5,0 · MK-V 5,8 (Summe Wert / Gewicht, ohne Geld-Faktor); der Unterschied zwischen MK-I und MK-V ist beim Geld 5-fach, bei der Zeit zum Zerlegen nur 2-fach (HP 1120 gegen 2220). Seltene Titanen lohnen sich also stark, sind aber nur 4 von 100 (Stufe D).
6. Konsole: „ContentId rbxassetid://203785492 failed: Asset type does not match“ erscheint weiter 3-mal beim Start (alte Mängel M-0181, M-0306, M-0333). Gesucht in 16.995 Objekten (Server) und 13.629 (Client) sowie in der Spielerfigur und ihrer Beschreibung: keine Stelle gefunden. Die Kennung steht nirgends in `src/`. Vermutlich kommt sie aus Studio selbst (Stufe E).
7. Die Aufnahmen zeigen, dass die HUD-Karte „Buy now: Power“ dauerhaft unten mittig bleibt, auch bei $12,1K (Stufe B); sie bietet Aufwertung 50 $ an, obwohl der Spieler Tausende hat. Wirkt wie ein hängender Hinweis (Verdacht, Testprofil).

## Wirtschaft (gerechnet, Stufe C/D)
Gemessen im Spiel (Phase 7): 18 kg gaben 112 $, also 6,2 $/kg mit Serie x8.
Rechnung für Stufe 1 gegen die Krake: Schaden 25 je 0,35 s = 71 pro Sekunde, 42 kg Tasche = rund 330 HP = etwa 5 s Schnitt. Dazu etwa 7 s Weg hin, etwa 7 s zurück zum Verkauf = rund 20–25 s je Runde, Erlös grob 135–270 $ (3,2 $/kg Grundwert, Serie bis x8). Das sind grob 350–650 $ pro Minute am Anfang. Erste Aufwertung kostet 50 $: erreicht nach der ersten Runde (Ziel „unter 60 s“ wahrscheinlich erfüllt, Stufe D, nicht gestoppt).
Aufwertungen: Stärke und Tasche kosten je 1.000.000 auf Stufe 16 und 140 $ auf Stufe 3; die Kosten steigen ab Stufe 9 in festen 20.000/40.000/75.000/…-Stufen.
Ziele nach Zeit (Plan, nicht gemessen): 10 Minuten = Stärke und Tasche etwa Stufe 4–5; 1 Stunde = Stufe 8 und erste Wiedergeburt; 1 Woche / 1 Monat = nicht gerechnet (Wiedergeburt-Bonus bis 6x, Weichgrenze 6x, Hartgrenze 18x laut `EconomyConfig`).

## Nicht gebaut
Neue Titan-Modelle brauchen Blender (Verbindung steht noch aus) und Skalierung hängt an Animation und Treffer; beides ohne Gerätetest zu riskant für eine Änderung. Keine Codeänderung in dieser Phase, daher auch kein Release-Gate nötig (letzter Lauf grün).

## Offen
Handy-Zahlen, Ton, Wiedergeburt-Ablauf, Welt-Schrott als Einkommen, Server mit mehreren Spielern: nicht geprüft.
