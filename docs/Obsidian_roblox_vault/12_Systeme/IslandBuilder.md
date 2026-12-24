---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/world/IslandBuilder.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# IslandBuilder

TL;DR: O76 P3: runde Schrottinsel mit Gelaender, hellem Weg und einem gemeinsamen Verkaufstrichter. Die alte Welt wird nur unsichtbar geschaltet, damit andere Services ihre Objekte weiter finden. Abschalten: FeatureFlags.NEW_ISLAND = false

## Datei
`src/server/world/IslandBuilder.luau` (272 Zeilen), Schicht: Server-Welt. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[HubBuilder]]
- [[IslandDecor]]
- [[SceneryKit]]
- [[StationKit]]

## Genutzt von
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
