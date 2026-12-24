---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/EnemyService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EnemyService

TL;DR: Weltausbau W2: Gegner der Zonen. Daten in EnemyConfig, Verhalten hier. Jede Art hat ein rotes Warnzeichen am Boden vor dem Treffer, nie mehr als EnemyConfig.MAX_DAMAGE Schaden und nach einem Treffer eine kurze Schonzeit. Weit entfernte Gegner schlafen (kein Rechnen). Schaden an Gegnern kommt ueber SalvageService...

## Datei
`src/server/services/EnemyService.luau` (1555 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AttackFx]]
- [[CarryService]]
- [[PlayerDataService]]
- [[SceneryKit]]

## Genutzt von
- [[AdminTestService]]
- [[BossService]]
- [[DevConsoleService]]
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 31, 38

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
