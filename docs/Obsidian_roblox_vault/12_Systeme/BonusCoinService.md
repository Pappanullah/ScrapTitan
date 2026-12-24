---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/BonusCoinService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BonusCoinService

TL;DR: Goldmuenzen in der Luft (Riesenrad oben, ueber den Trampolinen): wer hinkommt, sammelt sie ein. Der Server prueft selbst, wo die Figur ist; das Geraet meldet nichts.

## Datei
`src/server/services/BonusCoinService.luau` (87 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
