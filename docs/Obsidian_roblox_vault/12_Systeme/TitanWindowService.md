---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TitanWindowService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanWindowService

TL;DR: Overhaul 74: "Titan-Fenster" - alle ~12 Min ein 60-s-Serverevent ("TITAN WANKT"): Schnitte x1.3 (innerhalb des Cut-Caps) und doppelte Duo-Challenge-Belohnung. Rein per Workspace-Attribut, 0 Persistenz. Requirt nur Shared (Zyklus-Gesetz).

## Datei
`src/server/services/TitanWindowService.luau` (100 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[AdminTestService]]
- [[DuoChallengeService]]
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
