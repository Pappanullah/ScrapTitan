# Welle 1: Stand (15.12.2026)

| Ding | Stufe | Beleg |
|---|---|---|
| Zahnrad-Wüste als Insel bei (450, 260), Radius 90 | B (PC) | Bild: Sand, Zahnräder, Kakteen, Seilbahn-Platz |
| Säure-Sümpfe als Insel bei (0, 520), Radius 90 | B (PC) | Bild: dunkles Moor, Pilze, Säure-Becken, Seilbahn-Platz |
| Zugang gesperrt ohne Titanen („Defeat 4 titans first (0/4)“) | B (Meldung), C (Titanzahl per Konsole gesetzt) | Bild |
| Hin und Rück per Platz (Teleport an Platz) | C | Konsole + Position gelesen |
| Boden-Beute (Zahnrad-Rohling $45, Moor-Erz $80) wird aufgehoben | B | Beutel stieg auf $205, Geld im Beutel |
| Rauchtest | C | 38 PASS, 0 FAIL, 0 ERR |
| Handy-Ansicht | NICHT geprüft | – |
| Karte-Fenster, Schnellreise, Wetter, Gegner, Boss | NICHT gebaut | kommt in W1b, W2, W3 |

Zugang heute über `profile.titanCount` (Zonen: 4 und 7 Titanen). Es gibt noch keine Spielerstufe.
Bekannt: Kakteen wirken dick, keine Brücken zwischen den Inseln (nur Platz-Reise), Nebel/Sandsturm fehlen.

## Welle 1b: Karte und Schnellreise (15.12.2026)
| Ding | Stufe | Beleg |
|---|---|---|
| Karte-Fenster (Knopf „★ KARTE“ links, Taste M) mit 5 Inseln | B (PC, Maus-Klick), B fürs Aussehen am Handy (iPhone-7-Simulation) | Bilder |
| Unbesuchte oder gesperrte Insel zeigt „?“ | B | Bild |
| Erster Besuch schaltet Schnellreise frei, +$250 × Geld-Faktor (Wüste $400) | B (Meldung/Karte), Besuch per Konsole herbeigeführt (C) | gespeichert in `questProgress["_zones"]` (Schema bleibt 6) |
| Schnellreise kostet $150 × Geld-Faktor (Wüste $240) und wird über `spendCash` abgezogen | B (Klick auf „Travel there $240“ bringt in die Wüste) | Bild, Position gelesen |
| Zu wenig Geld: „Fast travel costs $240“, keine Reise | B | Bild |
| Rauchtest | C | 38 PASS, 0 FAIL, 0 ERR |
Eigene Fehler: Karte-Knopf lag erst auf dem Geld-Feld (verschoben); Inselnamen waren abgeschnitten (Knopf schnitt Kinder ab); die Preise sollten abgezogen werden, `addCash` lehnt Minus ab, deshalb `spendCash`.
Nicht geprüft: echtes Handy, Gamepad, Doppelreise-Wettlauf, Speichern/Laden der Entdeckungen über echten Neustart (nur Test-Speicher).
Offen: Schrotthafen und Giesserei sind auf der Karte, aber nicht per Schnellreise erreichbar (zu Fuß/Seilbahn). Konsole-Knopf „⚙ DEV“ liegt am Handy über dem Shop-Knopf (nur Besitzer).
