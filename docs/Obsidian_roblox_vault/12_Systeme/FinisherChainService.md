---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/FinisherChainService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# FinisherChainService

TL;DR: Verwaltet die Finisher-Kette: bis 5 Weakpoint-Treffer innerhalb 10 s, je Stapel +8 Prozent Crit und +6 Prozent Cash, Stand in Workspace-Attributen.

## Datei
`src/server/services/FinisherChainService.luau` (93 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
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
