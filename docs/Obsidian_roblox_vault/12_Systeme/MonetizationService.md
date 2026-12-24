---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/MonetizationService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# MonetizationService

TL;DR: Monetarisierung: prueft Paid-Random-Item-Policy und Gamepass-Besitz, bietet das Starter-Pack verzoegert an, startet ein Doppel-Glueck-Event; Code-Einloesung mit Limiter.

## Datei
`src/server/services/MonetizationService.luau` (286 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[BoostService]]
- [[DataService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[RedeemCode]] | empfaengt vom Client |
| [[ServerEventBanner]] | sendet an alle Clients |
| [[SetGiftTarget]] | empfaengt vom Client |
| [[StarterPackOffer]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
