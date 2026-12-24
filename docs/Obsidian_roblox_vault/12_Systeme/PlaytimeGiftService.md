---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/PlaytimeGiftService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# PlaytimeGiftService

TL;DR: Geschenke fuer Spielzeit: nach 5, 10, 20, 30 und 45 Minuten Geld, ohne Knopf. Nur wer sich bewegt, sammelt Zeit (AFK zaehlt nicht).

## Datei
`src/server/services/PlaytimeGiftService.luau` (99 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[PlayerDataService]]

## Genutzt von
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
