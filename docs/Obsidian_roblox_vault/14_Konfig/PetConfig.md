---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/PetConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# PetConfig

TL;DR: Begleiter mit Stat, Preis und Material.

## Datei
`src/shared/config/PetConfig.luau`, 199 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: LIST mit 8 Begleitern, MAX_LEVEL 10

## Werte (Zahlen, Schalter, Farben; erste 1 von 1 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MAX_LEVEL` | `10` | 23 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Genutzt von
- [[AchievementConfig]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
