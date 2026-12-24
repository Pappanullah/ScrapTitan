---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/BossService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BossService

TL;DR: Weltausbau W3: Bosse in eigenen Arenen. Daten in BossConfig. Ablauf: Spieler betritt die Arena -> Boss steigt auf (unverwundbar) -> drei Phasen mit roten Warnzeichen -> Beute und Geld -> Pause -> naechstes Mal eine Stufe schwerer. Verlaesst alles die Arena, zieht er sich zurueck und ist wieder voll.

## Datei
`src/server/services/BossService.luau` (1180 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]
- [[EnemyService]]
- [[HafenKit]]
- [[PlayerDataService]]
- [[SceneryKit]]
- [[StationKit]]
- [[ZoneIsland]]

## Genutzt von
- [[AdminTestService]]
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
- Erwaehnt in Lune-Test(s): 32

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
