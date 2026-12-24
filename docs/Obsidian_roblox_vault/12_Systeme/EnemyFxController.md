---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/EnemyFxController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EnemyFxController

TL;DR: Treffer und Tod der Gegner am Client: Funken bei jedem Treffer (Attribut HitSeq), beim Tod (Attribut Dying) fliegen bis zu 8 Teile als Kopien weg. Server schickt nur die Zaehler; hier gilt LowVfxMode. Alle Effekte sind zeitlich begrenzt; hoechstens 24 gleichzeitig.

## Datei
`src/client/controllers/EnemyFxController.luau` (156 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
