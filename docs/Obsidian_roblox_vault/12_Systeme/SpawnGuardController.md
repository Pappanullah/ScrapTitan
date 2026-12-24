---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/SpawnGuardController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SpawnGuardController

TL;DR: Schutz gegen Durchfallen: Beim Erscheinen ist der Boden um die Figur oft noch nicht geladen (StreamingEnabled). Die Figur bleibt dann fest, bis unter ihr etwas Festes liegt. Faellt sie trotzdem unter die Welt, kommt sie auf den letzten sicheren Punkt zurueck.

## Datei
`src/client/controllers/SpawnGuardController.luau` (101 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
