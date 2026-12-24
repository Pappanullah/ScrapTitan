---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ScrapRainService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ScrapRainService

TL;DR: Goldregen: alle paar Minuten regnet es Goldzahnraeder rund um den Titan. Ankuendigung, langsamer Fall mit Leuchtspur, Markierung am Boden, der Magnet sammelt ein. Niemand wird getroffen oder verletzt.

## Datei
`src/server/services/ScrapRainService.luau` (179 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]

## Genutzt von
- [[Server_Init]]
- [[TeamGoalService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
