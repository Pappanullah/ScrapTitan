---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/WeakpointController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WeakpointController

TL;DR: Schwachstellen des Titans sichtbar machen (Referenz REF_BOSS_092 "hier schneiden"): pulsierende Kugel, Ring und Pfeil (3D-Teile, Schweissnaht am Teil) ueber jedem Teil mit IsCritWeakpoint (gold) oder IsTitanCore (tuerkis), auch durch den Koerper hindurch. Hoechstens 4 Markierungen; mit LowVfxMode ohne Pulsieren....

## Datei
`src/client/controllers/WeakpointController.luau` (201 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
