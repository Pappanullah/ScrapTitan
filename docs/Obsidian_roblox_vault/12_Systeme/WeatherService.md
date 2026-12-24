---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/WeatherService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WeatherService

TL;DR: Wetterzyklus alle 300 s mit drei Wetterlagen (Industrie-Abendrot, Neon-Smog Nacht, Ionen-Sturm) und deren Schaden- bzw. Cash-Synergien.

## Datei
`src/server/services/WeatherService.luau` (162 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[WeatherState]] | sendet an alle Clients, sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
