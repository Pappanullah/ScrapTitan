---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/PetService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# PetService

TL;DR: Weltausbau W7: Begleiter kaufen, fuettern, waehlen und das Sammel-Buch fuettern. Der Server prueft alles; der Client zeigt nur an.

## Datei
`src/server/services/PetService.luau` (208 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]
- [[DataService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an Client |
| [[PetAction]] | empfaengt vom Client |
| [[PetState]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
