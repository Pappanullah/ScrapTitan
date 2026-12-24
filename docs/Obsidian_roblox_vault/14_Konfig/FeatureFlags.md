---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/FeatureFlags.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# FeatureFlags

TL;DR: Schalter fuer Systeme und neue Features (true = an, false = aus). Nichts wird geloescht.

## Datei
`src/shared/config/FeatureFlags.luau`, 37 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Tabelle mit Schaltern

## Werte (Zahlen, Schalter, Farben; erste 19 von 19 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `FeatureFlags.SERVER_BOUNTY` | `false` | 6 | - |  |
| `FeatureFlags.TITAN_MUTATORS` | `false` | 7 | - |  |
| `FeatureFlags.ACID_RISE` | `false` | 8 | - |  |
| `FeatureFlags.GADGETS` | `false` | 9 | - |  |
| `FeatureFlags.WORLD_EVENTS` | `false` | 10 | - |  |
| `FeatureFlags.TRADE` | `false` | 11 | - |  |
| `FeatureFlags.SEASON_PASS` | `false` | 12 | - |  |
| `FeatureFlags.DOCK_DEFENSE` | `false` | 13 | - |  |
| `FeatureFlags.NEW_HUD` | `true` | 15 | - | neues, aufgeraeumtes Start-HUD; false = altes HUD |
| `FeatureFlags.NEW_ISLAND` | `true` | 17 | - | O76 P3: runde Insel statt der alten Grube |
| `FeatureFlags.NEW_TITAN` | `true` | 19 | - | neuer MK-Titan aus eigenen Meshes; false = altes Aussehen |
| `FeatureFlags.NEW_CUT` | `true` | 21 | - | O76 Paket C: neues Schneide-Gefuehl (ein Effekt statt fuenf, neues Werkzeug) |
| `FeatureFlags.CUT_V2` | `true` | 23 | - | Paket 4: Schwachpunkte, Server-Hitze, Kombo, Krit, Beuteflug; false = wie vorher |
| `FeatureFlags.SCRAP_OUTFIT` | `true` | 24 | - |  |
| `FeatureFlags.NEW_UI_KIT` | `true` | 25 | - |  |
| `FeatureFlags.LOCK_LANDSCAPE` | `true` | 27 | - | Handy immer quer: HUD und Fenster sind fuer Querformat gebaut; false = drehen erlaubt |
| `FeatureFlags.UI_BILDER` | `true` | 30 | - | Fehlt ein Bild, laeuft die gezeichnete Version weiter und die Konsole warnt einmal. |
| `FeatureFlags.ENEMY_MODELS` | `true` | 32 | - | Etappe C: Gegner aus Blender-Modellen (ReplicatedStorage.Assets.BB_<Id>); false = alte Klotz-Form |
| `FeatureFlags.ENEMY_ANIMATIONS` | `false` | 34 | - | Gegner-Animationen aus den Modell-Clips (config/EnemyClips): Motor6D-Kette am Server, Abspielen am Client. Aus bei Auslieferung, bis die Han |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Genutzt von
- [[UiKit]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
