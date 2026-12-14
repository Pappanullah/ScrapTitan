# Runde 16 (Zwischenstand, 2026-12-14)

Ergebnis bisher: **NICHT ERFÜLLT**.

| Menge | Ziel | Stand |
|---|---|---|
| neue Mängel | 60 | 27 (M-0307 bis M-0333) |
| behoben (Stufe B, ohne eigene Fehler) | 30 | 20 |
| davon schwer/Blocker | 10 | 6 (M-0300, M-0317, M-0324, M-0327, M-0329, M-0330) |
| Bereich neu gebaut | 1 | 1 (Dock) |
| Bereiche angefasst | 5 | Oberfläche, Symbole, Welt, Verständlichkeit, Wiederkommen |
| Kataloge vollständig | 6 | 0 |
| neue Ideen | 5 | 0 |

Eigene Fehler: M-0319 (Fenster blieb liegen), M-0323 (Zahnrad über Bonus), M-0320 (Zahl hinter Knopf).

Geprüft (B, Studio-Gerätesimulation iphone_7 und 1080p): HUD, Kampf, Shop, Sammlung, Aufgaben, Geschenk, Stil,
Talente, Optionen, Starterpaket, Verkaufen, Dock.

Sperre: In `ungeprueft.md` stehen mehr als 10 Punkte. Nächster Schritt ist Prüfen, nichts Neues.

## Prüfschritt: ein ganzer Titan-Kampf

Ausgangslage per Testskript (Stufe C): Figur an jedes Teil gesetzt, gleicher Schneide-Befehl wie im Spiel.
Kern, Sockel und Flucht normal ausgelöst (B).

Belegt: Sieg, Abzeichen TITAN_DOWN (Konsole), Stufe 1 -> 2, Flucht 2 -> 1, Kern auf Sockel, „+$8/s“,
Verkaufen auf dem Dock-Feld. U-05, U-12, U-13, U-19, U-22 gestrichen.

Zwischenstand: 43 neue Mängel (Ziel 60), 27 behoben mit Stufe B (Ziel 30). Ergebnis weiter **NICHT ERFÜLLT**.

## Kampf am Handy (Simulation iphone_7, Stufe B fürs Aussehen)

Behoben: M-0342, M-0350 bis M-0353. Gebaut, nicht erneut ausgelöst: M-0334, M-0344, M-0349, M-0354, M-0355 (U-24).

Zwischenstand: 56 neue Mängel (Ziel 60), 32 behoben mit Stufe B (Ziel 30, erreicht), davon 12 schwer (Ziel 10,
erreicht), 1 Bereich neu (Dock), Kataloge 0 von 6, neue Ideen 0 von 5. Ergebnis weiter **NICHT ERFÜLLT**.

## Knöpfe und Texte (Kataloge 04 und 06, TEILWEISE)

Gemessen auf 666x374 (iphone_7): 421 Texte in 18 Menüs, nur 2 passen nicht; 4 Fenster hatten Knöpfe unter 48 Pixel.
Ursache u. a.: Die Kamera meldet beim Start 1x1 Pixel, Handy-Abfragen beim Fensterbau galten deshalb als PC.

Katalog 06: TX-01 Nein (M-0363), TX-03 Nein (M-0363, M-0371), TX-07 Ja (C, nach M-0364), TX-08 Ja (C), TX-09 Ja (C),
TX-10 Ja (C), TX-15 Nein (M-0375), TX-27 Nein (M-0374). Alle übrigen TX: ungeprüft.
Katalog 04: KN-02 Nein (M-0366 bis 0370, M-0376), KN-58 Nein (M-0372). Alle übrigen KN: ungeprüft.

## Eigene Ideen (nicht gebaut, Sperre wegen Ungeprüft-Liste)
1. Beim ersten Titan-Sieg ein Foto-Moment: Kamera fährt um den liegenden Kopf.
2. Die Tasche wird sichtbar praller, je voller sie ist.
3. Ein kleiner Wegpfeil am Boden zum eigenen Dock, solange man den Kern trägt.
4. Fangarme, die man abschneidet, zappeln noch kurz weiter.
5. Freunde im selben Spiel bekommen ein gemeinsames Team-Zeichen über dem Kopf.

## Stand nach dieser Fortsetzung
71 neue Mängel (Ziel 60, erreicht), 38 behoben mit Stufe B (Ziel 30), 16 davon schwer (Ziel 10), 1 Bereich neu,
mehr als 5 Bereiche, Kataloge 0 von 6 vollständig (NICHT erreicht), 5 Ideen. Ergebnis **NICHT ERFÜLLT**.

## Katalog 21: Stabilität, Speichern, Sicherheit (vollständig beantwortet: 50 von 62 mit Ja/Nein = 81 %, 12 ungeprüft)

Angriffe: viermal gestorben (beim Schneiden, bei offenem Fenster, nach Reise-Befehl, zweimal direkt hintereinander):
keine Skriptfehler auf Server oder Client, keine doppelte Drohne, keine doppelte Oberfläche.

| Antwort | Nummern (Stufe) |
|---|---|
| Ja (B) | ST-01, 02, 03, 04, 06, 07, 08, 09, 10, 12, 13, 15, 18, 19, 20, 24 (nach M-0382), 29, 58, 59, 60, 62 |
| Ja (C) | ST-30, 31, 32, 36, 38, 42 |
| Ja (D, reine Code-Frage) | ST-16, 17, 25, 26, 27, 28 (DataService.luau), 39, 40, 41, 43, 44, 45, 46, 47, 48 (Dienste mit OnServerEvent/Triggered), 49 (AdminTestService.luau:76), 50, 51, 52 (MonetizationService.luau:190), 53, 55 (alle Server-Schleifen) |
| Nein | ST-05 (M-0333), ST-21 (M-0381) |
| ungeprüft | ST-11 (Kampftest nicht gelaufen), ST-14 (kein leerer Stand geladen), ST-22, ST-23 (nicht umgestellt und neu gestartet), ST-33, 34, 35, 37 (nicht auslösbar ohne zweiten Spieler oder Kauf), ST-54, 56, 57 (nicht einzeln geprüft), ST-61 |

Summe: 48 Ja (21 B, 6 C, 21 D), 2 Nein, 12 ungeprüft. Nach Abschnitt 9 gilt der Katalog damit nur als teilweise, weil offene Punkte nicht in den Nutzer-Tests stehen.

## Neuling gespielt (frischer Test-Spielstand, Stufe B)

Ablauf ohne Teleport: hinlaufen, E halten, Tasche nach 9 s voll, verkaufen (+$139), Shop, Stärke gekauft, +$150 Startbonus. Teststand danach wieder auf den normalen Test-Speicher gestellt.

## Katalog 21: Stabilität, Speichern, Sicherheit (VOLLSTÄNDIG)

| Antwort | Nummern (Stufe) |
|---|---|
| Ja (B) | ST-01, 02, 03, 04, 06, 07, 08, 09, 10, 12, 13, 14, 15, 18, 19, 20, 21, 22, 23, 24, 29, 58, 59, 60, 62 |
| Ja (C) | ST-11, 30, 31, 32, 36, 37, 38, 42, 56 (alle Modelle gelöscht: neuer Titan ohne Fehler), 57 (Speicher als nicht erreichbar vorgetäuscht: Spiel startet) |
| Ja (D, reine Code-Frage) | ST-16, 17, 25, 26, 27, 28, 39, 40, 41, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54 (kein Dienst mit Spieler-Tabelle ohne PlayerRemoving), 55 |
| Nein | ST-05 (M-0333), ST-61 (M-0392) |
| in Nutzer-Tests | ST-33, 34, 35 (zweiter Mensch oder echter Kauf) |

59 von 62 mit Ja/Nein (95 %), die übrigen drei stehen in den Nutzer-Tests.
