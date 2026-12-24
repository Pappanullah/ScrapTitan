---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/RebirthService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# RebirthService

TL;DR: Wiedergeburt: Limiter fuer RequestRebirth, setzt einen Rang-Schild (BillboardGui RebirthRankTag) ueber dem Kopf und erneuert ihn bei jedem Spawn.

## Datei
`src/server/services/RebirthService.luau` (144 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[DataService]]
- [[DockTrophyService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[RequestRebirth]] | empfaengt vom Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
