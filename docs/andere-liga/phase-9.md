# Phase 9: Leistung und Stabilität – Stand 15.12.2026

Alle Messungen in Studio auf dem Entwickler-PC (Stufe C). Handy-Werte fehlen weiter (Stufe A, Nutzer-Test).

## Gemessen
| Was | Wert |
|---|---|
| Server: Teile im Workspace | 6.400 (6.174 fest, 226 beweglich) |
| Server: geparkte alte Welt in `ServerStorage` | 4.911 Teile (werden nie an Spieler gesendet, kosten nur Server-Start und Server-Speicher) |
| Server-Herzschlag | 0,33 ms |
| Client: Teile | 6.491, davon 3.545 mit Schatten, 455 durchsichtig, 1.015 Meshes |
| Client: Lichter an / Partikel an / Beams / SurfaceGuis / BillboardGuis | 2 / 23 / 16 / 108 / 95 |
| Client: Bildrate (5 s, Studio-PC) | im Mittel 53,9 FPS, 95 % der Bilder unter 22,4 ms, schlechtestes 28,3 ms |
| Kleine Schattenwerfer (< 2 Studs) | nur 202, Umbau lohnt nicht |
| StreamingEnabled | an |

## Angriff auf die Server-Schnittstellen (Stufe B im Spiel, Testskript als Ausgangslage = C)
- 525 Fehlpakete (NaN, ±unendlich, −1, 2^53, 5000 Zeichen, Tabellen, Instanzen, Vektoren, falsche Anzahl Argumente) an 25 Remotes: **0 Server-Fehler**, 320 Sicherheits-Meldungen, nur die bekannte Warnung zur Kennung 203785492 im Log.
- Zweiter Lauf nach der Änderung unten: 1.200 Pakete → 800 Verstöße, **28 Log-Zeilen**, 0 Fehler.
- Code (Stufe D): alle 24 Dienste mit `OnServerEvent` prüfen Typ und Rate. Ohne Rate-Begrenzung ist nur der Listener in `CompanionDroneService` (merkt sich nur den letzten Schnitt, ungefährlich).
- Beobachtung: Das Geld sank während des Angriffs von 12,3K auf 11,1K. Ursache sehr wahrscheinlich ein Aufruf ohne Argumente an `CraftRelic`/`RequestDroneFusion`, die ohne Argumente erlaubt sind und Geld kosten; das ist eine erlaubte Aktion des Spielers und kein Ausnutzen (Stufe E, Quelle nicht bis zum Eintrag verfolgt). Der Studio-Speicher ist nur der Ersatz im Arbeitsspeicher, nichts wurde gesichert.

## Geändert
- `SecurityAudit.logViolation`: Warnungen nur noch für die ersten 20 Verstöße je Spieler, danach jede 100. Vorher schrieb jedes Fehlpaket eine Zeile, ein Flut-Client konnte das Server-Log füllen. Die Zählung selbst und die Aufräum-Logik bei `PlayerRemoving` bleiben.
- `docs/ZAHLEN.md` und Systemkarte neu erzeugt (Zeilenzahl).

## Geprüft nach der Änderung
`/smoketest` in Studio: 36 PASS, 0 FAIL. Release-Gate EXIT 0 (27 von 27).

## Mängel (neu)
1. Es wird weiter nur protokolliert, nie reagiert: ein Client, der Tausende Fehlpakete schickt, wird nicht getrennt (Absicht gegen falschen Alarm, Entscheidung offen, Stufe D).
2. 108 SurfaceGuis und 95 BillboardGuis im Client-Bild sind für billige Handys viel (Stufe D; nicht gemessen).
3. 3.545 Schattenwerfer sind groß, nicht klein; ob das Handy damit unter 30 FPS fällt, ist unbekannt (Stufe E).
4. Alte Welt 4.911 Teile: weiter beim Serverstart gebaut und geparkt (Umbau nötig, Nutzen nur Startzeit und Server-Speicher).
5. Die Kennung 203785492 meldet weiter eine Warnung (Quelle nicht gefunden).
6. Die Spieler-Daten-Migration (`_migrateProfile`) hat keinen eigenen Test ohne Studio; ein kaputter oder leerer Stand wurde nicht im Spiel geladen (Stufe D).

## Nicht geprüft
Handy-Bildrate und -Wärme, Speicher des Clients, Netzlast mit mehreren Spielern, Lag-Simulation, echter Neustart mit echtem Datenspeicher.
