# Bestandsaufnahme SCRAP TITAN (Phase A, 2026-12-14)

Beweisstufen: A echtes Gerät · B im laufenden Spiel durch normale Bedienung gesehen · C Simulation oder Testbefehl · D nur Code · E vermutet.
Karten (neu erzeugen mit `python tools/pruefen/karte.py`):
[Module](karten/module.md) · [Fernleitungen](karten/fernleitungen.md) · [Spielstand-Felder](karten/spielstand.md)

Größe: 222 Luau-Dateien, rund 103.000 Zeilen, 101 Fernleitungen, 41 Spielstand-Felder, keine Lade-Ringe (Test „Lade-Ringe“).

## 1. Systeme

Zustand: **läuft** (gesehen) · **wackelt** (bekannte Mängel) · **aus** (per Schalter, `FeatureFlags.luau`) · **nie geprüft**.

| System | Zweck | Dateien | Zustand | Beweis | Daten gehören |
|---|---|---|---|---|---|
| Titan (Erscheinen, Teile, Zerfall) | Gegner und Beutequelle | TitanSpawnerService, TitanVisuals, TitanConfig, TitanRigAnimator | wackelt | B (M-0044, M-0045) | TitanSpawnerService |
| Titan-Angriffe und Schild | Gefahr, Phasen | TitanBossAttackService, TitanShieldService, BossPhaseConfig | läuft | C | dito |
| Schneiden | Kernhandlung | SalvageService, CutRulesService, CutterController, CutFeelV2 | wackelt | B (M-0039, M-0058, M-0159) | SalvageService |
| Beute und Tasche | Sammeln, Tragen | CarryService, MagnetService | läuft | B | PlayerDataService (Sitzung) |
| Verkaufen und Geld | Belohnung | CarryService, DockService, PlayerDataService | läuft | B | `cash` |
| Aufwertungen und Shop | Fortschritt | UpgradeService, Upgrades, ShopWindow | läuft | B | `upgrades` |
| Anleitung und Zielpfeil | erste Minuten | TutorialService, TutorialController, FtueGuideController, GoalArrows | läuft | C | `onboardingStep` |
| Dock | Heimat, Sockel, Ausbau | DockService, DockVisualProgressionService, DockTrophyService | wackelt | B (M-0028) | `socketCores` |
| Talente und Neustart | Langzeitziel | SkillTreeService, RebirthService, SkillWindow | wackelt | C (M-0283, M-0284) | `skillPoints`, `unlockedSkills`, `rebirths` |
| Aufgaben | nahes Ziel | QuestService, QuestRotation, ContractService | läuft | B | `questProgress`, `questClaimed` |
| Geschenke (Tag, Spielzeit) | Wiederkommen | DailyRewardService, PlaytimeGiftService | läuft | C | `dailyStreak`, `lastDailyClaimDay` |
| Stil und Titel | Angeben | DockSkinService, AchievementService, StyleWindow | wackelt | C (M-0033) | `ownedDockSkins`, `equippedTitle` |
| Sammlung | Sammelziel | IndexWindow, `discoveredIndex` | wackelt | C (M-0286) | `discoveredIndex` |
| Drohne | Helfer | DroneFusionService, CompanionDroneService, DroneWindow | nie geprüft | D | `droneTier` |
| Relikte und Scrap-Pass | Zusatzfortschritt | RelicService, SeasonPassService | aus (SEASON_PASS) / nie geprüft | D | `ownedRelics`, `seasonXp` |
| Käufe, Codes, Glücksrad | Umsatz | MonetizationService, Monetization | nie geprüft (erst nach Veröffentlichen) | D | `processedReceipts`, `ownedPasses` |
| Handel, Auktion, Crew | Zusammen | TradeService, AuctionService, CrewService | aus (TRADE, AUCTION) | D | – |
| Sabotage, Dock-Abwehr, Gadgets, Kern-Alarm | Konkurrenz | Sabotage-, DockDefense-, Gadget-, CoreAlarmService | aus | D | `ownedGadgets`, `ownedDefenses` |
| Server-Ereignisse, Säureflut, Überladung, Mutatoren, Flash-Angebot, Kopfgeld, Raid-Karte | Abwechslung | WorldEvent-, OverloadPhase-, FlashDeal-, ServerBountyService | aus | D | – |
| Kleine Überraschungen | Blechflitzer, Gold-Krabbe, Schrottregen, Luftschiff, goldene Schrauben | ScrapSprinter-, HarbourCrab-, ScrapRain-, AirshipDrop-, GoldScrewService | läuft | C (Ansagen gesehen) | – |
| Welt: Insel, Hafen, Gießerei | Ort | WorldBuilderService, server/world/* | wackelt | B (M-0077, M-0289) | keine |
| Spielzeug | Katapult, Riesenrad, Parkour, Hoverboard, Spielplatz | CatapultService, FerrisWheel, ParkourController, HoverboardService | Katapult läuft (C), Rest nie geprüft | C/D | – |
| Bestenlisten | Vergleich | LeaderboardService | nie geprüft | D | OrderedDataStore |
| Anzeige und Fenster | Bedienung | StartHud, ui/hud/*, MainHud (7582 Zeilen), UiTheme | wackelt | B (M-0299, M-0300) | keine |
| Ton und Musik | Gefühl | AudioEngineController, Sounds | nie geprüft (Hören: Nutzer) | D (M-0069) | `settings` |
| Sprache | Deutsch/Englisch | LanguageController, Translations | läuft | B | `settings.Language` |
| Speichern | Spielstand | DataService (SCHEMA 6), PlayerDataService | läuft | C (1 von 10 über Neustart, kaputte Stände ohne Absturz) | DataService |
| Sicherheit | Schutz | SecurityAudit, RateLimiter | läuft | D: alle 36 Leitungen zum Server haben eine Grenze, geprüfte Eingaben werden kontrolliert | – |
| Messen | Zahlen nach Veröffentlichung | AnalyticsService | nie geprüft | D | – |

## 2. Tote, doppelte, versteckte, halbe Teile
- 13 Schalter stehen auf „aus“ (siehe oben). Der Code läuft mit, die Anzeige dafür liegt in MainHud. Kein Löschen ohne Entscheidung; Ausbau-Kandidaten.
- Alte und neue Fenster werden beide gebaut (`ui/*Modal` und `ui/hud/*Window`), M-0023.
- `FeatureFlags.NEW_HUD/NEW_ISLAND/NEW_TITAN/NEW_CUT/CUT_V2`: die alten Zweige sind nur noch Rückweg.
- `StarterPackOffer` wird gesendet, niemand empfängt: Das Starterpaket-Angebot erscheint nie. (D)
- `PlaceCoreOnSocket` steht in der Leitungsliste und wird nirgends benutzt. (D)
- Riesendateien: CombatVfxController 11.296, WorldBuilderService 10.472, MainHud 7.582 Zeilen.

## 3. Widersprüche zwischen Dokumenten und Spiel
- `CLAUDE.md` nennt 126 Dateien, 14/14 Prüfungen, 26/26 Smoke-Flags; heute 222 Dateien, 26 Prüfungen, Selbsttest mit 36 Punkten.
- `AGENT_HANDOFF.md` endet bei Overhaul 73; seither neue Insel, neues HUD, neue Fenster, neues Schneiden.
- `FRONTPAGE_DESIGN_BIBLE.md` beschreibt 5 Zonen, Kopfgelder, Ereignisse, Handel, Sabotage: alles per Schalter aus oder ersetzt.
- Zwei gleiche Regeldateien (`.claude/rules`, `.agents/rules`) und zusätzlich `GEMINI.md`.
- Runde 15 meldete „Ereignis-Schrift behoben“ (M-0291): Die Server-Ereignisse sind abgeschaltet, ein Spieler sieht diese Anzeige nicht. Der Beleg kam aus einem von Hand ausgelösten Ereignis (C).

## 4. Versprechen, die im Spiel fehlen
- Starterpaket-Angebot (wird nie gezeigt).
- Musik je Gebiet (nur ruhig und Kampf).
- Gamepad-Bedienung der Fenster.
- Freischaltungen werden nicht gefeiert oder markiert (M-0262).
- Zusammen spielen: Handel, Auktion, Crew abgeschaltet; Zusammenspiel nie zu zweit geprüft.
- Mehr als eine Titan-Art mit eigenem Verhalten: Unterschied im Ablauf kaum spürbar (E, in Runde G1 prüfen).

## 5. Die 50 größten Schwächen (nach Wirkung auf den Spieler)
1. Am Handy zu viel gleichzeitig: 31 % Fläche, 8–9 Dinge (M-0299, M-0300).
2. Leistung am echten Handy ungemessen; Nutzer meldete Ruckeln auf dem S24.
3. Nach entkommenem Titan kommt ein stärkerer, Anfänger schafft ihn nie (M-0208).
4. Ein Teil schneiden dauert rund 3 s ohne Lebensanzeige am Ziel (M-0159).
5. Gelber Leuchtfleck überstrahlt die eigene Figur (M-0039).
6. Schneidstrahl hat keinen sichtbaren Ursprung am Werkzeug (M-0058).
7. Titan wirkt nah als Farbklumpen (M-0045).
8. Eigene Figur hebt sich vor dem Titan nicht ab (M-0040).
9. Bossbalken verdeckt den Titan-Kopf (M-0044).
10. Teil-Namensschild liegt über der Geldkarte (M-0038).
11. Große Beute-Klötze füllen beim Aufwachen das Bild (M-0279).
12. Freischaltungen ohne Zeichen und Feier (M-0262).
13. Kein neues Ziel sichtbar, wenn die ersten Aufwertungen gekauft sind.
14. Schrotthafen: Kram wie ausgekippt, keine Gassen (M-0077).
15. Hafen und Gießerei ohne eigenes Zeichen (M-0289).
16. Nur zwei Musikstücke (M-0069).
17. Kein Ton-Beleg für irgendeine Handlung (nie gehört).
18. Hitze wird nicht erklärt.
19. Serie (x2, x4) wird nicht erklärt.
20. Geschenk-Feld liegt am Handy über dem Verkaufsschild (M-0028).
21. Stil zeigt Farbkästen statt Dock-Vorschau (M-0033).
22. Acht Fangarme mit demselben Bild in der Sammlung (M-0286).
23. Talente: gleiche Bilder für Verschiedenes (M-0283).
24. Talente: zwei Krabben nur in der Farbe verschieden (M-0284).
25. Vier verschiedene Feldstile (M-0064).
26. Geld-Karte und Bonus-Uhr sehen wie Knöpfe aus (M-0118).
27. Schriftzeichen als Symbole (M-0031).
28. Kein Gamepad in Fenstern (M-0071).
29. Schneide-Knopf auch dort, wo es nichts zu schneiden gibt (M-0304).
30. Ränder, Ecken, Strichstärken, Schriftgrößen uneinheitlich (M-0301, M-0302).
31. Leisten schalten hart an und aus (M-0303).
32. Taschen-Fassung änderte sich ohne Meldung (M-0075).
33. Erster Druck auf „Schneiden“ wirkte einmal nicht (M-0158, Verdacht).
34. Keine gemessene Tabelle Geld je Minute (M-0073).
35. Zusammen spielen: nie mit zwei Spielern geprüft.
36. Käufe nie geprüft; Starterpaket erscheint nie.
37. Bestenlisten nie geprüft.
38. Drohne nie im Spiel geprüft.
39. Hoverboard, Riesenrad, Parkour nie im Spiel geprüft.
40. Säge ist klein nur ein grauer Knäuel (M-0282).
41. Beute hat keine eigenen Zeichen (M-0285).
42. „Neustart“ und Code-Reiter wirken wie Formulare (M-0068).
43. Zahlen zu Spielzeit bis zum nächsten Ziel fehlen (erste 5 Minuten nie gestoppt).
44. Kein echter Titan-Durchlauf ohne Teleport.
45. „Zwei Ereignisse“ und Teile der alten Anzeige unbenutzt, aber im Speicher.
46. Bis zu 6.900 Teile in der Welt, 2.500 allein im Hafen (Attribute PerfAudit*).
47. Studio 39–44 Bilder/s beim Stehen (M-0072, M-0135).
48. Modelle aus Würfeln und Zylindern, gleiche Bäume (Note 4).
49. Einfarbige Böden.
50. Dokumente veraltet; neue Sitzungen starten mit falschem Bild.

## 6. Die 20 größten Stärken (nicht kaputt machen)
1. Ein Knopf zum Schneiden, sofort verständlich.
2. Riesiger zerlegbarer Titan in der Mitte.
3. Teile fallen sichtbar ab.
4. Klarer Kreislauf schneiden, tragen, verkaufen, aufwerten.
5. Bodenpfeile und „HIER!“ führen neue Spieler.
6. Ziel-Leiste unten mit nächstem Kauf.
7. Bunte, freundliche Farben.
8. Große Knöpfe am Handy (mindestens 48 Pixel).
9. Deutsch und Englisch umschaltbar.
10. Meldungen kurz (höchstens 8 Wörter).
11. Kleine Überraschungen (Blechflitzer, Krabbe, Regen, Luftschiff, Schrauben).
12. Sperre gegen Doppel-Buchungen bei Geschenk und Aufgabe.
13. Server prüft Eingaben und Häufigkeit.
14. Studio schreibt nie in echte Spielstände.
15. Kaputte Stände laden ohne Absturz; ungelesene werden nie überschrieben.
16. Schalter für große Umbauten.
17. Prüfkette mit 26 Tests und Formatprüfung.
18. Eigene gezeichnete Symbole ohne fremde Bilder.
19. Insel mit Wahrzeichen (Riesenrad, Hafen, Gießerei).
20. Neustart mit Rückfrage „Sicher?“.
