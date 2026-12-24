---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/BadgeAwardService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BadgeAwardService

TL;DR: Vergibt die Abzeichen. Erster Schnitt und erster Ausbau werden am Spielstand abgelesen, so bekommen sie auch Spieler, die das schon frueher geschafft haben.

## Datei
`src/server/services/BadgeAwardService.luau` (135 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[DataService]]
- [[PlayerDataService]]

## Genutzt von
- [[RaidRewardService]]
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
