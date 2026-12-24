---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: 
system: 
tags: [moc, content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Bosse_Uebersicht

TL;DR: 12 Bosse mit je 3 Phasen. In AssetRegistry stehen 13 Boss-Modelle (1 mehr als in BossConfig).

| Boss | Zone | HP | Cash | Erstsieg | Respawn s | Phasen | Hoechster Schaden | Modell |
|---|---|---|---|---|---|---|---|---|
| [[Boss_RustKraken]] (Tiefen-Krake) | [[Zone_Harbor]] | 9000 | 500 | 2000 | 120 | 3 | 22 | ja |
| [[Boss_ClockworkSphinx]] (Uhrwerk-Sphinx) | [[Zone_GearDesert]] | 18000 | 900 | 4000 | 150 | 3 | 24 | ja |
| [[Boss_BogMother]] (Moor-Mutter) | [[Zone_AcidSwamp]] | 30000 | 1800 | 8000 | 180 | 3 | 26 | ja |
| [[Boss_FrostForeman]] (Frost-Vorarbeiter) | [[Zone_IceFactory]] | 48000 | 3200 | 14000 | 200 | 3 | 26 | ja |
| [[Boss_MagmaSmith]] (Magma-Schmied) | [[Zone_LavaForge]] | 75000 | 5200 | 22000 | 220 | 3 | 28 | ja |
| [[Boss_StormAdmiral]] (Sturm-Admiral) | [[Zone_SkyArchipelago]] | 115000 | 8000 | 35000 | 240 | 3 | 28 | ja |
| [[Boss_LeviathanBell]] (Glocken-Leviathan) | [[Zone_AbyssWreck]] | 180000 | 12000 | 55000 | 260 | 3 | 28 | ja |
| [[Boss_GridWarden]] (Netz-Waechter) | [[Zone_NeonRuins]] | 280000 | 18000 | 80000 | 280 | 3 | 28 | ja |
| [[Boss_CoreSovereign]] (Kern-Herrscher) | [[Zone_ReactorCore]] | 600000 | 40000 | 200000 | 420 | 3 | 30 | ja |
| [[Boss_SkyWhale]] (Himmels-Wal) | `Zone_World` | 900000 | 25000 | 120000 | 1200 | 3 | 30 | ja |
| [[Boss_GoldColossus]] (Goldener Koloss) | `Zone_World` | 150000 | 15000 | 90000 | 900 | 3 | 28 | ja |
| [[Boss_SlagHeart]] (Schlacken-Herz) | `Zone_World` | 70000 | 6000 | 28000 | 300 | 3 | 26 | ja |

## Befund
Boss-Modelle in `AssetRegistry`, die in `BossConfig` nicht vorkommen: `Boss_Hafenkrabbe` (Stufe C, aus beiden Dateien gelesen).

## Siehe auch
[[Content_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[BossService]], [[BossPhaseConfig]]
