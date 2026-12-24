---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/AchievementConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AchievementConfig

TL;DR: Erfolgs-Definitionen mit Titel, Geld- und Skillpunkt-Belohnung sowie optionalem Stufen-Zaehler (counter, need). Hilfsfunktionen value(profile, counter) und get(id).

## Datei
`src/shared/config/AchievementConfig.luau`, 191 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Liste LIST mit 253 Erfolgen (Agent meldete 8, nachgezaehlt per geladenem Modul 253)

## Werte
Keine einfachen Zahlen oder Schalter erkannt (Datei enthaelt Funktionen oder verschachtelte Daten).

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 32.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Liest selbst
- [[BossConfig]]
- [[EnemyConfig]]
- [[GearConfig]]
- [[PetConfig]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
