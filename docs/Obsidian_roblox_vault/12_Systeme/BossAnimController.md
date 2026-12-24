---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/BossAnimController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BossAnimController

TL;DR: Boss lebt: atmet im Leerlauf, holt vor jedem Angriff sichtbar aus (steigt, lehnt sich zurueck, zittert) und schlaegt beim Wurf nach vorn. Rein am Client; der Server aendert die Lage des Bosses nie. Liest nur die Attribute Callout/CalloutAt/CalloutFor/Phase am Boss-Modell (Ordner Workspace.ZoneBosses).

## Datei
`src/client/controllers/BossAnimController.luau` (115 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
