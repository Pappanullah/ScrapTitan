---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/MagnetService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# MagnetService

TL;DR: O76 P4: Magnet. Abgeschnittene Teile fallen erst sichtbar, dann fliegen sie zum Spieler.

## Datei
`src/server/services/MagnetService.luau` (184 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[CarryService]]
- [[Giesserei]]
- [[PlayerDataService]]

## Genutzt von
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
