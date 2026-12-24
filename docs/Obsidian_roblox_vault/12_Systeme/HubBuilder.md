---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/world/HubBuilder.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# HubBuilder

TL;DR: O76 P3: die Stationen rund um den Startplatz als kleine Spielzeug-Haeuser. Jede ist an ihrer Silhouette erkennbar und bewegt sich. "OpensWindow" liest der Client und haengt selbst den Oeffnen-Knopf an. Lokale Achsen je Station: -Z ist vorn (Knopf, Blick zum Startplatz), Haus dahinter.

## Datei
`src/server/world/HubBuilder.luau` (881 Zeilen), Schicht: Server-Welt. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[SceneryKit]]
- [[StationKit]]

## Genutzt von
- [[IslandBuilder]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
