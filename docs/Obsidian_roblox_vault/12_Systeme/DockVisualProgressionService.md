---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DockVisualProgressionService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DockVisualProgressionService

TL;DR: Zeigt die Dock-Stufen 1 bis 4 visuell pro Spieler (Titel DOCK STUFE n, Pulse-Effekte, Hype-Labels, Terminal-Anker) mit Hype-Limiter.

## Datei
`src/server/services/DockVisualProgressionService.luau` (1246 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[ContextOfferService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[DockService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[HangarHypeFx]] | sendet an alle Clients, sendet an Client |
| [[HangarUpgradeFx]] | sendet an alle Clients, sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
