---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ScrapSprinterService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ScrapSprinterService

TL;DR: Blechflitzer: eine goldene Aufzieh-Maus, die alle paar Minuten durch die Arena saust, vor Spielern wegrennt und beim Zerlegen Beute verstreut. Alle paar Sekunden muss sie sich neu aufziehen: das ist der Moment, sie zu erwischen.

## Datei
`src/server/services/ScrapSprinterService.luau` (407 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[PlayerDataService]]

## Genutzt von
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
