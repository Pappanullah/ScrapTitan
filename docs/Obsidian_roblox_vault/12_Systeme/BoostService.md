---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/BoostService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BoostService

TL;DR: Weltausbau W6: gibt Beschleuniger und Wachstumspakete aus. Derselbe Weg fuer echte Quittungen (MonetizationService) und fuer den Gratis-Test in Studio.

## Datei
`src/server/services/BoostService.luau` (116 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[DataService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[MonetizationService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BoostAction]] | empfaengt vom Client |
| [[BoostState]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 34

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
