---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TradeService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TradeService

TL;DR: Server-Handel zwischen Spielern: Anfragen, Angebote (Cash und Core-IDs), Lock, Countdown, Remote TradeUpdate und Rate-Limiter.

## Datei
`src/server/services/TradeService.luau` (376 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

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
| [[TradeAction]] | empfaengt vom Client |
| [[TradeUpdate]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`, `withTransferLock`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
