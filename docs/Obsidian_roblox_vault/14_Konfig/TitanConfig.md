---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/TitanConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanConfig

TL;DR: Titan-Daten: Klassen mit Werten, Bruchgruppen, Kern, Schnitt-Reichweite und Dock-Winkel.

## Datei
`src/shared/config/TitanConfig.luau`, 804 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: TITAN_CLASSES mit 5 Klassen, CORE_CONFIG, CUT_V2

## Werte (Zahlen, Schalter, Farben; erste 92 von 92 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MAX_CUT_REACH` | `18` | 60 | - | Overhaul 1: 350x350 3-Ebenen-Welt |
| `CUT_COOLDOWN` | `0.35` | 61 | s (aus Namen) |  |
| `WEAKSPOT_MULT` | `2` | 65 | Faktor oder Anteil? (aus Namen) | Paket 4 (FeatureFlags.CUT_V2): der Server rechnet damit, der Client zeigt es nur an |
| `SPOT_WEAK_HITS` | `2` | 66 | - | nach so vielen Volltreffern wandert der Punkt |
| `SPOT_MAX_HITS` | `6` | 67 | - | spaetestens nach so vielen Treffern |
| `SPOT_GRACE` | `0.35` | 68 | - | alter Punkt zaehlt noch kurz (Laufzeit im Netz) |
| `HEAT_PER_HIT` | `9` | 69 | - |  |
| `HEAT_COOL_PER_SEC` | `14` | 70 | s (aus Namen) |  |
| `GOLD_MIN` | `60` | 71 | - |  |
| `GOLD_MAX` | `85` | 72 | - |  |
| `GOLD_MULT` | `1.3` | 73 | Faktor oder Anteil? (aus Namen) |  |
| `JAM_SECONDS` | `1.5` | 74 | s (aus Namen) |  |
| `HEAT_AFTER_JAM` | `30` | 75 | - |  |
| `COMBO_MAX` | `25` | 76 | - |  |
| `COMBO_WINDOW` | `4` | 77 | s (aus Namen) |  |
| `COMBO_DAMAGE_STEP` | `0.01` | 78 | HP (aus Namen) |  |
| `CRIT_CHANCE` | `0.1` | 79 | Faktor oder Anteil? (aus Namen) |  |
| `CRIT_MULT` | `2` | 80 | Faktor oder Anteil? (aus Namen) |  |
| `CORE_EXPOSE_RATIO` | `0.70` | 86 | - |  |
| `MAX_TITAN_LIFETIME` | `240` | 87 | s (aus Namen) |  |
| `COLLAPSE_WARNING_SECONDS` | `20` | 88 | s (aus Namen) |  |
| `COLLAPSE_RESPAWN_DELAY` | `12` | 89 | s (aus Namen) |  |
| `PIT_CENTER` | `Vector3.new(0, 1.8, 0)` | 90 | - |  |
| `PIT_RADIUS` | `105` | 91 | Studs (aus Namen) |  |
| `DOCK_RADIUS` | `136` | 92 | Studs (aus Namen) |  |
| `DOCK_HEIGHT` | `18` | 93 | Studs (aus Namen) |  |
| `DOCK_COUNT` | `12` | 94 | - |  |
| `ISLAND_TOP` | `0.75` | 96 | - | O76 P3: neue Schrottinsel (FeatureFlags.NEW_ISLAND) |
| `ISLAND_RADIUS` | `165` | 97 | Studs (aus Namen) |  |
| `ISLAND_SPAWN` | `Vector3.new(0, 0.75, 100)` | 98 | - |  |
| `ISLAND_DOCK_RADIUS` | `146` | 99 | Studs (aus Namen) |  |
| `ISLAND_DOCK_HEIGHT` | `1` | 100 | Studs (aus Namen) |  |
| `SOCKET_COUNT` | `3` | 101 | - |  |
| `HUB_HEIGHT` | `30` | 102 | Studs (aus Namen) |  |
| `HUB_Z` | `-172` | 103 | - |  |
| `ACID_MIN_Y` | `-0.6` | 106 | - | Dynamisch steigender Saeure-Pegel |
| `ACID_MAX_Y` | `10.5` | 107 | - |  |
| `ACID_RISE_SPEED` | `0.55` | 108 | - |  |
| `ACID_DAMAGE_PER_TICK` | `12` | 109 | HP (aus Namen) |  |
| `ZIPLINE_DURATION` | `2.2` | 112 | s (aus Namen) | Ziplines & Jump Pads |
| `JUMP_PAD_POWER` | `68` | 113 | - |  |
| `MAGNET_SNATCH_COOLDOWN` | `12` | 116 | s (aus Namen) | Phase 2b: Chaos, Klau & Horror-Light |
| `MAGNET_SNATCH_REACH` | `22` | 117 | - |  |
| `SNATCH_IMMUNITY_DURATION` | `2.0` | 118 | s (aus Namen) |  |
| `CORE_CARRY_SLOW_MULTIPLIER` | `0.75` | 119 | Faktor oder Anteil? (aus Namen) |  |
| `DOCK_KO_SHIELD_OUTAGE` | `20` | 120 | - |  |
| `DOCK_OVERCHARGE_MULTIPLIER` | `2` | 121 | Faktor oder Anteil? (aus Namen) |  |
| `ANOMALY_PATROL_RADIUS` | `32` | 122 | Studs (aus Namen) |  |
| `ANOMALY_CONE_RANGE` | `36` | 123 | Studs (aus Namen) |  |
| `ANOMALY_CONE_HALF_ANGLE_DEG` | `22` | 124 | - |  |
| `ANOMALY_EXPOSURE_LIMIT` | `1.5` | 125 | - |  |
| `ENDGAME_MIN_TIER` | `4` | 128 | - | Overhaul 41: Tier 4-5 Endgame Core-Expose-Bonus |
| `ENDGAME_WEAKPOINT_CORE_BONUS_STEP` | `0.15` | 129 | - |  |
| `ENDGAME_WEAKPOINT_CORE_BONUS_CAP` | `0.45` | 130 | - |  |
| `MK1_RostKrake.tier` | `1` | 693 | - |  |
| `MK1_RostKrake.spawnWeight` | `52` | 696 | - |  |
| `MK1_RostKrake.cashMultiplier` | `1.0` | 697 | Faktor oder Anteil? (aus Namen) |  |
| `MK1_RostKrake.instantHorrorAlarm` | `false` | 698 | - |  |
| `MK1_RostKrake.accentColor` | `Color3.fromRGB(212, 155, 75)` | 700 | - |  |
| `MK1_RostKrake.frameColor` | `Color3.fromRGB(62, 66, 74)` | 701 | - |  |
| `MK1_RostKrake.coreOffset` | `Vector3.new(0, 8.6, 9.1)` | 704 | Studs (aus Namen) |  |
| `MK2_UhrwerkEngel.tier` | `2` | 708 | - |  |
| `MK2_UhrwerkEngel.spawnWeight` | `24` | 711 | - |  |
| `MK2_UhrwerkEngel.cashMultiplier` | `1.5` | 712 | Faktor oder Anteil? (aus Namen) |  |
| `MK2_UhrwerkEngel.instantHorrorAlarm` | `false` | 713 | - |  |
| `MK2_UhrwerkEngel.accentColor` | `Color3.fromRGB(70, 165, 255)` | 715 | - |  |
| `MK2_UhrwerkEngel.frameColor` | `Color3.fromRGB(56, 74, 108)` | 716 | - |  |
| `MK3_AbyssalColossus.tier` | `3` | 721 | - |  |
| `MK3_AbyssalColossus.spawnWeight` | `13` | 724 | - |  |
| `MK3_AbyssalColossus.cashMultiplier` | `2.5` | 725 | Faktor oder Anteil? (aus Namen) |  |
| `MK3_AbyssalColossus.instantHorrorAlarm` | `true` | 726 | - |  |
| `MK3_AbyssalColossus.accentColor` | `Color3.fromRGB(92, 214, 64)` | 728 | - |  |
| `MK3_AbyssalColossus.frameColor` | `Color3.fromRGB(28, 52, 34)` | 729 | - |  |
| `MK4_AbyssalJuggernaut.tier` | `4` | 734 | - |  |
| `MK4_AbyssalJuggernaut.spawnWeight` | `7` | 737 | - |  |
| `MK4_AbyssalJuggernaut.cashMultiplier` | `3.5` | 738 | Faktor oder Anteil? (aus Namen) |  |
| `MK4_AbyssalJuggernaut.instantHorrorAlarm` | `true` | 739 | - |  |
| `MK4_AbyssalJuggernaut.accentColor` | `Color3.fromRGB(195, 75, 255)` | 741 | - |  |
| `MK4_AbyssalJuggernaut.frameColor` | `Color3.fromRGB(34, 24, 48)` | 742 | - |  |
| `MK5_SolarBehemoth.tier` | `5` | 747 | - |  |
| `MK5_SolarBehemoth.spawnWeight` | `4` | 750 | - |  |
| `MK5_SolarBehemoth.cashMultiplier` | `5.0` | 751 | Faktor oder Anteil? (aus Namen) |  |
| `MK5_SolarBehemoth.instantHorrorAlarm` | `true` | 752 | - |  |
| `MK5_SolarBehemoth.accentColor` | `Color3.fromRGB(255, 206, 78)` | 754 | - |  |
| `MK5_SolarBehemoth.frameColor` | `Color3.fromRGB(58, 44, 22)` | 755 | - |  |
| `name` | `"Titan Core"` | 790 | - |  |
| `offset` | `Vector3.new(0, 9.5, 0)` | 791 | Studs (aus Namen) |  |
| `size` | `Vector3.new(4, 4, 4)` | 792 | Studs (aus Namen) |  |
| `maxHp` | `100` | 793 | HP (aus Namen) |  |
| `value` | `250` | 794 | - |  |
| `weight` | `18` | 795 | - |  |
| `passiveCashPerSec` | `8` | 796 | s (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 115.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
