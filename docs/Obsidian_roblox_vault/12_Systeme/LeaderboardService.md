---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/LeaderboardService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# LeaderboardService

TL;DR: Top-Cash-Rangliste ueber OrderedDataStore (Studio nutzt Suffix _StudioTest) und Podest-Statuen fuer Raenge 1 bis 3 inklusive Prestige-Season-Liste.

## Datei
`src/server/services/LeaderboardService.luau` (632 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[WorldBuilderService]]

## Genutzt von
- [[BossRushService]]
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
