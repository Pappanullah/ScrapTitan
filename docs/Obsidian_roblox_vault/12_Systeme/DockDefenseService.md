---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DockDefenseService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DockDefenseService

TL;DR: Baut pro Spieler ein Dock-Verteidigungs-Rig (Turret, Stolperlaser, Vault-Ringe) im Arena-Ordner auf und begrenzt den Kauf per Limiter.

## Datei
`src/server/services/DockDefenseService.luau` (347 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[GadgetService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BuyDockDefense]] | empfaengt vom Client |
| [[GadgetVfx]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `logViolation`, `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
