---
type: fehler
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [fehler/klasse]
aliases: []
quelle: docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fehlerklasse_Prozess

TL;DR: Kategorie Prozess, Pakete, Pruefung: 66 Maengel, davon 8 schwer oder blockierend, 19 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
66 Eintraege. Schwere: K 25, M 33, S 8. Status: behoben 19, gebaut 9, offen 36, widerlegt 2.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- keine erfasst

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0599 | Blickrichtung erzeugter Modelle | AnglerBot kam als Seitenansicht des Fisches mit blauem Rumpf und ohne die zwei Metallbeine der Referenz heraus; die Blickrichtung ist laut `rezepte.json` bei Maul, Lampe und Schneckenaugen einheitlich... | offen |
| M-0602 | Modelle nicht im Spiel | die Vorlagen `BB_<Id>` stehen nur dann im Spiel, wenn sie in `ReplicatedStorage.Assets` im gespeicherten Place liegen; ich habe sie nach dem Test aus dem Edit-Place entfernt und nichts gespeichert -> ... | offen |
| M-0604 | Nutzungsbedingungen | die Lizenz der erzeugten Meshes (Eigentum, Weitergabe, Moderation) wurde nicht aus einer Roblox-Seite gelesen; nur DevForum und Newsroom zu Cube 3D gelesen -> **Roblox-Nutzungsbedingungen zu generativ... | offen |
| M-0605 | Handy-Leistung | 2500 Flaechen und 4 Texturen je Gegner, bei bis zu 15 Gegnern gleichzeitig: Bildrate und Texturspeicher am Handy-Format nicht gemessen -> **Messung mit 15 erzeugten Gegnern im Studio (Geraete-Simulati... | offen |
| M-0609 | Aehnlichkeit Eigenbau | die 36 Blender-Gegner aus Etappe C gleichen den Referenzbildern nur grob (Klotzfiguren: Turret ohne Beine, Schnecke ohne Lava, Angler ohne Zaehne und Beine); die gebauten Modelle sind sauber, aber nic... | offen |
| M-0667 | keine Rueckmeldung ueber Lauf | niemand misst, ob Claude Design den Prompt komplett verarbeitet (Prompt ist 24 KB lang); Abbruch oder gekuerzte Antwort faellt erst bei der GLB auf -> **Pilot mit Master v2 abwarten, dann Prompt kuerz... | offen |
| M-0695 | Teilelisten generisch | alle 80 PROMPT.md sagen "4 bis 8 figure-specific parts you name yourself", keine Hex-Tabelle (Skript: 0 von 80 konkret) -> **Teiletabelle mit Hex und Glow je Paket (V3 L4), Hex-Vorschlag aus bild_prue... | offen |
| M-0710 | Studio-Weg verlangt Ordner | Open-Cloud-Upload nimmt nur Dateien aus assets\kenney, assets\badges, assets\blender\exports; unsere GLB liegen in docs -> **ein Ja des Users, GLB-Kopien nach assets\blender\exports\claude_design (Unt... | offen |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]]
