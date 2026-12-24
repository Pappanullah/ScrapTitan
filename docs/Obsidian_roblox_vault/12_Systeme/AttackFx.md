---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/AttackFx.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AttackFx

TL;DR: Gemeinsame Angriffs-Effekte fuer Gegner: echtes Geschoss im Wurfbogen und Einschlag (Ring, Funken, Staub). Physik statt Tween (laeuft bei jedem Spieler fluessig); alles wird per Debris aufgeraeumt, hoechstens 24 gleichzeitig.

## Datei
`src/server/services/AttackFx.luau` (179 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[EnemyService]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
