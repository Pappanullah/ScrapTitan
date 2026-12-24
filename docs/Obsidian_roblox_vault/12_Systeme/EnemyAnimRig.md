---
type: system
status: aktuell
beweisstufe: D
bereich: shared
system: shared
tags: [system/shared]
aliases: []
quelle: src/shared/utils/EnemyAnimRig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EnemyAnimRig

TL;DR: Abspiel-Bausteine fuer Gegner-Animationen aus Claude-Design-Modellen (Daten: config/EnemyClips/<Id>). Server: attach() ersetzt die Schweissnaehte der Teile durch eine Motor6D-Kette (nur wenn FeatureFlags.ENEMY_ANIMATIONS an). Client: prepare() wandelt die Zahlenlisten in CFrames, pose() liefert den Transform eines...

## Datei
`src/shared/utils/EnemyAnimRig.luau` (150 Zeilen), Schicht: Shared-Hilfsmodul. Zweck-Quelle: Kopfkommentar der Datei.

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]]
