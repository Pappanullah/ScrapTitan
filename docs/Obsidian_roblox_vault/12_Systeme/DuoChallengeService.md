---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DuoChallengeService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DuoChallengeService

TL;DR: Overhaul 73: Duo-Challenge ("Schneidet zusammen"). Zwei Mates (Crew oder gleiche PartyId) treffen den Titan innerhalb von 10 s nacheinander = 1 Schritt. 3 Schritte = Belohnung fuer beide. 0 Persistenz (nur Session-Tabellen).

## Datei
`src/server/services/DuoChallengeService.luau` (221 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CrewService]]
- [[PlayerDataService]]
- [[SecurityAudit]]
- [[TitanWindowService]]

## Genutzt von
- [[AdminTestService]]
- [[ExtractionRiskService]]
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an Client |
| [[DuoChallengeSync]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `isAlive`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
