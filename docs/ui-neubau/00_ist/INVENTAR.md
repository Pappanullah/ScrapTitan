# UI-Inventur Ist-Zustand (19.12.2026, Beweisstufe D: aus dem Code gelesen)

Quelle: `src/client/ui/`, `src/client/ui/hud/`, `src/client/controllers/`. Zeilenzahlen aus `wc -l`.
**Noch nicht erledigt:** Vorher-Screenshots je Fenster (Studio, 1920x1080, 1920x477, Hochformat), Messwerte (Instanzen, fps, HUD-Anteil). Ohne die gibt es keinen Vergleich (Auftrag 2.2).

## A. Zentrale Bausteine
| Datei | Zeilen | Zweck |
|---|---|---|
| ui/UiTheme.luau | 1062 | Farben, Radien, Strokes, Knopf-/Panel-Fabriken, NavTile, Kit-Rahmen |
| ui/MainHud.luau | 6681 | altes Haupt-HUD (200-Register-Limit in init) |
| ui/hud/WindowKit.luau | 323 | Baukasten der neuen Fenster (O76) |
| ui/hud/ShopIcons.luau | 317 | gezeichnete Symbole aus Formen (Gear, Shop, Quests, Daily, Index, Style, Skills, Invite, Drone, More, GoldScrew, Skill-Icons) |
| ui/hud/StartHud.luau | 641 | Start-HUD: Geld, Rucksack, Zahnrad, Shop, Mehr, Schneide-Knopf |
| ui/Overhaul72Hud.luau | 325 | HUD-Teile ausserhalb MainHud.init |
| ui/ChipStack.luau | 74 | ordnet linke HUD-Chips |
| ui/ActionFeedHud.luau | 144 | Meldungs-Pillen (ActionFeed) |
| ui/ComboBannerHud.luau | 134 | Combo-Banner |
| ui/MinimapHud.luau | 324 | Minimap |
| ui/ContextOfferHud.luau | 391 | Kontext-Angebote, Duo-Chip |

## B. Fenster (neu, O76, `ui/hud/`)
| Fenster | Datei | Zeilen |
|---|---|---|
| Shop (4 Karten) | ShopWindow | 312 |
| Boosts-Seite | BoostPage | 176 |
| Aufgaben + Codes | QuestWindow | 269 |
| Sammelbuch/Index | IndexWindow | 245 |
| Faehigkeiten/Neustart | SkillWindow | 192 |
| Inselkarte | ZoneMapWindow | 185 |
| Dock-Stil | StyleWindow | 155 |
| Optionen | SettingsWindow | 149 |
| Drohnen | DroneWindow | 124 |
| Tagesgeschenk | DailyWindow | 124 |
| Starterpaket | StarterPackWindow | 117 |
| Naechstes Ziel | NextGoalPill | 134 |
| Dev-Konsole | DevConsoleWindow | 1183 |
Duenne Huellen (je 11 Zeilen): ShopModal, SkillTreeModal, SettingsModal, QuestAndCodesModal, DroneFusionModal, DailyRewardModal, CustomizationModal.

## C. Fenster/Modale (alt, `ui/`)
TradeModal 617, SeasonPassModal 491, IndexModal 175 (alte Fassung).

## D. Controller mit eigener Oberflaeche
| Datei | Zeilen | Zweck |
|---|---|---|
| CollectionController | 265 | Fenster Sammlung (Begleiter, Gegner-Buch, Erfolge) |
| GearController | 193 | Werkstatt, Taste H |
| ZoneMapController | 68 | Karte, Taste M |
| TutorialController | 603 | Tutorial |
| FtueGuideController | 468 | Anleitung erste Minuten |
| BossBarController | 126 | Boss-Lebensleiste |
| BossCinematicController | 600 | Boss-Intro |
| AnnounceBanner | 169 | grosse Ansagen (Gold) |
| PopupQueue | 47 | Meldungs-Warteschlange |
| PlaytimeGiftHud | 105 | Spielzeit-Geschenk |
| GoalArrows | 101 | Boden-Pfeile |
| DockMarkerController | 104 | Schild DEIN DOCK |
| SettingsController | 92 | wendet Optionen an |
| LanguageController | 132 | Englisch-Umschaltung |
| DevConsoleController | 91 | nur Besitzer |
| CutFeelController/V2, CutterController, DetachBurst | 591/899/586/162 | Schneide-Rueckmeldung, "AB!"-Zahlen |
| FeedbackController | 869 | Ton und Rueckmeldung |

## E. Aus dem Auftrag, im Code NICHT als eigenes Fenster gefunden (noch zu pruefen)
Glücksrad, Rangliste, Geschenk-Anfrage, Waffen/Saat-Listen der Vorlage, Offline-Verdienst, Update-Log, Admin-Panel (nur Dev-Konsole), Todes-/Sieg-/Ladebildschirm (Todes-Titel steht in MainHud), Bestaetigungs-Dialoge. Pruefung per Suche steht aus.

## F. Offene Messungen
Instanzen je Fenster, Texturgroesse, fps offen/zu, HUD-Flaechenanteil, Screenshots: **0 von allem erledigt**.
