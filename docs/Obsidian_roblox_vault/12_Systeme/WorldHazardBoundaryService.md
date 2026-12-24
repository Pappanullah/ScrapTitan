---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/WorldHazardBoundaryService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WorldHazardBoundaryService

TL;DR: Die neue Inselwelt ist viel groesser als die alte Arena (Lageplan docs/o77/lageplan.md)

## Datei
`src/server/services/WorldHazardBoundaryService.luau` (430 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[HazardDeathFx]] | benutzt, Richtung nicht ermittelt |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
