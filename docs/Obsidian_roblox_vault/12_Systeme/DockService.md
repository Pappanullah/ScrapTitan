---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DockService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DockService

TL;DR: O76: Spielzeug-Docks auf der Insel (nur Optik)

## Datei
`src/server/services/DockService.luau` (1472 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[CoreCarrierService]]
- [[CrewService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[PlayerDataService]]
- [[QuestService]]
- [[SecurityAudit]]
- [[WorldBuilderService]]
- [[WorldEventService]]

## Genutzt von
- [[AdminTestService]]
- [[DailyRewardService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[SabotageFeedback]] | sendet an Client |
| [[ToggleDockShield]] | empfaengt vom Client |
| [[WorldEventPulse]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isWithinDistance`, `PlayerRemoving`, `withTransferLock`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
