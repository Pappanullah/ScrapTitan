---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/CrewService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CrewService

TL;DR: Verwaltet Crews (max. 3 Mitglieder) mit Rate-Limiter, zeigt ein CREW-Badge ueber dem Kopf und liefert einen Squad-Synergie-Multiplikator.

## Datei
`src/server/services/CrewService.luau` (280 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[DockService]]
- [[DuoChallengeService]]
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CrewAction]] | empfaengt vom Client |
| [[CrewUpdate]] | sendet an Client |
| [[SabotageFeedback]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `logViolation`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 18

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
