---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Sounds.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Sounds

TL;DR: Zuordnung von Sound-Schluesseln zu Sound-IDs mit Lautstaerke, Tonhoehe und Streuung; IDs ueber AsphaltAudioAssets.

## Datei
`src/shared/config/Sounds.luau`, 161 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: SLOTS, Typ SoundKey mit 19 Schluesseln

## Abschnitte (Zahl der erkannten Skalare)
- `CUT_TICK`: 4
- `SCRAP_PICKUP`: 4
- `UPGRADE_BUY`: 4
- `CORE_ALARM_FOGHORN`: 4
- `DOCK_STEAL_SIREN`: 4
- `MAGNET_SNATCH`: 4
- `ANOMALY_HIT`: 4
- `MYTHIC_DROP`: 4
- `JETPACK_BOOST`: 4
- `TITAN_IMPACT`: 4
- `ZIPLINE_WHOOSH`: 4
- `JUMP_PAD_BOUNCE`: 4
- `ABYSSAL_WHISPER`: 4
- `CRIT_HIT`: 4
- `REACTOR_PULSE`: 4
- `CRAWLER_DESTROY`: 4
- `UI_CLICK`: 4
- `PART_DETACH`: 3
- `CASH_SELL`: 3

## Werte (Zahlen, Schalter, Farben; erste 58 von 58 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `CUT_TICK.volume` | `0.3` | 40 | - |  |
| `CUT_TICK.pitch` | `1.1` | 41 | - |  |
| `CUT_TICK.jitter` | `0.12` | 42 | - |  |
| `CUT_TICK.maxSeconds` | `0.35` | 43 | s (aus Namen) |  |
| `PART_DETACH.volume` | `0.6` | 50 | - |  |
| `PART_DETACH.pitch` | `1.05` | 51 | - |  |
| `PART_DETACH.jitter` | `0.08` | 52 | - |  |
| `SCRAP_PICKUP.volume` | `0.45` | 56 | - |  |
| `SCRAP_PICKUP.pitch` | `1.3` | 57 | - |  |
| `SCRAP_PICKUP.jitter` | `0.1` | 58 | - |  |
| `CASH_SELL.volume` | `0.6` | 65 | - |  |
| `CASH_SELL.pitch` | `1.05` | 66 | - |  |
| `CASH_SELL.jitter` | `0.05` | 67 | - |  |
| `UPGRADE_BUY.volume` | `0.45` | 71 | - |  |
| `UPGRADE_BUY.pitch` | `1.25` | 72 | - |  |
| `UPGRADE_BUY.jitter` | `0.04` | 73 | - |  |
| `CORE_ALARM_FOGHORN.volume` | `0.75` | 77 | - |  |
| `CORE_ALARM_FOGHORN.pitch` | `0.55` | 78 | - |  |
| `CORE_ALARM_FOGHORN.jitter` | `0.02` | 79 | - |  |
| `DOCK_STEAL_SIREN.volume` | `0.75` | 83 | - |  |
| `DOCK_STEAL_SIREN.pitch` | `0.8` | 84 | - |  |
| `DOCK_STEAL_SIREN.jitter` | `0.03` | 85 | - |  |
| `MAGNET_SNATCH.volume` | `0.6` | 89 | - |  |
| `MAGNET_SNATCH.pitch` | `1.35` | 90 | - |  |
| `MAGNET_SNATCH.jitter` | `0.06` | 91 | - |  |
| `ANOMALY_HIT.volume` | `0.7` | 95 | - |  |
| `ANOMALY_HIT.pitch` | `0.75` | 96 | - |  |
| `ANOMALY_HIT.jitter` | `0.05` | 97 | - |  |
| `MYTHIC_DROP.volume` | `0.75` | 101 | - |  |
| `MYTHIC_DROP.pitch` | `1.0` | 102 | - |  |
| `MYTHIC_DROP.jitter` | `0.02` | 103 | - |  |
| `JETPACK_BOOST.volume` | `0.45` | 107 | - |  |
| `JETPACK_BOOST.pitch` | `1.1` | 108 | - |  |
| `JETPACK_BOOST.jitter` | `0.08` | 109 | - |  |
| `TITAN_IMPACT.volume` | `0.85` | 113 | - |  |
| `TITAN_IMPACT.pitch` | `0.6` | 114 | - |  |
| `TITAN_IMPACT.jitter` | `0.03` | 115 | - |  |
| `ZIPLINE_WHOOSH.volume` | `0.5` | 119 | - |  |
| `ZIPLINE_WHOOSH.pitch` | `1.3` | 120 | - |  |
| `ZIPLINE_WHOOSH.jitter` | `0.05` | 121 | - |  |
| `JUMP_PAD_BOUNCE.volume` | `0.5` | 125 | - |  |
| `JUMP_PAD_BOUNCE.pitch` | `1.6` | 126 | - |  |
| `JUMP_PAD_BOUNCE.jitter` | `0.06` | 127 | - |  |
| `ABYSSAL_WHISPER.volume` | `0.25` | 131 | - |  |
| `ABYSSAL_WHISPER.pitch` | `0.4` | 132 | - |  |
| `ABYSSAL_WHISPER.jitter` | `0.04` | 133 | - |  |
| `CRIT_HIT.volume` | `0.4` | 137 | - |  |
| `CRIT_HIT.pitch` | `1.95` | 138 | - |  |
| `CRIT_HIT.jitter` | `0.06` | 139 | - |  |
| `REACTOR_PULSE.volume` | `0.65` | 143 | - |  |
| `REACTOR_PULSE.pitch` | `0.7` | 144 | - |  |
| `REACTOR_PULSE.jitter` | `0.03` | 145 | - |  |
| `CRAWLER_DESTROY.volume` | `0.5` | 149 | - |  |
| `CRAWLER_DESTROY.pitch` | `1.75` | 150 | - |  |
| `CRAWLER_DESTROY.jitter` | `0.05` | 151 | - |  |
| `UI_CLICK.volume` | `0.25` | 155 | - |  |
| `UI_CLICK.pitch` | `1.9` | 156 | - |  |
| `UI_CLICK.jitter` | `0.04` | 157 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 16.

## Liest selbst
- [[AsphaltAudioAssets]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
