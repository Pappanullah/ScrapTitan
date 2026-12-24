---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: 
system: 
tags: [moc, content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zonen_Uebersicht

TL;DR: 10 Zonen. Geld-Faktor steigt von 1 auf 3.5. Befund: EconomyConfig kennt andere Zonen-Namen als WorldConfig.

| Nr | Zone | Geld-Faktor | Titanen noetig | Schneid-Stufe | Std. bis dorthin | Boss | Gegner | Titanen |
|---|---|---|---|---|---|---|---|---|
| 1 | [[Zone_Harbor]] (Schrotthafen) | 1 | 0 | 1 | 0 | [[Boss_RustKraken]] | 4 | 1 |
| 2 | [[Zone_GearDesert]] (Zahnrad-Wueste) | 1.6 | 4 | 3 | 1 | [[Boss_ClockworkSphinx]] | 5 | 1 |
| 3 | [[Zone_AcidSwamp]] (Saeure-Suempfe) | 2.2 | 7 | 4 | 2.5 | [[Boss_BogMother]] | 5 | 2 |
| 4 | [[Zone_IceFactory]] (Eisfabrik) | 3 | 10 | 6 | 5 | [[Boss_FrostForeman]] | 4 | 1 |
| 5 | [[Zone_LavaForge]] (Lava-Schmiede) | 4.2 | 14 | 8 | 8 | [[Boss_MagmaSmith]] | 4 | 1 |
| 6 | [[Zone_SkyArchipelago]] (Himmelsschiff-Archipel) | 5.5 | 18 | 9 | 12 | [[Boss_StormAdmiral]] | 4 | 2 |
| 7 | [[Zone_AbyssWreck]] (Tiefsee-Wrackfeld) | 7.5 | 24 | 11 | 18 | [[Boss_LeviathanBell]] | 6 | 2 |
| 8 | [[Zone_NeonRuins]] (Neon-Stadt-Ruine) | 10 | 30 | 12 | 26 | [[Boss_GridWarden]] | 6 | 1 |
| 9 | [[Zone_ReactorCore]] (Reaktor-Kern) | 14 | 40 | 14 | 40 | [[Boss_CoreSovereign]] | 6 | 1 |
| 10 | [[Zone_SecretIsles]] (Geheiminseln) | 3.5 | 99 | 7 | 6 | `Boss_GoldWhale` | 4 | 1 |

## Befund: zwei Zonen-Listen
- `WorldConfig` hat 10 Zonen: AbyssWreck, AcidSwamp, GearDesert, Harbor, IceFactory, LavaForge, NeonRuins, ReactorCore, SecretIsles, SkyArchipelago.
- `EconomyConfig.ZONE_PROFILES` hat 6 Profile: AbyssalGraveyard, DeepPit, MoltenFoundry, ReactorCore, RustCanyon, SalvageCitadel.
- Gemeinsam: ReactorCore. Fuer 9 Zonen gibt es kein Wirtschafts-Profil (Stufe C, aus beiden Modulen gelesen). Wie das Spiel damit umgeht, steht in [[ExtractionRiskService]] und [[ZoneGameplayService]], nicht geprueft.

## Siehe auch
[[Content_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[EconomyConfig]], [[ZoneTravelService]]
