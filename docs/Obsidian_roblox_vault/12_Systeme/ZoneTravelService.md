---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ZoneTravelService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ZoneTravelService

TL;DR: Weltausbau W1: Inseln der Zonen aus WorldConfig, Seilbahn-Plaetze, Zugangs-Huerde und Beute. Zugang heute ueber besiegte Titanen (profile.titanCount), bis es eine Spielerstufe gibt.

## Datei
`src/server/services/ZoneTravelService.luau` (460 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]
- [[PlayerDataService]]
- [[SecurityAudit]]
- [[StationKit]]

## Genutzt von
- [[DevConsoleService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an Client |
| [[ZoneMapAction]] | empfaengt vom Client |
| [[ZoneMapState]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `PlayerRemoving`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 30

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
