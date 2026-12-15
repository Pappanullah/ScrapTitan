# Löschliste (Phase 3) – Stand 14.12.2026

## Ausgeführt (Freigabe vom Nutzer: „Ja, lösche alles“)
| Was | Stand |
|---|---|
| Paket 1, 2, 3, 5 | gelöscht, Prüfungen grün |
| Sabotage, Blitzangebot, Auktion, Overload-Phase, Kern-Alarm mit Krabblern | gelöscht |
| Kisten-Glücksspiel | gelöscht (Entscheidung des Nutzers: „entscheide du“, Empfehlung Löschen). Gratis-Drehungen aus Saison-Pass und Versorgungskiste zahlen jetzt Bargeld; Speicherfeld `freeSpins` bleibt |
| Paket 4, Schritt 1: Schienenkanone, Server-Overdrive, Basar-Stationen, Schnellreise | gelöscht |
| Paket 4, Schritt 2: alte Zonen und Wrack-Missionen | gelöscht |
| Paket 4, Rest: alte Arena in `WorldBuilderService`, `BazaarHubAnimator` (noch 4.911 geparkte Teile) | **offen**, braucht Umbau |
| `ServerBountyService` | **bleibt** – Fehler in der Liste unten: er zahlt noch Spielgeld aus |

Beim Löschen mit geändert: Im Kampftest (`AdminTestService`) und in Prüfung 15 sind die Teile weg,
die nur entfernte Funktionen geprüft haben (Overload, Schnellreise, Overdrive, alte Zonen samt Lava).

## Ursprüngliche Liste (vor dem Löschen) Entfernt wird nur über Git, Paket für Paket, danach alle Prüfungen und
ein Spielstart. Alles lässt sich zurückholen (Markierung `vor-andere-liga`).
Nicht auf der Liste: Spielstände, Speicher-Felder, Lizenzdateien, deine ungesicherten Änderungen.
Hochgeladene Modelle auf Roblox bleiben dort.

## Paket 1: Kleiner Alt-Ballast (sicher)
| Was | Beleg | Dazu nötig |
|---|---|---|
| 3 tote Funkleitungen: `PlaceCoreOnSocket`, `PickupScrap` (mit Empfänger in `CarryService`), `TrophyShowcaseSync` | Suche in src, tests, tools: kein Sender bzw. kein Empfänger | – |
| Schalter `RAID_CARD` | nur in seiner Definition | – |
| 5 Fremdpakete (TopbarPlus, Cmdr, Trove, Signal, Zone) | kein Zugriff auf `Packages` in src | `wally.toml`, `wally.lock`, `default.project.json`, Schritt in `ci.yml` |
| `GEMINI.md` (54 Zeilen) | alte Zweitregeln, widersprechen dem Code (ProfileStore) | – |
| `.agents/` | gleich wie `.claude/rules` | eine Zeile in `CLAUDE.md` zeigt dann auf `.claude/rules` |
| `tools/run_claude_dispatch.ps1` | verlangt eine Datei, die es nicht gibt | – |
| `assets/blender/generate_scrap_titan_assets.py`, `export_all.bat` | alter Export für 8 Modelle (heute 191), könnte neue überschreiben; nur gegenseitig benutzt | – |
| `assets/blender/__pycache__/` | Zwischenspeicher von Python | Eintrag in `.gitignore` |

## Paket 2: Alte Fenster, die nie mehr erscheinen (ca. 2.900 Zeilen)
Acht Dateien beginnen mit „wenn neues HUD: nimm das neue Fenster und hör auf“. Der Schalter ist fest an,
alles darunter läuft nie: `QuestAndCodesModal`, `SkillTreeModal`, `CustomizationModal`, `ShopModal`,
`SettingsModal`, `DailyRewardModal`, `IndexModal`, `DroneFusionModal`.
Beleg: Code gelesen (Zeile mit `FeatureFlags.NEW_HUD` und `return`).
Dazu nötig: die Prüfung „Ruhige Bilder vorhanden“ (`tests/run_all.luau`, Zeile 1443) auf das neue Fenster
`SettingsWindow` zeigen lassen (dort ist der Schalter vorhanden). Die Prüfung bleibt gleich streng.

## Paket 3: 27 ungenutzte 3D-Modelle (3 MB, weniger Nachladen beim Start)
AbyssalMutationVat, AbyssalTitanRibArch, AbyssalVoidEmitter, ArenaFloodlightGantry, BlackMarketBooth,
CarbonAlloyChassisRack, ColossusBossWeakpointCore, DockCraneBoom, DockPrestigeTrophyPedestal,
FastTravelTeleporterPad, MarketNpcBot, MilestoneFiftyArch, MoltenFoundryCrucible, PbrMaterialFoundry,
PhaseTwoEnrageCore, PlayerDockPlatform, RaidMvpTrophyHolo, ReactorPlasmaTurbine, RustCanyonMechHand,
ScrapTitanOverlordBanner, SolarEclipseDish, SolarFlarePylon, TitanAbyssalPauldron, TitanRebuildBayGantry,
TitanSalvageCraneHook, TitanSolarCoreReactor, ZonePortalArchway.
Beleg: Name kommt in src und tests nur in der Modell-Liste vor; im laufenden Spiel liegt keines davon
in der Welt oder im Lager.

## Paket 4: Die alte Welt (groß, in kleinen Schritten)
Beim Start jedes Servers wird die alte Arena gebaut und sofort ins Lager geschoben: **5.589 Teile**,
30 Knöpfe, die kein Spieler erreicht (im laufenden Spiel gezählt).
Nur dort erreichbar: `PitRailgunService`, `ServerOverdriveService`, `ServerBountyService`,
`NpcHubService`, `ZoneFastTravelService`, `WorldZonesService`, `ZoneGameplayService`,
große Teile von `BazaarHubAnimator` und `WorldBuilderService` (zusammen grob 8.000 Zeilen, geschätzt).
Vorsicht: verflochten mit Boss-Rush, Prüfdienst und Tests. Die Docks (`Dock_1`–`Dock_12`) bleiben.
Gewinn: schnellerer Serverstart, weniger Speicher.

## Paket 5: Alte Prüfbilder (50 MB, 307 Dateien)
Nur die Bilder und Videos in `docs/o76` und `docs/o77`; die Texte bleiben.
Hinweis: Der Projektordner wird kleiner, die Git-Geschichte nicht.

## Frage A: Abgeschaltete Funktionen (für Spieler unsichtbar)
Meine Empfehlung:
- **Löschen:** Sabotage (ärgert Kinder), Kisten-Glücksspiel (Roblox-Regeln), Blitzangebot (Kaufdruck),
  Auktion (Betrugsgefahr), Overload-Phase, Kern-Alarm mit Krabblern.
- **Behalten für Phase 8:** Tauschen, Saison-Pass, Gadgets, Welt-Ereignisse, Dock-Verteidigung.

## Später prüfen (noch kein Beleg)
Versteckte alte Anzeigen in `MainHud` (ca. 2.000 Zeilen), Minikarte, Aktions-Meldungen,
alter Schneide-Effekt (ca. 450 Zeilen).
