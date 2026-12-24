---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ServerBountyService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ServerBountyService

TL;DR: Server-Kopfgeld-Board mit vier Zielen (Weakpoints, Volatile Cargo, Zone-Wracks, Raid-Schaden), je 180 s Laufzeit, Cash-Belohnung, Trove und Rate-Limiter.

## Datei
`src/server/services/ServerBountyService.luau` (538 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[LootOrbBurst]] | sendet an alle Clients |
| [[ServerBountySync]] | sendet an alle Clients, sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
