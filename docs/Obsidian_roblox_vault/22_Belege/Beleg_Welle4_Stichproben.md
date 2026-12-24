---
type: beleg
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 4]
quelle: Lune-Ladeskript und Zeilenabgleich gegen src/shared/config am 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 4

TL;DR: Die Inhalts-Notizen entstanden nicht aus Lese-Berichten, sondern aus den im Lune-Skript geladenen Konfig-Modulen. 1192 Wert-Zeilen mit Zeilennummer wurden gegen die Quelle geprueft: 1169 exakt, 23 nur wegen ASCII-Umschrift von Umlauten oder weil eine Liste in der Folgezeile beginnt. Ein weiterer Lese-Agent-Fehler gefunden (AchievementConfig).

## Methode
- Ein Lune-Skript laedt die Konfig-Module mit nachgebauten Roblox-Typen (`Color3`, `Vector3`) und schreibt die echten Tabellen als JSON. Daraus erzeugt ein zweites Skript die Notizen. Das ist Stufe C (Testskript), nicht Stufe B (im Spiel gesehen).
- Zeilennummern: je Feld wird innerhalb des Eintrags die erste Zeile mit `feld =` gesucht. Mein erster Lauf nahm drei Zeilen Rand mit und zeigte dadurch bei Welt-Ereignissen und Ausruestung die Zeile des Vorgaengers. Gefunden durch den Gegenabgleich, behoben, neu erzeugt.
- Felder, die als Funktionsaufruf definiert sind (z. B. `pet(...)`, 318 Felder), haben keine Zeilennummer.

## Fehler dieser Welle
- Lese-Agent meldete `AchievementConfig.LIST` mit 8 Erfolgen. Im geladenen Modul sind es 253 (Konfig-Notiz korrigiert).
- Erste Fassung erzeugte 253 Einzel-Notizen fuer Erfolge. Das ist Rauschen, deshalb eine Tabelle in [[Erfolge_Uebersicht]].

## Befunde (Stufe C)
- `EconomyConfig.ZONE_PROFILES` nennt sechs andere Zonen als `WorldConfig` (zehn Zonen), nur `ReactorCore` ist gemeinsam: [[Zonen_Uebersicht]].
- Nur 5 von 40 Gegnern haben ein Blender-Modell in `AssetRegistry`: [[Gegner_Uebersicht]].
- `AssetRegistry` kennt 13 Boss-Modelle, `BossConfig` 12 Bosse: [[Bosse_Uebersicht]].

## Grenzen
- Nicht erfasst: Werkzeug-Stufen (`ToolTiers`, lokale Tabelle), `Monetization`, `DailyRewardConfig`, `GoldScrews`, `BoostConfig`, `Unlocks`.
- Wie die Werte im Kampf wirken (Stufe B), ist nicht gemessen. Einheiten sind aus Namen abgeleitet und so beschriftet.

Siehe auch: [[Content_Uebersicht]], [[Konfig_Uebersicht]], [[Beleg_Welle3_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
