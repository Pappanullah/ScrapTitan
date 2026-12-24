---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/CatapultService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CatapultService

TL;DR: Overhaul 72/74: Katapulte (Hub -> Pit/Rust Canyon, Rueckkehr-Pad Pit -> Hub). Keine Gameplay-Service-Requires (Zyklus-Gesetz); nur Shared + PlayerDataService + SecurityAudit. O74: 3 Whitelist-Ziele (Server haelt den Index, nie Positionen vom Client), Telegraph, Bogen-Verifikation per Raycast, Perfect Landing (XP,...

## Datei
`src/server/services/CatapultService.luau` (547 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CatapultLandFx]] | sendet an Client |
| [[CatapultLaunchFx]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
