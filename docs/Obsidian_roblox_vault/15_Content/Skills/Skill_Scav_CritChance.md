---
type: content
status: aktuell
beweisstufe: C
bereich: skill
zone: 
system: SkillTreeService
tags: [content/skill]
aliases: []
quelle: src/shared/config/SkillTreeConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Skill_Scav_CritChance

TL;DR: Volltreffer (Pfad Scavenger, Stufe 2): kostet 1 Talent-Punkte. 20% Chance auf doppelten Krit-Schaden (2.0x).

## Werte (aus SkillTreeConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in SkillTreeConfig |
|---|---|---|---|
| `cost` | 1 | Cash (aus Namen) | 67 |
| `desc` | 20% Chance auf doppelten Krit-Schaden (2.0x). | - | 66 |
| `name` | Volltreffer | - | 65 |
| `path` | Scavenger | - | 63 |
| `prereq` | Scav_CutSpeed | - | 68 |
| `tier` | 2 | - | 64 |

Voraussetzung (prereq): [[Skill_Scav_CutSpeed]].

## Siehe auch
[[Content_Uebersicht]], [[Skills_Uebersicht]], [[SkillTreeConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[SkillTreeService]], [[SkillTreeModal]]
