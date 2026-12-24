---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/DockMarkerController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DockMarkerController

TL;DR: O76: wippendes Schild "DEIN DOCK" nur ueber dem eigenen Dock. Der Server setzt am Dock-Model das Attribut "OwnerUserId" (0 = frei).

## Datei
`src/client/controllers/DockMarkerController.luau` (108 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
