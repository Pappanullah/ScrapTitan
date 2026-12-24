---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/SkillTreeConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SkillTreeConfig

TL;DR: Skillbaum mit drei Pfaden, Respec-Kosten und zehn Wiedergeburts-Stufen.

## Datei
`src/shared/config/SkillTreeConfig.luau`, 195 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: NODES mit 12 Knoten, REBIRTH_COSTS (10), RESPEC_COST

## Werte (Zahlen, Schalter, Farben; erste 2 von 2 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `RESPEC_COST` | `750` | 15 | Cash? (aus Namen) |  |
| `MAX_REBIRTH` | `10` | 16 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 57.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
