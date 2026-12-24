---
type: konfig
status: aktuell
beweisstufe: C
bereich: konfig
tags: [konfig, schalter]
aliases: [Feature-Flags, Schalter]
quelle: src/shared/config/FeatureFlags.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Schalter Atlas

TL;DR: 19 Feature-Schalter in `FeatureFlags.luau`, davon 9 aus und 10 an. Aus heisst: das System ist in der Auslieferung abgeschaltet (Kommentar der Datei: Systeme, die die Kernschleife stoeren, sind abgeschaltet). Wer ein System in der Notiz findet, muss hier pruefen, ob es ueberhaupt laeuft.

| Schalter | Wert | Zeile | Benutzt in | Kommentar im Code |
|---|---|---|---|---|
| `SERVER_BOUNTY` | false | 6 | [[ServerBountyService]] |  |
| `TITAN_MUTATORS` | false | 7 | [[TitanSpawnerService]] |  |
| `ACID_RISE` | false | 8 | [[TitanSpawnerService]], [[WorldBuilderService]] |  |
| `GADGETS` | false | 9 | [[GadgetService]] |  |
| `WORLD_EVENTS` | false | 10 | [[WorldEventService]] |  |
| `TRADE` | false | 11 | [[TradeService]] |  |
| `SEASON_PASS` | false | 12 | [[SeasonPassService]], [[StyleWindow]] |  |
| `DOCK_DEFENSE` | false | 13 | [[CoreCarrierService]], [[DockDefenseService]], [[DockService]] |  |
| `NEW_HUD` | true | 15 | [[BossCinematicController]], [[CutterController]], [[DockTrophyService]], [[FeedbackController]], [[MainHud]], [[TutorialController]], [[UpgradeService]] | neues, aufgeraeumtes Start-HUD; false = altes HUD |
| `NEW_ISLAND` | true | 17 | [[BossService]], [[CarryService]], [[DockMarkerController]], [[DockService]], [[DockVisualProgressionService]], [[EnemyService]], [[FoundryService]], [[IslandBuilder]] und 8 weitere | O76 P3: runde Insel statt der alten Grube |
| `NEW_TITAN` | true | 19 | [[TitanSpawnerService]] | neuer MK-Titan aus eigenen Meshes; false = altes Aussehen |
| `NEW_CUT` | true | 21 | [[CarryService]], [[CutFeelController]], [[CutterController]], [[CutterVfxController]], [[DockService]], [[ExoCutterVisualService]], [[FeedbackController]], [[MainHud]] und 3 weitere | O76 Paket C: neues Schneide-Gefuehl (ein Effekt statt fuenf, neues Werkzeug) |
| `CUT_V2` | true | 23 | [[CutFeelV2]], [[CutterController]], [[SalvageService]], [[TitanConfig]] | Paket 4: Schwachpunkte, Server-Hitze, Kombo, Krit, Beuteflug; false = wie vorher |
| `SCRAP_OUTFIT` | true | 24 | [[ScrapOutfitService]] |  |
| `NEW_UI_KIT` | true | 25 | [[UiTheme]] |  |
| `LOCK_LANDSCAPE` | true | 27 | [[Client_Init]] | Handy immer quer: HUD und Fenster sind fuer Querformat gebaut; false = drehen erlaubt |
| `UI_BILDER` | true | 30 | [[UiKit]] | Phase E: Knoepfe, Rahmen, Karten, Balken und Symbole aus Bildern (UiKit). false = die gezeichneten wie bisher. Fehlt ein Bild, laeuft die gezeichnete  |
| `ENEMY_MODELS` | true | 32 | [[EnemyService]] | Etappe C: Gegner aus Blender-Modellen (ReplicatedStorage.Assets.BB_<Id>); false = alte Klotz-Form |
| `ENEMY_ANIMATIONS` | false | 34 | [[EnemyAnimController]], [[EnemyAnimRig]], [[EnemyService]] | Gegner-Animationen aus den Modell-Clips (config/EnemyClips): Motor6D-Kette am Server, Abspielen am Client. Aus bei Auslieferung, bis die Handy-Kosten  |

## Weitere Schalter
- Barrierefreiheit und Spieler-Einstellungen: [[SettingsConfig]] (`LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers`), siehe [[Gesetz_07_Laufzeit_und_Sicherheit]].
- Ein Test verlangt `ENEMY_ANIMATIONS = false` (Test 38, [[Fallstricke]]).
- Aufgabe fuer spaeter: Ob die abgeschalteten Systeme wieder angehen sollen, entscheidet der Nutzer (Welle 5, Entscheidungen).

Siehe auch: [[FeatureFlags]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]]
