---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/CompanionDroneService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CompanionDroneService

TL;DR: O76: klein, neben der Schulter und eher vorn, damit sie nicht vor der Kamera schwebt

## Datei
`src/server/services/CompanionDroneService.luau` (438 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]
- [[PlayerDataService]]
- [[SecurityAudit]]
- [[WorldBuilderService]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CutBreakGroup]] | empfaengt vom Client |
| [[CutterBeamFx]] | sendet an alle Clients |
| [[DroneHaulFx]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`, `withTransferLock`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
