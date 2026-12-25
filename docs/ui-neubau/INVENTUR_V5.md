# INVENTUR_V5 (Phase A, 25.12.2026)

Zweck: alles auflisten, was im Spiel UI ist, bevor ein Pixel umgebaut wird. Nichts gebaut, `src/` unveraendert.
Methode: Skript ueber alle 250 `.luau` unter `src/` (Zaehlen von `Instance.new(...)`, `UiTheme`, `UiKit`/`WindowKit`, `ShopIcons.draw`, `Color3`, Nicht-ASCII-Zeichen), danach Dateien der groessten Treffer gelesen. Beweisstufe: **C** (Zaehlung per Skript) fuer alle Zahlen; Fensterlisten **D** (Datei gelesen, nicht im Spiel geoeffnet). Zaehlungen sind statische Treffer im Code: Fenster, die ueber `WindowKit`/`UiKit` Fabriken bauen, erzeugen zur Laufzeit viel mehr Knoten als hier stehen. Laufzeit-Knotenzahlen je Fenster sind **unbekannt** (Ort: Messung im Studio je Fenster, kommt in Phase E, Skill studio-pruefung).

## 1. Gesamtzahlen

| Messgroesse | Wert | Stufe |
|---|---|---|
| `.luau`-Dateien unter `src/` | 250 | C |
| davon mit UI-Instanzen | 74 (46 client, 28 server) | C |
| `ScreenGui` (statisch) | 21 (alle client) | C |
| Frames / ScrollingFrames (client, statisch) | 180 / 8 | C |
| TextLabel / TextButton / ImageLabel (client, statisch) | 132 / 25 / 8 | C |
| UIStroke / UICorner / UIGradient (client, statisch) | 92 / 154 / 13 | C |
| `BillboardGui` / `SurfaceGui` (gesamt) | 29 / 31 = 60 Stellen (client 8, server 52) | C |
| `LightInfluence = 0` bei Billboard/Surface | Luecken: **0** | C |
| `UiTheme`-Verweise (client) | 1161 | C |
| rohe `Color3.fromRGB/new` in client | 787 (davon MainHud 126, CombatVfxController 323 = VFX, kein UI) | C |
| gezeichnete Symbole (`ShopIcons.DRAW`) | 32 (23 haben ein Bild, 9 nur gezeichnet) | C |
| Aufrufe `ShopIcons.draw` | 20 in 14 Dateien | C |
| hochgeladene UI-Bilder (`AsphaltPbrAssets.UiImages`) | 474: Icons 255, Knoepfe 115, Karten 36, Rahmen 33, Leisten 21, Hintergruende 7, Logos 4, Balken 2, DockVorschau 1 | C (INVENTUR_BILDER.md vom 22.12.) |
| davon ohne Fund im Code | Icons 204 von 255, Karten 33 von 36, Leisten 19 von 21, Rahmen 23 von 33, Knoepfe 9 von 115 | C (INVENTUR_BILDER.md) |
| `FeatureFlags.UI_BILDER` | `true` | C |
| Nicht-ASCII in Code-Zeilen (ohne Kommentare) | `×` 159, `—` 150, `ä/ö/ü/ß` (Umlaute, 400+), `·` 106, `•` 28, `»` 2, `–` 3, `„ “` 6 | C |

Grenzfaelle Glyphen: **Keine Emojis, keine Symbolzeichen** (`⚙ ■ ◈ ✓ ⇄ ⚡ ★ ◆` kommen nicht vor). Typografische Zeichen `× — • · »` stehen in Texten (zum Beispiel `"VOLLTREFFER ×2.5!"`, `"MAGNETIC SURGE — LÄDT AUF!"`). Test 14 laesst sie durch; Gesetz 8 sagt "nur Buchstaben, Ziffern, normale Satzzeichen". Entscheidung fuer den Umbau: in sichtbaren Texten ersetzen durch `x`, `-`, `.` und ae/oe/ue nur dort, wo die Schrift keine Umlaute kann (Fredoka kann sie). Das ist Mangel M-0882.

Sprachmix (D): Knoepfe `MAP / GEAR / BOOK / SHOP [B] / MORE [N]` englisch, Fensterkoerper deutsch (`Tasche`, `Naechste Stufe`, `Tippe auf eine Insel.`), Banner teils englisch (`LEVEL UP!`, `Pass level`). Mangel M-0883.

## 2. Architektur der UI (wo ein Umbau wirkt)

| Schicht | Datei | Zeilen | Aufgabe |
|---|---|---|---|
| Farben/Masse | `ui/UiTheme.luau` | 1321 | `COLORS`, Fenster-Huelle (`createModalShell`), `addButtonJuice`, `computeResponsiveModalScale` |
| Bild-Kit | `ui/UiKit.luau` + `UiKitDaten.luau` | 686 + 483 | Knopf/Rahmen/Karte/Slot/Balken/Symbol als Bild, Rueckfall auf gezeichnet |
| Fenster-Baukasten | `ui/hud/WindowKit.luau` | 482 | `box/label/button/outline`, Reiter, Zeilen, Schloss |
| Symbole gezeichnet | `ui/hud/ShopIcons.luau` | 354 | 32 Frame-Zeichnungen, Resolver auf Bild-Kit |
| HUD-Haupt | `ui/MainHud.luau` | 6710 | HUD, Banner, Pills, alle Kampf-Anzeigen (Register-Limit! nur Modul-Helfer) |
| Fenster | `ui/hud/*Window.luau` + dünne `ui/*Modal.luau` | s. u. | je ein Fenster |
| Controller-GUIs | `controllers/*.luau` | s. u. | Boss, Hitze, Level-Up, Tutorial, Emotes, Gear, Karte, Buch |
| Welt-Schilder | `server/services/*`, `server/world/*` | 60 Stellen | Billboard/Surface |

Folge fuer Phase E: **Die Umbau-Hebel sind `UiTheme`, `UiKit`, `WindowKit`, `ShopIcons`.** Ein neuer Baukasten dort wirkt auf alle Fenster, die ihn nutzen. Direkt (ohne Baukasten) bauen: `MainHud` (6710 Zeilen, 126 rohe Farben), `LoadingCover`, `VictoryPanel`, Controller-GUIs, Weltschilder.

## 3. Fenster und Bildschirme

Prioritaet = Sichtbarkeit (1-5) mal Haeufigkeit (1-5). Groesse = Ziel-Bildschirm laut `computeResponsiveModalScale` (Handy quer 1334x750 bis PC 1920x1080). Zustaende nur, soweit im Code erkennbar (D).

| Nr | Fenster / Anzeige | Datei, Funktion | Elemente (statisch) | Symbole | Texturen/Bilder | Farben | UiTheme | Glyphen | Prio |
|---|---|---|---|---|---|---|---|---|---|
| 01 | HUD Geld + Tasche + Aufgabe | `hud/StartHud.luau`, `MainHud.init()` | 12 UI | Muenze, Rucksack (ShopIcons) | keine | UiTheme + 0 roh | ja (36) | `ae`-frei, Text `Tasche` | 25 |
| 02 | HUD Knopfleiste (MAP, GEAR, BOOK, SHOP, MORE) | `StartHud.luau`, `MapOpenButton`, `GearOpenButton`, `CollectionOpenButton` | 9 | Karte, Ruestung, Buch, Geld, Menue | UiKit-Knopfbild moeglich | UiTheme | ja | nein | 25 |
| 03 | HUD Kampf: Boss-Leiste, Boss-Pille, Kombo, Hitze, Phasen | `MainHud.luau` (119 UI), `BossBarController`, `ComboBannerHud`, `CutterController` (Hitze) | 119 + 7 + 2 + 5 | wenige | keine | 126 roh + UiTheme | ja (324) | `×`, `—`, `%` | 25 |
| 04 | Naechstes-Ziel-Pille / Aufgaben-Pille | `hud/NextGoalPill.luau` | 4 | per Ziel-Id | keine | UiTheme | ja | `Ä` | 20 |
| 05 | Minimap / Radar | `MinimapHud.luau` | 7 | Zonenmarker | keine | UiTheme | ja | nein | 12 |
| 06 | Action-Feed (Meldungen unten) | `ActionFeedHud.luau` | 4 | keine | keine | UiTheme | ja | nein | 15 |
| 07 | Shop (Upgrades, Boosts, Robux-Boosts) | `hud/ShopWindow.luau`, `BoostPage.luau`, `ShopModal` (Huelle) | 3 + 1 (+ Fabrik) | 4 Upgrade-Symbole + Boosts | `Karte_ShopAngebot*`, `Icon_*` | UiTheme | ja | `»` (2) | 20 |
| 08 | Mehr-Menue (Rasterknoepfe) | `StartHud.luau` Zeile ~378 `item.kind`, `item.glyph` | in 02 | je Eintrag | Knopfbilder | UiTheme | ja | Feld `item.glyph` ist leer (`""`), Symbol kommt aus `ShopIcons` | 20 |
| 09 | Aufgaben + Codes | `hud/QuestWindow.luau`, `QuestAndCodesModal` | 4 | Quest-Symbole | `Karte_QuestKarte` | UiTheme | ja (45) | `Ä` | 16 |
| 10 | Tagesgeschenk | `hud/DailyWindow.luau`, `DailyRewardModal`, `PlaytimeGiftHud` | 3 + 3 | Geschenk | keine | UiTheme | ja | nein | 16 |
| 11 | Talente | `hud/SkillWindow.luau`, `SkillTreeModal` | 1 (+Fabrik) | 16 Skill-Symbole | `Icon_19_SkillKnoten*` | UiTheme | ja (31) | `Hoechster Rang` mit `ö`, `–` | 12 |
| 12 | Stil / Kosmetik | `hud/StyleWindow.luau`, `CustomizationModal` | 3 | Skin | keine | UiTheme | ja | `Ä` | 9 |
| 13 | Buch / Sammlung (Index) | `hud/IndexWindow.luau`, `IndexModal` (175 Z), `CollectionController` | 3 + 4 | Gegner/Beute | Slot-Karten `Karte_Slot*` | UiTheme | ja | `IndexModal` 11 Nicht-ASCII | 12 |
| 14 | Karte / Zonenwahl | `hud/ZoneMapWindow.luau`, `ZoneMapController` | 5 + 2 | 10 Zonen-Symbole | `Icon_16_Zone*` | UiTheme | ja | nein | 12 |
| 15 | Werkstatt / Gear | `controllers/GearController.luau` | 9 | Ressourcen | keine | UiTheme | ja | nein | 16 |
| 16 | Drohnen + Fusion | `hud/DroneWindow.luau`, `DroneFusionModal` | (Fabrik) | Drohnen | `Icon_15_Drohne` | UiTheme | ja | `ß`, 4 NA | 9 |
| 17 | Season Pass | `SeasonPassModal.luau` | 18 | Relikte, Stufen | `Karte_SaisonStufe*` | UiTheme (87) | ja | 2 NA | 12 |
| 18 | Handel | `TradeModal.luau` | 11 | Spieler, Beute | keine | UiTheme (126) | ja | 4 NA | 6 |
| 19 | Einstellungen (+ kuenftig Credits) | `hud/SettingsWindow.luau`, `SettingsModal`, `SettingsConfig` | 1 + Fabrik | Schalter | `Knopf_Umschalter*` | UiTheme | ja | 1 NA | 12 |
| 20 | Starterpaket | `hud/StarterPackWindow.luau` | (Fabrik) | `Tyc_Passive` | keine | UiTheme | ja | nein | 9 |
| 21 | Emotes / Jubeln | `controllers/EmoteController.luau` | 7 | Emotes | keine | UiTheme | ja | 1 NA | 9 |
| 22 | Level-Up | `controllers/LevelUpController.luau` | 8 | Krone, Muenze | Konfetti (Instanzen) | UiTheme + 6 roh | ja (30) | nein | 16 |
| 23 | Sieg / Boss-Rush geschafft | `VictoryPanel.luau` | 7 | keine | `Hintergrund_*` (2 ImageLabel) | 5 roh | ja | 1 NA | 9 |
| 24 | Boss-Intro-Einblendung | `controllers/BossCinematicController.luau` | 9 | keine | keine | 12 roh | nein | nein | 15 |
| 25 | Ladebild | `LoadingCover.luau` | 9 | Logo | `Hintergrund_Ladebildschirm1-3` | UiTheme | ja | 10 NA (`Lädt`) | 20 |
| 26 | Tutorial (Banner, Pfeil, Ziel, Skip) | `controllers/TutorialController.luau` | 6 | Hand-Marker | keine | 23 roh | ja (7) | `ZIEL` | 20 |
| 27 | Banner / Ansage | `controllers/AnnounceBanner.luau`, `ComboBannerHud`, MainHud-Banner (`BossRushBanner`, `BossCounterBanner`, `BannerLabel`) | 3 + 2 + MainHud | keine | `Rahmen_Banner*` | UiTheme | ja | `—` | 16 |
| 28 | Toast | `ToastView.luau` | 2 | keine | `Rahmen_Toast*` | UiTheme | ja | nein | 16 |
| 29 | Kontext-Angebot (Kaufkarte) | `ContextOfferHud.luau` | 6 | Angebot | keine | UiTheme | ja | `·` | 12 |
| 30 | Chip-Stapel, Freund-Beitritt, KO-Rettung | `Overhaul72Hud.luau`, `ChipStack.luau` | 8 + Fabrik | Chips | keine | UiTheme | ja | 1 NA | 9 |
| 31 | Schnitt-Zahlen, Treffer-Spot, Kombo-Text | `controllers/CutFeelV2.luau`, `FeedbackController.luau`, `DetachBurst.luau` | 7 + 7 + 2 | keine | keine | 14 roh | wenig | `KOMBO`, `SUPER! +30%` | 25 |
| 32 | Dock-Markierung, Fahrrad-/Riesenrad-Ausstieg, Luftschiff-Schild | `DockMarkerController`, `FerrisRide`, `AirshipController` | 2 + 1 + 2 | keine | keine | roh | teils | nein | 5 |
| 33 | Dev-Konsole + DEV-Knopf | `hud/DevConsoleWindow.luau`, `DevConsoleController` | 11 + 2 | keine | keine | UiTheme | ja | nein | 1 (nur Studio) |
| 34 | Weltschilder (60 Stellen) | siehe Abschnitt 5 | 60 Gui | meist Text | keine | roh (WorldBuilder 496 `Color3`) | nein | wenige | 16 |

Gezaehlt: **34 Anzeigen-Gruppen**: **14 Fenster** (Nr. 07 bis 20), **8 Popup-, Banner- und Toast-Arten** (Nr. 22, 23, 24, 27, 28, 29, 30, 31), **6 Dauer-HUD-Teile** (Nr. 01 bis 06), **5 Overlays/Sonstiges** (Nr. 21, 25, 26, 32, 33) und die **Weltschilder** (Nr. 34, 60 Stellen).

Rangliste Umbau-Reihenfolge nach Prioritaet (Summe Sichtbarkeit mal Haeufigkeit): 01, 02, 03, 31 (je 25) vor 04, 07, 08, 25, 26 (20) vor 09, 10, 15, 22, 27, 28, 34 (16).

## 4. Symbole: Zuordnung alt auf neu

Alt = heutige gezeichnete Kennung (`ShopIcons.DRAW[...]`) und, falls vorhanden, das heutige Bild des Bild-Kits (`UiKit.ICON_FOR`). Neu = Zielname in `docs/ui-neubau/symbole_v5/` (nach Funktion benannt). Entscheidung: Alle Symbole werden ersetzt (**kein Symbol bleibt im alten Look**), die Quelle des neuen Symbols wird in Phase B per Kontaktblatt entschieden und in LIZENZEN.md eingetragen.

| Alt (gezeichnet) | Alt (Bild) | Verwendung | Neu (Zielname) | Aktion |
|---|---|---|---|---|
| CutterPower | CutterStufe5 | Shop, Schnitt | `werkzeug_cutter` | ersetzen |
| CarryCapacity | RucksackStufe2 | Shop, HUD-Tasche | `beute_rucksack` | ersetzen (Markenzeichen Beute) |
| WalkSpeed | Stiefel | Shop | `status_tempo_stiefel` | ersetzen |
| MagnetRadius | Magnet | Shop | `werkzeug_magnet` | ersetzen |
| Scav_CutSpeed | Saege | Talente | `werkzeug_saege` | ersetzen |
| Scav_CritChance | Kritisch | Talente | `status_kritisch` | ersetzen |
| Scav_MutationLuck | Glueck | Talente | `status_glueck` | ersetzen |
| Scav_DoubleDrop | (keins) | Talente | `beute_doppelt` | neu, war nur gezeichnet |
| Phan_StealthDur | (keins) | Talente | `status_tarnung` | neu |
| Phan_CoreSpeed | (keins) | Talente | `titan_kern_tempo` | neu |
| Phan_Cooldown | (keins) | Talente | `status_abklingzeit` | neu |
| Phan_VaultBreak | (keins) | Talente | `werkzeug_tresor` | neu |
| Tyc_Overcharge | (keins) | Talente | `status_ueberladung` | neu |
| Tyc_Passive | (keins) | Talente, Starterpaket | `status_passiv` | neu |
| Tyc_TurretPower | (keins) | Talente | `werkzeug_turm` | neu |
| Tyc_BonusSocket | (keins) | Talente | `status_sockel` | neu |
| Map | Karte | Karte, HUD | `menu_karte` | ersetzen |
| Trophy | Pokal | Ziel, Rang | `rang_pokal` | ersetzen |
| GoldScrew | Goldschraube | Jagd-Quest | `waehrung_goldschraube` | ersetzen (Markenzeichen Schrott-Waehrung) |
| Index | IndexBuch | Buch | `menu_buch` | ersetzen |
| Quests | Aufgabenliste | Aufgaben | `menu_aufgaben` | ersetzen |
| Daily | Geschenk | Tagesgeschenk | `menu_geschenk` | ersetzen |
| Style | Skin | Stil | `menu_stil` | ersetzen |
| Skills | UpgradePfeil | Talente | `menu_talente` | ersetzen |
| Invite | Einladung | Freunde | `menu_freunde` | ersetzen |
| Drone | Drohne | Drohnen | `titan_drohne` | ersetzen (Markenzeichen Drohne) |
| Shop | GeldBuendel | Shop | `menu_shop` | ersetzen |
| Gear | Einstellungen | Werkstatt (heute falsches Bild: Zahnrad der Einstellungen) | `menu_werkstatt` | ersetzen, Fehlzuordnung beheben |
| More | Menue | Mehr | `menu_mehr` | ersetzen |
| GiftCoin / GiftCoins | Muenze / GeldBuendel | Geschenke | `waehrung_muenze`, `waehrung_buendel` | ersetzen (Markenzeichen Geld) |
| GiftCore | TitanKern | Geschenke | `titan_kern` | ersetzen (Markenzeichen Titan) |

Zusaetzlich ersetzen: die **255 hochgeladenen Icons** (`UI_Icon_14..19`, 128 px), die **115 Knopfbilder**, **33 Rahmen**, **36 Karten**, **21 Leisten**: Status `ersetzen` fuer alles, was im neuen Look vorkommt; `entfernen` fuer alles ohne Fund im Code (Zahlen oben) nach Pruefung, **nichts endgueltig loeschen**, nur nach `_archiv/<Datum>/ui_v5_alt/` verschieben mit INHALT.md. Herkunft der 474 Bilder: Gemini-Pipeline (docs/ui-neubau/03_gemini); sie sind der Ausloeser des "AI-Slop"-Eindrucks und gelten ab jetzt als Platzhalter, bis die Ersatz-IDs hochgeladen sind.

## 5. Weltbeschriftungen (BillboardGui / SurfaceGui)

60 Stellen. `LightInfluence = 0` ueberall vorhanden (C). Fast alle bauen Texte mit rohen Farben, ohne UiTheme.

| Datei | Anzahl | Namen |
|---|---|---|
| `server/services/WorldBuilderService.luau` | 18 | BazaarGateGui, ArenaStatusGui, TelemetryConsoleGui, LeaderboardGui, MonumentPrestigeGui u. a. |
| `server/services/DockService.luau` | 4 | SmelterSurfaceGui u. a. |
| `controllers/CutFeelV2.luau` | 3 | CutSpotGui, CutNumberGui, CutSlash |
| `server/services/DockVisualProgressionService.luau` | 3 | HangarPlaqueGui, ApexHangarNameplate, HangarShowcaseGui |
| `server/services/DockTrophyService.luau`, `world/Playground.luau` | 2 + 2 | TrophyPlaqueGui, PlaygroundSign |
| je 1 | 28 | EnemyBar, CrabBar, SprinterBar, PylonBillboard, BountyTag, RebirthRankTag, PrestigeTitleTag, CrewSquadBadge, CatapultBillboard, SupplyDropBillboard, TitanCannonDropGui, LeaderboardPlate, ForgeSignGui, PodStatusGui, ServerBountySurfaceGui, FerrisSign, SellSign, StationSign, TutorialTargetMarker, OwnDockMarker u. a. |

Hinweis: Leben-Leisten von Gegnern (EnemyBar, CrabBar, SprinterBar) sind massenhaft sichtbar. Sie bekommen denselben Leisten-Look, muessen aber billig bleiben (Budget je Instanz, kein UIGradient-Stapel).

## 6. Anforderungen je Fenster (Zustaende, Texte)

Gilt fuer alle Fenster: Zustaende **normal, gedrueckt, Hover (PC), gesperrt, Fehler, Erfolg, Laden**; Mindestschrift 14 px nach `UIScale`; Tippflaeche mindestens 44 px; oben links 72 px frei (Roblox-Menue); deutsche Texte, Zahlen kurz (`$24B`).

| Fenster | Pflicht-Symbole | Pflicht-Zustaende | Textlaenge |
|---|---|---|---|
| HUD Geld | Muenze (Markenzeichen), Rucksack | Zaehler hochzaehlen, voll (rot), +Betrag | Zahl bis 6 Zeichen |
| Knopfleiste | 5 Menue-Symbole | normal, gedrueckt, Merkpunkt (Zahl), aktiv | Wort 4 bis 8 Zeichen |
| Boss-Leiste | Boss-Kopf, Phase 1-3 | Treffer, Phasenwechsel, Schwachstelle | Name bis 22 Zeichen |
| Shop | Upgrade-Symbol, Preis-Pille, Seltenheit | kaufbar, zu teuer (gesperrt), maximal, gekauft, Kauf-Fehler, Kauf-Erfolg | Beschreibung bis 40 Zeichen |
| Aufgaben | Aufgaben-Symbol, Fortschritt, Belohnung | offen, fertig (abholen), abgeholt, neu | Titel bis 32 Zeichen |
| Tagesgeschenk | Geschenk, Truhe, 7 Tage | heute, vergangen, kommend, Serie | Tag + Belohnung |
| Talente | 16 Skill-Symbole | gelernt, verfuegbar, gesperrt, Max-Rang | Name bis 20 Zeichen |
| Sammlung | 7 Seltenheiten x 4 Zustaende (leer, gesperrt, gefunden, neu) | siehe links | Name bis 18 Zeichen |
| Karte | 10 Zonen-Symbole | frei, gesperrt, aktuell, Ziel | Zonenname bis 16 Zeichen |
| Werkstatt | Ressourcen, Stufen | genug, fehlt, maximal | Zutatenliste |
| Pass | Relikt, Stufen, Premium | frei, Premium, abgeholt, gesperrt | Stufenzahl |
| Popups | Warnung, Info, Erfolg, Fehler | je Art eigene Farbe + Symbol | bis 80 Zeichen |
| Banner/Toast | Fund, Neu, Warnung, Info | Einblenden, Halten, Ausblenden | bis 40 Zeichen |
| Fund-Bildschirm | Gegenstand, 7 Seltenheiten | Ritual je Seltenheit | Name + Seltenheit |
| Ladebild | Logo, Hinweis-Symbol | Fortschritt, fertig | Tipp bis 60 Zeichen |

## 7. Offene Messungen (unbekannt, Ort)

- Laufzeit-Knotenzahl je Fenster: **unbekannt**, Ort: Studio, `#GetDescendants()` je geoeffnetem Fenster (Phase E).
- Bildrate mit Fenster offen auf Handy-Simulation: **unbekannt**, Ort: Skill studio-pruefung.
- Wie viele der 474 Bilder wirklich auf dem Bildschirm sichtbar werden: Stand 22.12. nur fuer 7 Fenster gemessen.

## Anhang A: alle Dateien mit UI-Instanzen (74, automatisch gezaehlt)

| Datei | Zeilen | UI-Instanzen | TextLabel | TextButton | ImageLabel | ShopIcons.draw | UIStroke | UIGradient | UICorner | UiTheme | UiKit/WindowKit | Color3 roh | Nicht-ASCII |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| src/client/ui/MainHud.luau | 6710 | 119 | 57 | 4 | 0 | 0 | 33 | 8 | 53 | 324 | 0 | 126 | 95 |
| src/server/services/WorldBuilderService.luau | 10469 | 88 | 46 | 0 | 0 | 0 | 16 | 0 | 8 | 0 | 0 | 496 | 198 |
| src/client/ui/UiTheme.luau | 1321 | 27 | 5 | 3 | 0 | 2 | 11 | 2 | 18 | 77 | 3 | 49 | 0 |
| src/client/ui/SeasonPassModal.luau | 492 | 18 | 9 | 0 | 0 | 0 | 3 | 0 | 5 | 87 | 0 | 0 | 2 |
| src/client/ui/hud/StartHud.luau | 684 | 12 | 3 | 0 | 0 | 5 | 0 | 0 | 3 | 36 | 18 | 0 | 3 |
| src/client/ui/TradeModal.luau | 618 | 11 | 7 | 0 | 0 | 0 | 2 | 0 | 2 | 126 | 0 | 0 | 4 |
| src/client/ui/hud/DevConsoleWindow.luau | 1184 | 11 | 9 | 0 | 0 | 0 | 0 | 0 | 4 | 12 | 7 | 0 | 0 |
| src/client/ui/UiKit.luau | 686 | 10 | 1 | 1 | 3 | 1 | 1 | 0 | 4 | 17 | 35 | 8 | 0 |
| src/client/ui/hud/WindowKit.luau | 482 | 10 | 1 | 3 | 0 | 0 | 3 | 0 | 8 | 23 | 52 | 6 | 0 |
| src/client/controllers/BossCinematicController.luau | 601 | 9 | 2 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 12 | 0 |
| src/client/controllers/GearController.luau | 391 | 9 | 2 | 1 | 0 | 0 | 0 | 0 | 1 | 23 | 23 | 0 | 0 |
| src/client/ui/LoadingCover.luau | 243 | 9 | 3 | 0 | 2 | 0 | 0 | 0 | 3 | 10 | 6 | 0 | 10 |
| src/server/services/DockVisualProgressionService.luau | 1247 | 9 | 3 | 0 | 0 | 0 | 3 | 0 | 1 | 0 | 0 | 53 | 2 |
| src/server/services/ServerBountyService.luau | 539 | 9 | 5 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 19 | 4 |
| src/client/controllers/LevelUpController.luau | 559 | 8 | 1 | 0 | 0 | 0 | 7 | 1 | 10 | 30 | 0 | 6 | 0 |
| src/client/ui/Overhaul72Hud.luau | 326 | 8 | 4 | 1 | 0 | 0 | 3 | 0 | 3 | 23 | 0 | 0 | 1 |
| src/server/services/DockService.luau | 1473 | 8 | 4 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 74 | 24 |
| src/client/controllers/BossBarController.luau | 190 | 7 | 1 | 0 | 0 | 0 | 1 | 0 | 2 | 10 | 5 | 0 | 0 |
| src/client/controllers/CutFeelV2.luau | 900 | 7 | 1 | 1 | 0 | 0 | 1 | 0 | 1 | 5 | 0 | 1 | 1 |
| src/client/controllers/EmoteController.luau | 421 | 7 | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 2 | 1 |
| src/client/controllers/FeedbackController.luau | 925 | 7 | 4 | 0 | 0 | 0 | 4 | 0 | 3 | 4 | 0 | 14 | 6 |
| src/client/ui/MinimapHud.luau | 325 | 7 | 1 | 0 | 0 | 0 | 5 | 0 | 5 | 21 | 0 | 4 | 0 |
| src/client/ui/VictoryPanel.luau | 184 | 7 | 2 | 1 | 2 | 0 | 1 | 0 | 2 | 6 | 5 | 5 | 1 |
| src/client/controllers/TutorialController.luau | 604 | 6 | 2 | 1 | 0 | 0 | 2 | 0 | 2 | 7 | 0 | 23 | 1 |
| src/client/ui/ContextOfferHud.luau | 392 | 6 | 2 | 1 | 0 | 0 | 3 | 0 | 3 | 25 | 0 | 0 | 1 |
| src/client/controllers/CutterController.luau | 615 | 5 | 1 | 1 | 0 | 0 | 1 | 0 | 2 | 7 | 0 | 24 | 4 |
| src/client/ui/hud/ZoneMapWindow.luau | 391 | 5 | 2 | 1 | 0 | 0 | 1 | 0 | 2 | 18 | 15 | 1 | 0 |
| src/server/services/DockTrophyService.luau | 767 | 5 | 2 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 36 | 4 |
| src/server/services/TitanShieldService.luau | 541 | 5 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 8 | 2 |
| src/server/services/TitanSpawnerService.luau | 2005 | 5 | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 47 | 29 |
| src/client/controllers/CollectionController.luau | 312 | 4 | 0 | 1 | 0 | 0 | 0 | 0 | 1 | 18 | 21 | 0 | 0 |
| src/client/controllers/CombatVfxController.luau | 10848 | 4 | 1 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 323 | 6 |
| src/client/ui/ActionFeedHud.luau | 145 | 4 | 1 | 0 | 0 | 0 | 1 | 0 | 2 | 8 | 0 | 0 | 0 |
| src/client/ui/hud/NextGoalPill.luau | 148 | 4 | 1 | 1 | 0 | 1 | 2 | 0 | 2 | 14 | 4 | 0 | 3 |
| src/client/ui/hud/QuestWindow.luau | 275 | 4 | 0 | 0 | 0 | 3 | 0 | 0 | 2 | 45 | 38 | 0 | 3 |
| src/server/services/EnemyService.luau | 1556 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 11 | 0 |
| src/server/services/ExtractionRiskService.luau | 676 | 4 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 18 | 3 |
| src/server/services/HarbourCrabService.luau | 833 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 14 | 3 |
| src/server/services/LeaderboardService.luau | 633 | 4 | 2 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 8 | 0 |
| src/server/services/ScrapSprinterService.luau | 408 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 4 | 0 |
| src/server/services/TeamGoalService.luau | 149 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 0 |
| src/server/world/Playground.luau | 135 | 4 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 7 | 0 |
| src/client/controllers/AnnounceBanner.luau | 193 | 3 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 4 | 3 | 4 | 0 |
| src/client/controllers/PlaytimeGiftHud.luau | 106 | 3 | 1 | 0 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 3 | 0 |
| src/client/ui/hud/IndexWindow.luau | 261 | 3 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 7 | 12 | 2 | 1 |
| src/client/ui/hud/ShopIcons.luau | 355 | 3 | 0 | 0 | 1 | 1 | 1 | 0 | 1 | 0 | 1 | 11 | 0 |
| src/client/ui/hud/ShopWindow.luau | 304 | 3 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 13 | 14 | 0 | 6 |
| src/client/ui/hud/StyleWindow.luau | 217 | 3 | 0 | 0 | 0 | 0 | 1 | 0 | 1 | 15 | 17 | 2 | 1 |
| src/client/controllers/AirshipController.luau | 124 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 5 | 0 |
| src/client/controllers/DetachBurst.luau | 163 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 2 | 0 |
| src/client/controllers/DevConsoleController.luau | 91 | 2 | 0 | 1 | 0 | 0 | 0 | 0 | 1 | 5 | 0 | 0 | 0 |
| src/client/controllers/DockMarkerController.luau | 109 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 2 | 0 |
| src/client/controllers/ZoneMapController.luau | 78 | 2 | 0 | 1 | 0 | 0 | 0 | 0 | 1 | 8 | 6 | 0 | 0 |
| src/client/ui/ComboBannerHud.luau | 135 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 15 | 0 | 0 | 3 |
| src/client/ui/ToastView.luau | 114 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 3 | 0 | 0 |
| src/server/services/AchievementService.luau | 290 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 4 | 1 |
| src/server/services/BountyService.luau | 199 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 2 | 0 |
| src/server/services/CatapultService.luau | 548 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 5 |
| src/server/services/CrewService.luau | 281 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 8 | 2 |
| src/server/services/DroneFusionService.luau | 365 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 14 | 5 |
| src/server/services/HarbourService.luau | 214 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 5 | 0 |
| src/server/services/RebirthService.luau | 145 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 5 | 0 |
| src/server/services/SupplyDropService.luau | 237 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 11 | 2 |
| src/server/services/TitanCannonService.luau | 384 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 1 |
| src/server/world/FerrisWheel.luau | 187 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 0 |
| src/server/world/IslandBuilder.luau | 273 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 10 | 0 |
| src/server/world/IslandDock.luau | 529 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 20 | 0 |
| src/server/world/StationKit.luau | 107 | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 9 | 0 |
| src/server/world/areas/HafenKit.luau | 205 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 0 |
| src/client/controllers/FerrisRide.luau | 162 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 |
| src/client/controllers/SignController.luau | 218 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 1 | 0 |
| src/client/ui/hud/BoostPage.luau | 198 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 11 | 0 | 0 |
| src/client/ui/hud/SettingsWindow.luau | 150 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 8 | 0 | 1 |
| src/client/ui/hud/SkillWindow.luau | 194 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 31 | 20 | 0 | 9 |
