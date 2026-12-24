---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EnemyConfig

TL;DR: Daten aller Gegnerarten (Aussehen, Verhalten, Schaden, Beute, Belohnung). Verhalten liegt im EnemyService.

## Datei
`src/shared/config/EnemyConfig.luau`, 1233 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Liste mit 40 Gegnern

## Werte (Zahlen, Schalter, Farben; erste 1 von 1 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MAX_DAMAGE` | `20` | 1221 | HP (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 240.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Genutzt von
- [[AchievementConfig]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
