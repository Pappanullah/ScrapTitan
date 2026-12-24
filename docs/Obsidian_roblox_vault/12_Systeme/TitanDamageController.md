---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/TitanDamageController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanDamageController

TL;DR: Sichtbarer Schaden am Titan (Referenz 094): Rauch bei unter 75, Funken bei unter 50, dichter Qualm und Glut bei unter 25 Prozent. Liest nur das Attribut IntegrityPercent am ActiveTitan; hoechstens 5 Partikel-Quellen (2 am Anker, 3 in Rissen) und 1 Licht je Titan. Dazu Rost (Farbschleier per Highlight, weich...

## Datei
`src/client/controllers/TitanDamageController.luau` (561 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
