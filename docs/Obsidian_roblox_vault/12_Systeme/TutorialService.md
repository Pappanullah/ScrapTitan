---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TutorialService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TutorialService

TL;DR: Onboarding: setzt FTUE-Schritt-Attribute am Spieler, vergibt den Abschlussbonus einmalig, Remote SkipTutorial mit Limiter, simulateForTest prueft alle Schritte.

## Datei
`src/server/services/TutorialService.luau` (95 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[DataService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]
- [[UpgradeService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[SkipTutorial]] | empfaengt vom Client |
| [[TutorialComplete]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
