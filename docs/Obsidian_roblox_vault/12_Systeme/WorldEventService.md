---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/WorldEventService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WorldEventService

TL;DR: Verwaltet Welt-Events (z. B. Blackout mit Kopflampen-SpotLights), sendet den Event-Status an Clients und setzt Modifikatoren als Workspace-Attribute.

## Datei
`src/server/services/WorldEventService.luau` (303 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[CarryService]]
- [[PlayerDataService]]
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[DevConsoleService]]
- [[DockService]]
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[WorldEventPulse]] | sendet an alle Clients |
| [[WorldEventState]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
