---
type: beleg
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 3]
quelle: Skriptabgleich und grep gegen src/shared/config am 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 3

TL;DR: 874 Wert-Zeilen der Konfig-Notizen wurden maschinell gegen die Quelldatei und Zeilennummer geprueft: 866 stimmen woertlich, 8 unterscheiden sich nur durch ASCII-Umschrift von Umlauten. Ein Lese-Agent hat eine Zahl falsch gemeldet (`FbxAssetIds`), das habe ich korrigiert.

## Methode
- Skript liest je Konfig-Datei einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten (nur oberste Ebene und Tabellen, nicht Funktionsinhalte) und schreibt Schluessel, Wert und Zeile in die Notiz.
- Abgleich: fuer jede der 874 Zeilen wurde die genannte Zeilennummer in der Quelle gelesen und der Wert dort gesucht (Stufe C).
- Inhalts-Tabellen (`EnemyConfig`, `BossConfig`, `TitanConfig`, `MutationConfig`, `PetConfig`, `WorldConfig`, `GearConfig`, `AchievementConfig`, `SkillTreeConfig`, `RelicConfig`, `GadgetConfig`, `WorldEventConfig`) zeigen nur ihre Konstanten. Mein erster Lauf nummerierte verschachtelte Eintraege falsch (`[1]` mehrfach), deshalb werden diese Eintraege erst in Welle 4 ausgewertet.
- Zweck-Saetze: Lese-Agent (Bericht = Daten). Ich habe 14 Angaben gegen den Code geprueft.

## Gefundene Fehler
- Agent meldete `FbxAssetIds.IDS` mit 121 Eintraegen. Nachgezaehlt: 188 (deckt sich mit `FBX_COUNT=188` im Gate). Notiz zeigt 188.
- Mein erster Parser las Werte aus Schleifen und `if`-Bloecken (`SeasonPassConfig`: `t = 1`) und mehrzeilige Zahlenlisten gar nicht. Beides behoben, die Notiz sagt ausdruecklich, was nicht gelesen wird.

## Stichproben gegen den Code (alle richtig)
`EnemyConfig` 40 Gegner, `BossConfig` 12 Bosse und `MAX_DAMAGE` 30, `WorldConfig` 10 Zonen, `WorldEventConfig` 20 Ereignisse und Zeiten 90/210/270/60, `EconomyConfig` KO-Verlust 0,35 und Caps 6/18, `RelicConfig` 600 und 3, `SkillTreeConfig` Respec 750, `GoldScrews` 100/2000 und `{3,6,10}`, `OnboardingConfig` Bonus 150, `GearConfig`/`PetConfig` MAX_LEVEL 5/10, `CoopEventConfig` 5000/18000/45000, `DockSkinConfig` Preise 0 bis 15000 (5 Skins), `Monetization` 4 Gamepaesse, `ToolTiers` 5 Stufen, `AirshipPath` 165/62/100, `Upgrades` Stufenzahlen 16/7/16/8/16, `SCHEMA_VERSION` 6.
- Schalter: 19 Feature-Schalter gelesen; Nutzungsanzahl stichprobenhaft geprueft (`ENEMY_MODELS` 1 Datei, `NEW_HUD` 7 Dateien).

## Grenzen
- Einheiten in der Spalte "Einheit" sind Vermutungen aus dem Schluesselnamen und so beschriftet. Die Wirkung eines Werts im Spiel (Stufe B) ist nicht gemessen.
- Alte Notizen `04_Config_Balancing` liegen in `_archiv\2026-12-24\vault_ersetzt`.

Siehe auch: [[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Beleg_Welle2_Stichproben]], [[Beleg_Welle1_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
