# Entscheidungen (Standardantworten, damit Claude nicht fragt)

Grundton: hell, bunt, spielzeughaft, abgerundete Formen, Top-10-Roblox-Niveau, fuer ein zehnjaehriges Kind auf einem billigen Handy. Keine Glyphen, keine Emojis. ASCII-Umlaute in Dateien.

## Fragen NUR an den User bei
Geld (Kaeufe, Abos, Credits, Meshy), Upload (nur Satz "Upload jetzt <Datei>"), Place speichern (nur "Speichere die Place"), Veroeffentlichen, endgueltigem Loeschen, Anmeldungen, Dingen im Roblox-Konto. Alles andere entscheidet Claude nach dieser Tabelle und schreibt die Entscheidung in die Maengelliste.

## Standardantworten
| Frage | Standard | Warum |
|---|---|---|
| Farbe eines Gegners | Hauptfarbe aus der Zonenfarbe (WorldConfig accent), Gegenfarbe fuer Augen und Auftakt-Leuchten (Gelb, Orange, Cyan); Koerper gesaettigt, nie grau | Lesbarkeit fuer Kinder, Zonen erkennbar |
| Weiss oder Grau (Schnee, Metall, Knochen) | immer eine Spur Farbe (Blau-, Gelb- oder Rosa-Stich), nie reines Grau | wirkt sonst matt (SnowGolem-Foto) |
| Groesse Gegner | Zielwerte aus dem Paket (TARGET SIZE); Abweichung ueber 5 % gilt als Fehler | Spielbalance, Treffer-Hitboxen |
| Groesse Boss | mindestens 2,5x Gegnerhoehe der Zone | Wow-Gefuehl |
| Groesse Titan | Hoehe 12x Spielfigur oder mehr (je Stufe groesser) | Kernversprechen "riesiger Roboter" |
| Dreiecke | Gegner 2500, Boss 5000, Titan 8000, Begleiter 3000 (Test 37) | billiges Handy |
| Vertexfarben | fuer Roblox immer weiss (`glb_vertexfarben_weiss.py`), die Farbe kommt aus dem Hex im Teilnamen | doppelte Toenung machte Figuren schwarz (M-0722) |
| Teilnamen | `<Id>__<teil>__<RRGGBB>`, englisch, klein, kein generischer Name (`part`, `mesh`, `_or_`) | Test 37, Einfaerbung |
| Neon/Glow | nur Augen, Mundinneres, Risse, Kerne, Funken (MESH_GLOW); nie Flaechen groesser als 25 % der Figur | Neon-Flaechen wirken flach und kosten |
| Zone eines neuen Gegners | die Zone, in der der Gegnertyp laut WorldConfig steht; sonst Paketordner | Konsistenz |
| Gegnerverhalten | aus EnemyConfig.behavior; neues Verhalten nur mit Auftakt (windup) und Warnring | Fairness: jeder Angriff ist vorher zu sehen |
| Auftakt | Mindestens 0,55 s, fuer Boss-Angriffe mindestens 1,0 s | Ausweichfenster fuer Kinder |
| Schaden einer Stufe-1-Zone | so, dass ein Spieler ohne Ruestung mindestens 8 Treffer aushaelt | Anfaenger |
| Namensgebung Gegner | zwei englische Woerter, ein Bild im Kopf (LavaSlug, SnowGolem); Anzeigename mit Leerzeichen | Kinder merken es sich |
| Namensgebung Dateien | `<Id>.glb`, `<Id>_spielnamen.glb`, `<Id>_roblox.glb`, `<Id>_manifest.json` | annehmen.py |
| Animation | idle und walk als Schleife, alle anderen einmalig; Schlagmoment innerhalb 0,15 s vom Auftakt aus EnemyConfig | glb_clips.py misst es |
| Handy | alles, was auf dem Handy nicht laeuft, wird vereinfacht, nicht entfernt (LowVfxMode, weniger Teile) | Zielgeraet |
| Foto | PC und iphone_17_pro quer, 30 Studs Abstand, 20 s warten, Figur angeheftet mit Schutzschild, Gegner im Himmel bei Y=300 | wiederholbar |
| Reihenfolge der Modelle | Startzone und haeufigste Gegner zuerst, dann Bosse der Zone, dann Begleiter, Titanen zuletzt | Spielwirkung je Modell |
| Fremde Figuren | nie; erkannte Aehnlichkeit mit einer fremden Figur oder einem Logo ist ein Fehler, Modell zurueck | Recht |
| Gamepass-Preise | Vorschlag aus Monetization.luau (49 bis 499 Robux), nichts unter 25, nichts ueber 999 | faire Kinder-Preise |
| Zufallsprodukte | nur mit angezeigten Wahrscheinlichkeiten und PolicyService-Pruefung | Roblox-Regeln |
| Qualitaet "fertig" | erst ab Beweisstufe B; Handy-Aussagen ohne Geraet hoechstens C | Beweisregeln |

## Bei Zweifel (Reihenfolge)
1. Steht es hier? Dann so. 2. Steht es in `docs/FRONTPAGE_DESIGN_BIBLE.md`? Dann so. 3. Sonst: die hellere, buntere, einfachere Variante waehlen, die Entscheidung in die Maengelliste eintragen und weiterarbeiten. Nie auf Antwort warten, wenn etwas anderes ansteht.
