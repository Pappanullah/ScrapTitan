---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/QuestService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# QuestService

TL;DR: Verwaltet Aufgaben mit Fortschritt (recordProgress), prueft das Ziel bei ClaimQuest und zahlt die Cash-Belohnung aus, mit Rate-Limiter; die Rotation liegt in QuestRotation.

## Datei
`src/server/services/QuestService.luau` (99 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[DataService]]
- [[PlayerDataService]]
- [[QuestRotation]]
- [[SecurityAudit]]

## Genutzt von
- [[DockService]]
- [[SalvageService]]
- [[Server_Init]]
- [[TitanSpawnerService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ClaimQuest]] | empfaengt vom Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
