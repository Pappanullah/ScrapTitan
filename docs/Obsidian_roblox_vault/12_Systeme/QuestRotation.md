---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/QuestRotation.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# QuestRotation

TL;DR: Tagesaufgaben und Wochenziel erneuern. Die Merker liegen als eigene Schluessel in questProgress, damit alte Spielstaende ohne neues Schema weiterlaufen.

## Datei
`src/server/services/QuestRotation.luau` (33 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[PlayerDataService]]
- [[QuestService]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
