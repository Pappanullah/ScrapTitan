---
type: moc
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [moc, system]
aliases: [Systeme]
quelle: src/ (Skript-Lesung 24.12.2026)
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Systeme Uebersicht

TL;DR: Alle Luau-Module ausser Konfigurationen (Welle 3) mit Schicht, Zeilen und Zahl der benutzten Remotes. Jede Notiz stammt aus dem Code. Zahlen: `docs/ZAHLEN.md`. Remotes: [[Remotes_Uebersicht]]. Einstieg: [[00_LIES_MICH_ZUERST]].

## Client-Controller (54)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[AirshipController]] | 123 | 0 | Zeigt das Luftschiff (nur Optik, fliegt ueberall gleich nach der Serverzeit). |
| [[AnimationController]] | 354 | 1 | Client-Animation fuer Arena-Teile (z. B. SocketedCore, CraneHook, WarningBeacon) mit Distanzgrenzen 140 und 16 |
| [[AnnounceBanner]] | 192 | 1 | Grosses Banner fuer die wichtigen Ansagen des Servers (goldene Meldungen): Goldregen, Gold-Krabbe, Blechflitze |
| [[AudioEngineController]] | 1941 | 9 | Overhaul 72: Anti-Fatigue Pitch-Faktor 0.92..1.08 fuer wiederholte Einzel-SFX (Cut/Ping/Lock-On) |
| [[BazaarHubAnimator]] | 1842 | 0 | Animiert den Bazaar-Hub: NPC-Figuren an den Stationen Forge, Gadgets und Fusion, Holo-Baugruppen und Dock-Trop |
| [[BossAnimController]] | 115 | 0 | Boss lebt: atmet im Leerlauf, holt vor jedem Angriff sichtbar aus (steigt, lehnt sich zurueck, zittert) und sc |
| [[BossBarController]] | 189 | 0 | Lebensleiste fuer Bosse der Zonen: liest nur die Attribute der Modelle in Workspace.ZoneBosses. Eigenes Screen |
| [[BossCinematicController]] | 600 | 4 | Client-Kinoeffekte fuer Boss-Auftritte: Intro mit Letterbox und FOV-Zoom, Titan-Fall, Schatten-Warnung am Bode |
| [[CollectionController]] | 311 | 2 | Weltausbau W7: Fenster SAMMLUNG mit Begleitern, Gegner-Buch und Erfolgen. Eigenes ScreenGui. |
| [[CombatVfxController]] | 10847 | 9 | Client-VFX fuer Kampf-Effekte (Breach, Stagger, Extraction, Schild, Geysire, Schaden-Zahlen) mit Pool-Grenzen  |
| [[CompanionController]] | 109 | 0 | Weltausbau W7: zeigt den Begleiter jedes Spielers (Attribut PetId). Nur auf diesem Geraet, ohne Kollision. |
| [[CutFeelController]] | 591 | 1 | O76 Paket C: eine einzige, klare Rueckmeldung beim Schneiden. Strahl, Funken an der Oberflaeche, Risse in Stuf |
| [[CutFeelV2]] | 899 | 1 | CUT_V2: alles, was man beim Zerlegen zusaetzlich sieht. Schwachlinie mit Punkten, Hitze, Kombo, goldene Krit-Z |
| [[CutterController]] | 614 | 2 | ein ganz kurzes Antippen zaehlt bis zu diesem Zeitpunkt als ein Schnitt |
| [[CutterVfxController]] | 237 | 2 | Schneid-VFX: baut bei einem Schnitt Schneidstrahl, Funken und PointLight am Trefferpunkt; ist mit FeatureFlags |
| [[DetachBurst]] | 162 | 1 | Ein Teil ist ab: Funken, Zahnraeder und ein grosses "AB!" mit dem Wert. |
| [[DevConsoleController]] | 90 | 2 | Entwickler-Konsole: baut sich nur, wenn der Server sagt "du bist Besitzer". Fuer alle anderen Spieler entsteht |
| [[DockMarkerController]] | 108 | 0 | O76: wippendes Schild "DEIN DOCK" nur ueber dem eigenen Dock. Der Server setzt am Dock-Model das Attribut "Own |
| [[DoubleJumpController]] | 62 | 0 | Skill "Doppelsprung": einmal in der Luft nachspringen. Der Server setzt das Attribut. |
| [[DroneFollow]] | 57 | 0 | Bewegt die Begleit-Drohnen auf diesem Geraet, jedes Bild: vom Server bewegt ruckelten sie. |
| [[EmoteController]] | 420 | 1 | Client-Emotes: setzt Posen ueber Motor6D-C0 am Charakter, spawnt ein Flex-Kern-Prop, hat ein Emote-Rad-GUI und |
| [[EnemyAnimController]] | 298 | 0 | Spielt die Animationen der Gegner-Modelle (Claude Design) am Client ab. Nur aktiv, wenn FeatureFlags.ENEMY_ANI |
| [[EnemyFxController]] | 156 | 0 | Treffer und Tod der Gegner am Client: Funken bei jedem Treffer (Attribut HitSeq), beim Tod (Attribut Dying) fl |
| [[FeedbackController]] | 924 | 5 | Client-Feedback: SFX-Wiedergabe mit Pitch-Zufall fuer bestimmte Keys, Screen-Shake, FOV-Punch, Lautstaerke und |
| [[FerrisRide]] | 161 | 0 | Riesenrad mitfahren: auf den Steg stellen, die naechste Gondel nimmt mit. Springen steigt aus, nach einer Rund |
| [[FtueGuideController]] | 468 | 2 | Fuehrt neue Spieler per Ring und Beam zum Ziel der Schritte 1 bis 3 (Farben aus OnboardingConfig); aktiv bis T |
| [[GadgetController]] | 144 | 4 | Client-Steuerung der Gadgets: Tasten 1 bis 5 belegen Gadgets, der Zielpunkt kommt per Raycast aus der Bildmitt |
| [[GearController]] | 390 | 2 | Werkstatt-Fenster: Knopf neben der Karte, Taste H. Eigenes ScreenGui, damit MainHud unberuehrt bleibt. |
| [[GoalArrows]] | 101 | 0 | Dicke Pfeile am Boden, die zum naechsten Ziel laufen: verstaendlich ohne Lesen. |
| [[GoldScrewController]] | 136 | 0 | Zeigt die noch nicht gefundenen Goldschrauben (nur fuer diesen Spieler) und dreht sie. |
| [[HarbourLifeController]] | 118 | 0 | Leben im Hafen (nur auf diesem Geraet): kreisende Moewen und Krabben-Geraeusche. |
| [[HoverboardController]] | 58 | 2 | Taste V sendet ToggleHoverboard an den Server, der Remote HoverboardState aendert das FOV (76 oder 70) per Twe |
| [[LanguageController]] | 132 | 0 | O76 D: zeigt die Oberflaeche auf Englisch. Bei Deutsch haengt hier nichts an den Texten. |
| [[LevelUpController]] | 558 | 1 | Level-Up-Moment (Referenz REF_UI_026): goldenes Banner mit gezeichneter Krone, Belohnungskarte, Konfetti-Regen |
| [[LightingController]] | 556 | 3 | Steuert Himmel, Atmosphaere, Wolken und Zonen-/Wetterlicht (IndustrialSunset, NeonSmogNight, IonStorm), Zonen- |
| [[MagnetFlight]] | 57 | 0 | Laesst angezogene Beute auf diesem Geraet fliegen. Der Server rechnet nur mit und entscheidet das Einsammeln;  |
| [[ParkourController]] | 241 | 0 | Require Sounds to ensure SoundKey types stay aligned with shared config |
| [[PetBotController]] | 156 | 0 | Roboter-Freund: huepft neben jedem Spieler, der genug Goldschrauben gefunden hat. |
| [[PlayFun]] | 117 | 0 | Spielplatz auf dem eigenen Geraet: Trampoline werfen mit jedem Sprung hoeher, eingesammelte Muenzen werden aus |
| [[PlaytimeGiftHud]] | 105 | 0 | Kleine Anzeige oben rechts: "naechstes Geschenk in 4:32". Immer ein nahes Ziel. |
| [[PopupQueue]] | 47 | 0 | Grosse Meldungen (MVP, Bounty, Banner) erscheinen nacheinander statt uebereinander. |
| [[SceneryController]] | 242 | 0 | O76 Paket B2: bewegt die Deko (Wolken wiegen, Kran und Zahnrad drehen). Nur auf dem eigenen Geraet, der Server |
| [[SeeThroughController]] | 104 | 0 | Steht die Kamera im Titan oder verdeckt er die Figur, werden genau diese Teile fuer diesen Spieler durchsichti |
| [[SettingsController]] | 92 | 1 | O76 D: wendet gespeicherte Optionen an, auch wenn das Fenster nie geoeffnet wird. |
| [[SignController]] | 217 | 0 | O76 Paket A: ein Welt-Schild, das hinter einer Anzeige liegen wuerde, wird kurz ausgeblendet. Ein halb verdeck |
| [[SpawnGuardController]] | 101 | 0 | Schutz gegen Durchfallen: Beim Erscheinen ist der Boden um die Figur oft noch nicht geladen (StreamingEnabled) |
| [[SprintController]] | 287 | 0 | Client-Sprint: Ausdauer (Start 100), Boost mit Kosten 35 und Cooldown 2.2 s, Shift-Taste, schaltet Exo-Trails  |
| [[TitanDamageController]] | 561 | 0 | Sichtbarer Schaden am Titan (Referenz 094): Rauch bei unter 75, Funken bei unter 50, dichter Qualm und Glut be |
| [[TitanRigAnimator]] | 2308 | 5 | Animiert das Titan-Rig per Teil-Cache (Kopf, Torso, Kanonen, Beine, Fangarme, Augen) mit Drop-Settle-Verzoeger |
| [[TutorialController]] | 603 | 3 | Client-Tutorial: Banner mit Schritttext, Beam und Zielmarke ZIEL (BillboardGui) fuer den aktuellen Schritt; nu |
| [[WeakpointController]] | 201 | 0 | Schwachstellen des Titans sichtbar machen (Referenz REF_BOSS_092 "hier schneiden"): pulsierende Kugel, Ring un |
| [[WildlifeController]] | 218 | 0 | Weltausbau W5: kleine Tiere auf den Zonen-Inseln (nur auf diesem Geraet, ohne Kollision). Gezeigt werden nur d |
| [[WorldAnimatorController]] | 247 | 0 | Client-Animation von Welt-Objekten per Tags (Turbinen-Ring, Magma, Abyssal-Kristall, Warnbeacon, Kanonen-Fall) |
| [[ZoneMapController]] | 77 | 2 | Karte der Inseln: Knopf links, Taste M. Eigenes ScreenGui, damit MainHud unberuehrt bleibt. |

## Client-Start (1)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[Client_Init]] | 164 | 0 | Roblox kopiert den Wert beim Spawnen erneut aus StarterGui, deshalb nachsetzen |

## Client-UI-Fenster (16)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[BoostPage]] | 196 | 2 | Weltausbau W6: Seite BOOSTS im Shop. Ohne Artikel-Nummer gibt es nur in Studio einen Gratis-Test; echte Spiele |
| [[DailyWindow]] | 170 | 1 | O76 P6: sieben Tage als Karten, ein grosser Knopf. |
| [[DevConsoleWindow]] | 1183 | 0 | Entwickler-Konsole (nur fuer den Besitzer, siehe DevConsoleController): das Fenster. Alle Knoepfe schicken nur |
| [[DroneWindow]] | 125 | 2 | O76 P6: vier Drohnen als Karten. Kosten entsprechen DroneFusionService. |
| [[IndexWindow]] | 260 | 0 | O76 P6: Sammelbuch mit drei Reitern und klarem Fortschritt. |
| [[NextGoalPill]] | 141 | 1 | O76 Endspurt E: nach der Anleitung steht unten immer das naechste Ziel mit Fortschritt. |
| [[QuestWindow]] | 273 | 2 | O76 P6: drei Aufgaben als Karten, Codes auf einem zweiten Reiter. |
| [[SettingsWindow]] | 149 | 0 | O76 D: Optionen als Zeilen mit Schiebeschaltern und Reglern. Alles wird gespeichert. |
| [[ShopIcons]] | 354 | 0 | Kleine Bilder fuer Shop, Menue und Skills, aus Formen gebaut (kein Upload noetig). Verstaendlich ohne Lesen. |
| [[ShopWindow]] | 303 | 1 | O76 P6: Shop mit vier grossen Karten. Robux steht getrennt und nur, wenn es etwas zu kaufen gibt. |
| [[SkillWindow]] | 193 | 3 | O76 P6: drei Faehigkeiten-Wege und der Neustart. |
| [[StartHud]] | 683 | 1 | O76 Start-HUD: Geld + Rucksack, Zahnrad, Shop + Mehr, grosser Schneide-Knopf. Alte Dauer-Elemente wandern in e |
| [[StarterPackWindow]] | 117 | 1 | Starterpaket: ein kleiner Knopf erscheint, wenn der Server das Angebot schickt. Das Fenster oeffnet sich erst  |
| [[StyleWindow]] | 213 | 2 | O76 P6: Dock-Farben und Titel als Karten. |
| [[WindowKit]] | 481 | 0 | O76 P6: gemeinsamer Baukasten der neuen Fenster (dicke Rander, grosse Karten, gruene Knopfe). |
| [[ZoneMapWindow]] | 383 | 0 | Weltausbau W1b: Karte der Inseln mit Schnellreise. Der Server entscheidet ueber Zugang, Preis und Ziel; dieses |

## Client-UI-Modul (23)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[ActionFeedHud]] | 144 | 1 | HUD-Aktionsfeed oben rechts: maximal 4 Pillen mit Farbe und Text, Lebensdauer 5.5 s, Ausblenden 0.35 s. |
| [[ChipStack]] | 74 | 0 | Overhaul 73: ChipStack. Ordnet die linken HUD-Chips (x=220) vertikal neu an, sodass sichtbare Chips nie ueberl |
| [[ComboBannerHud]] | 134 | 2 | Combo-Banner: zeigt je nach Combo-Stufe Texte von DOPPEL-BEUTE bis UNAUFHALTBAR! in einer Pill ueber dem HUD,  |
| [[ContextOfferHud]] | 391 | 3 | Overhaul 73: Kontext-Offer-Karte (CarryFull / UpgradeNudge), Duo-Challenge-Chip, Auto-Haul-Pop. Wird von Overh |
| [[CustomizationModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/StyleWindow. |
| [[DailyRewardModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/DailyWindow. |
| [[DroneFusionModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/DroneWindow. |
| [[IndexModal]] | 175 | 0 | Index-Fenster (Sammelbuch) mit Eintraegen fuer Mutationen (Normal bis Abyssal) und Titan-Kerne MK-I bis MK-IV, |
| [[LoadingCover]] | 242 | 0 | Ladebildschirm: Szenenbild, Titel-Schriftzug, Balken und ein Tipp. Deckt den Start ab, bis der Client bereit i |
| [[MainHud]] | 6683 | 16 | Haupt-HUD: baut Kampf-Status-Pillen (u. a. Monument-Prestige-Pille) und oeffnet die Modals (Shop, Trade, Skill |
| [[MinimapHud]] | 324 | 1 | Mini-Radar 132 px: zeigt Titan- und Dock-Punkte auf einer Karte mit 260 Studs Radius, Aktualisierung alle 0,1  |
| [[Overhaul72Hud]] | 325 | 4 | Overhaul 72: HUD-Teile ausserhalb MainHud.init() (200-Register-Limit): * TitanCannonChip ("TITAN CANNON: 15s") |
| [[QuestAndCodesModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/QuestWindow. |
| [[SeasonPassModal]] | 491 | 3 | Modal PASS und SCHMIEDE mit den Tabs Pass und Relikte; der Pass-Tab zeigt Season-XP und Stufe aus SeasonPassCo |
| [[SettingsModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/SettingsWindow. |
| [[ShopModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/ShopWindow. |
| [[SkillTreeModal]] | 11 | 0 | Duenne Huelle: das Fenster selbst steht in hud/SkillWindow. |
| [[ToastView]] | 113 | 0 | Bild-Huelle fuer die Toast-Meldung: haengt Rahmenbilder hinter den Text des vorhandenen Labels. Fehlt ein Bild |
| [[TradeModal]] | 617 | 2 | Client-Fenster TAUSCH und TEAM mit Tab-Leiste und Angebotsslots fuer den Handel (Funktion TradeModal.create). |
| [[UiKit]] | 685 | 0 | Phase E: das eine Bild-Kit. Fenster bauen Knoepfe, Rahmen, Karten, Slots, Balken und Symbole nur noch hier. Fe |
| [[UiKitDaten]] | 483 | 0 | Erzeugt von tools/ui_kit_daten.py. Nicht von Hand aendern. Name -> { Breite, Hoehe, links, rechts, oben, unten |
| [[UiTheme]] | 1320 | 0 | Zentrale UI-Werte: Farb-Tokens in COLORS (z.B. BG_VOID, ACCENT_GOLD), Radien, Strichstaerken sowie Sound-Lauts |
| [[VictoryPanel]] | 183 | 0 | Sieg-Tafel: erscheint, wenn der Boss-Rush gewonnen ist (Workspace-Attribut BossRushState = "Victory"). Gold-Hi |

## Server-Dienst (86)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[AchievementService]] | 289 | 2 | Verwaltet Erfolge und Titel: prueft Erfolgs-Bedingungen (Meilensteine, Rebirths, Skills, Relikte, Season-Stufe |
| [[AdminTestService]] | 1579 | 18 | Admin- und Test-Service fuer Live-QA; _isAuthorized erlaubt Studio sowie den Creator (User) und bindet viele G |
| [[AirshipDropService]] | 190 | 1 | Das Luftschiff wirft Pakete ab. Wer zuerst hinlaeuft, oeffnet es: alle in der Naehe bekommen Geld. |
| [[AnalyticsService]] | 360 | 2 | Overhaul 72: Freundschafts-Cache pro Paar (IsFriendsWith nur 1x je Paar/Session) + Join-Ankuendigung 1x je Paa |
| [[ArtDirectionService]] | 220 | 0 | O76 "Spielzeug-Schrottplatz am Sommertag": ein Farb-, Material- und Licht-Pass ueber die alte Welt. Uebergangs |
| [[AssetHydratorService]] | 81 | 0 | Laedt fehlende Assets per InsertService nach ReplicatedStorage.Assets, setzt Anker und Kollision, wendet PBR-M |
| [[AttackFx]] | 179 | 0 | Gemeinsame Angriffs-Effekte fuer Gegner: echtes Geschoss im Wurfbogen und Einschlag (Ring, Funken, Staub). Phy |
| [[BadgeAwardService]] | 135 | 0 | Vergibt die Abzeichen. Erster Schnitt und erster Ausbau werden am Spielstand abgelesen, so bekommen sie auch S |
| [[BonusCoinService]] | 87 | 0 | Goldmuenzen in der Luft (Riesenrad oben, ueber den Trampolinen): wer hinkommt, sammelt sie ein. Der Server pru |
| [[BoostService]] | 116 | 2 | Weltausbau W6: gibt Beschleuniger und Wachstumspakete aus. Derselbe Weg fuer echte Quittungen (MonetizationSer |
| [[BossRushService]] | 308 | 1 | Steuert den Boss-Rush-Modus mit den Zustaenden Idle, Active und Victory, Stufen mit Titan-Klassen MK3 bis MK5, |
| [[BossService]] | 1180 | 1 | Weltausbau W3: Bosse in eigenen Arenen. Daten in BossConfig. Ablauf: Spieler betritt die Arena -> Boss steigt  |
| [[BountyService]] | 198 | 1 | Kopfgeld-Service: setzt ueber dem Kopf gesuchter Spieler einen BillboardGui BountyTag mit BOUNTY: $n und pruef |
| [[CarryService]] | 838 | 4 | erst fallen sehen, dann zieht der Magnet; selbst verlorene Teile bleiben laenger liegen |
| [[CatapultService]] | 547 | 2 | Overhaul 72/74: Katapulte (Hub -> Pit/Rust Canyon, Rueckkehr-Pad Pit -> Hub). Keine Gameplay-Service-Requires  |
| [[CompanionDroneService]] | 438 | 3 | O76: klein, neben der Schulter und eher vorn, damit sie nicht vor der Kamera schwebt |
| [[ContextOfferService]] | 194 | 1 | Overhaul 73: Kontext-Offer-Engine (fair monetarisieren). Regeln: max. 1 Offer pro 90 s und Spieler, nie in den |
| [[CoopExtractionService]] | 135 | 2 | Koop-Synergie am Titan-Pit: zaehlt Spieler im Radius 34, ab 2 Spielern gibt es Multiplikator und Glueck-Bonus, |
| [[CoreCarrierService]] | 62 | 0 | ohne Raubzuege muss niemand den Traeger durch Waende sehen |
| [[CraftingService]] | 192 | 1 | Schmiedet Kerne: verschmilzt drei Kerne gleicher Mutation zu einem hoeherstufigen Kern, mit Rate-Limiter FuseC |
| [[CrewService]] | 280 | 3 | Verwaltet Crews (max. 3 Mitglieder) mit Rate-Limiter, zeigt ein CREW-Badge ueber dem Kopf und liefert einen Sq |
| [[CutRulesService]] | 179 | 0 | CUT_V2: die Regeln des Zerlegens. Alles entscheidet der Server: Schwachstelle, Hitze, Kombo und kritische Tref |
| [[DailyRewardService]] | 98 | 1 | Tagesbelohnung: Claim-Limiter, Serienzaehler 1 bis 7, Bargeld mit Serien-Bonus oder Streak-Kern ins Dock (sons |
| [[DataService]] | 696 | 0 | Speichert Spielerdaten im DataStore: Profil-Schema mit SCHEMA_VERSION 6, Sperr-Logik mit Autosave, Studio nutz |
| [[DevConsoleService]] | 1052 | 2 | Entwickler-Konsole (nur Besitzer): ein einziger Server-Eingang mit Aktionsliste. Jede Aktion: Besitzer-Pruefun |
| [[DockDefenseService]] | 347 | 2 | Baut pro Spieler ein Dock-Verteidigungs-Rig (Turret, Stolperlaser, Vault-Ringe) im Arena-Ordner auf und begren |
| [[DockService]] | 1472 | 3 | O76: Spielzeug-Docks auf der Insel (nur Optik) |
| [[DockSkinService]] | 116 | 1 | Dock-Skins: Remote BuyOrEquipDockSkin mit Limiter und Validierung, Kauf oder Ausruesten, und Einfaerben der Do |
| [[DockTrophyService]] | 766 | 1 | Verwaltet vier Trophaeen-Slots am Dock mit Titel, Farben und Asset-Namen; die Position folgt dem echten Dock-P |
| [[DockVisualProgressionService]] | 1246 | 2 | Zeigt die Dock-Stufen 1 bis 4 visuell pro Spieler (Titel DOCK STUFE n, Pulse-Effekte, Hype-Labels, Terminal-An |
| [[DroneFusionService]] | 364 | 1 | Drohnen-Fusion: Kopf definiert vier Drohnen-Stufen mit Kosten, Boni und Farben sowie die Station DroneFusionFo |
| [[DuoChallengeService]] | 221 | 2 | Overhaul 73: Duo-Challenge ("Schneidet zusammen"). Zwei Mates (Crew oder gleiche PartyId) treffen den Titan in |
| [[EmoteService]] | 77 | 1 | Server-Relay fuer Emotes: prueft die Emote-ID ueber DailyRewardConfig, ermittelt bei CoreFlex den staerksten K |
| [[EnemyService]] | 1555 | 1 | Weltausbau W2: Gegner der Zonen. Daten in EnemyConfig, Verhalten hier. Jede Art hat ein rotes Warnzeichen am B |
| [[ExoCutterVisualService]] | 619 | 0 | Visualisiert den Exo-Cutter in vier Stufen (Industrial Torch bis Apex Solar Slicer), die Stufe kommt aus dem U |
| [[ExoVisualService]] | 574 | 0 | Zeigt Exo-Rucksack-Packs am Charakter (vier Stufen mit Namen), angeheftet am Torso per WeldConstraint, Teile M |
| [[ExtractionRiskService]] | 675 | 3 | Extraktions-Pods in vier Zonen (Rost-Schlucht, Glut-Giesserei, Reaktor, Titan-Friedhof) mit Cash-Risiko, Inter |
| [[FinisherChainService]] | 93 | 1 | Verwaltet die Finisher-Kette: bis 5 Weakpoint-Treffer innerhalb 10 s, je Stapel +8 Prozent Crit und +6 Prozent |
| [[FoundryService]] | 378 | 1 | Giesserei: Seilbahn (ab zwei besiegten Titanen), Glutbrocken, Schmelzofen und Ausbrueche. |
| [[GadgetService]] | 387 | 3 | Gadgets: Kauf- und Nutzungs-Remotes mit Limitern und Cooldowns je Spieler; Greifhaken per Raycast und Impuls s |
| [[GearService]] | 152 | 3 | Weltausbau W4: Werkstatt. Der Server prueft Geld und Material, der Client zeigt nur an. |
| [[GoldScrewService]] | 87 | 1 | Versteckte Goldschrauben: der Server prueft die Naehe, jede zaehlt pro Spielstand einmal. |
| [[HarbourCrabService]] | 832 | 1 | Schrott-Krabbe: eigener Gegner in der Hafen-Arena. Erst Beine und Scheren abschneiden, dann den Panzer knacken |
| [[HarbourService]] | 213 | 1 | Spiel ohne Kampf im Schrotthafen: 3 Verstecke, Kletter-Parcours und zwei Roboter, die sagen, was noch fehlt. G |
| [[HoverboardService]] | 153 | 2 | Erstellt und schaltet ein Neon-Hoverboard am Charakter (Weld an HumanoidRootPart, Trails, PointLight), Toggle  |
| [[LeaderboardService]] | 632 | 0 | Top-Cash-Rangliste ueber OrderedDataStore (Studio nutzt Suffix _StudioTest) und Podest-Statuen fuer Raenge 1 b |
| [[MagnetService]] | 184 | 0 | O76 P4: Magnet. Abgeschnittene Teile fallen erst sichtbar, dann fliegen sie zum Spieler. |
| [[MonetizationService]] | 286 | 4 | Monetarisierung: prueft Paid-Random-Item-Policy und Gamepass-Besitz, bietet das Starter-Pack verzoegert an, st |
| [[MutationMasteryService]] | 125 | 0 | Zaehlt zerstoerte Mutationen (Verrostet bis Abyssal), ermittelt die Fuehrung und einen Bonus (max. 20 Prozent) |
| [[PbrMaterialService]] | 161 | 0 | Legt sechs MaterialVariants (Scrap-Varianten mit Texturen aus AsphaltPbrAssets) im MaterialService an oder akt |
| [[PetService]] | 208 | 3 | Weltausbau W7: Begleiter kaufen, fuettern, waehlen und das Sammel-Buch fuettern. Der Server prueft alles; der  |
| [[PlayerDataService]] | 640 | 3 | Verwaltet die Spieler-Sitzungen (Typ PlayerSession mit Bargeld, Rucksack, Upgrades, Dock-Index, Schilden, Comb |
| [[PlayerSettingsService]] | 71 | 1 | O76 D: laedt und speichert die Optionen eines Spielers. |
| [[PlaytimeGiftService]] | 99 | 0 | Geschenke fuer Spielzeit: nach 5, 10, 20, 30 und 45 Minuten Geld, ohne Knopf. Nur wer sich bewegt, sammelt Zei |
| [[QuestRotation]] | 33 | 0 | Tagesaufgaben und Wochenziel erneuern. Die Merker liegen als eigene Schluessel in questProgress, damit alte Sp |
| [[QuestService]] | 99 | 1 | Verwaltet Aufgaben mit Fortschritt (recordProgress), prueft das Ziel bei ClaimQuest und zahlt die Cash-Belohnu |
| [[RaidRewardService]] | 271 | 3 | Raid-Schadensrangliste mit Bonus 35/20/10 Prozent fuer Top 3, Summary-Text als Workspace-Attribut und Meilenst |
| [[RankStatService]] | 153 | 0 | Punktestand fuer die Roblox-Spielerliste (Reiter Here / Friends / Global). Zahl: besiegte Titanen (profile.tit |
| [[RebirthService]] | 144 | 1 | Wiedergeburt: Limiter fuer RequestRebirth, setzt einen Rang-Schild (BillboardGui RebirthRankTag) ueber dem Kop |
| [[RelicService]] | 143 | 2 | Relikte: CraftRelic kostet Cash und erzeugt ein zufaelliges Relikt (max. 40 im Inventar), EquipRelic ruestet a |
| [[SalvageService]] | 1525 | 14 | Zentraler Bergungs- und Schneid-Service: Cut-Limiter, Overdrive, Stagger und Execution, Synergie, Monument-Buf |
| [[ScrapOutfitService]] | 280 | 0 | Jede Figur traegt die bunte Schrottsammler-Kluft: Overall, Weste, Helm mit Lampe, Rucksack-Gestell. So geht ni |
| [[ScrapRainService]] | 179 | 1 | Goldregen: alle paar Minuten regnet es Goldzahnraeder rund um den Titan. Ankuendigung, langsamer Fall mit Leuc |
| [[ScrapSprinterService]] | 407 | 1 | Blechflitzer: eine goldene Aufzieh-Maus, die alle paar Minuten durch die Arena saust, vor Spielern wegrennt un |
| [[SeasonPassService]] | 103 | 1 | Saisonpass: Remote ClaimPassTier, nur mit Feature-Flag SEASON_PASS, mit Limiter und Validierung; vergibt je St |
| [[SecurityAudit]] | 152 | 0 | Phase 9: ein Flut-Client darf das Server-Log nicht fuellen. Die ersten 20, danach jede 100. |
| [[ServerBountyService]] | 538 | 3 | Server-Kopfgeld-Board mit vier Zielen (Weakpoints, Volatile Cargo, Zone-Wracks, Raid-Schaden), je 180 s Laufze |
| [[SkillTreeService]] | 146 | 2 | Verarbeitet die Remotes UnlockSkill und RespecSkills: prueft Skill-ID, Vorgaenger und Talentpunkte, speichert  |
| [[SupplyDropService]] | 236 | 1 | Versorgungsabwurf: Zufallspunkt im Ring 35 bis 75 Studs, Himmelsstrahl aus Neon-Pillar und Beam, Belohnung 500 |
| [[TeamGoalService]] | 148 | 1 | Server-Ziel: Alle schneiden gemeinsam Titan-Teile ab. Ist die Tafel voll, gibt es Goldregen und Geld fuer jede |
| [[TitanBossAttackService]] | 705 | 4 | Steuert Titan-Boss-Angriffe (SeismicSlam, SlagMortar, MagnetPulse, LaserSweep, Endgame-Angriffe) mit Telegraph |
| [[TitanCannonService]] | 383 | 2 | Overhaul 72 Pillar 2: Dropped Titan-Cannon (15s Super-Weapon). Requiret keine Gameplay-Services (Zyklus-Gesetz |
| [[TitanShieldService]] | 540 | 1 | Verwaltet drei Schild-Pylonen (Radius 44, je 120 HP) um den Titan, Schild-Break fuer 6 s, Belohnungen fuer Cas |
| [[TitanSpawnerService]] | 2004 | 11 | Kopf laedt TitanVisuals, Coop- und Mutations-Config und definiert vier Titan-Mutatoren (HOCHDRUCK, GEPANZERT,  |
| [[TitanVisuals]] | 695 | 0 | Neues Aussehen des Titans (Meshes aus tools/titan/titan_mk1.py, Vorlagen in ReplicatedStorage.Assets). Nur Opt |
| [[TitanWindowService]] | 100 | 1 | Overhaul 74: "Titan-Fenster" - alle ~12 Min ein 60-s-Serverevent ("TITAN WANKT"): Schnitte x1.3 (innerhalb des |
| [[ToolVisualService]] | 257 | 0 | Baut das Werkzeug in der Spielerhand (Teile per WeldConstraint an die Hand, Massless, CanQuery false); mit Fla |
| [[TradeService]] | 376 | 2 | Server-Handel zwischen Spielern: Anfragen, Angebote (Cash und Core-IDs), Lock, Countdown, Remote TradeUpdate u |
| [[TutorialService]] | 95 | 2 | Onboarding: setzt FTUE-Schritt-Attribute am Spieler, vergibt den Abschlussbonus einmalig, Remote SkipTutorial  |
| [[UpgradeService]] | 80 | 1 | BuyUpgrade-Handler: prueft die Upgrade-ID, zieht Cash ab, setzt die Stufe, aktualisiert Laufgeschwindigkeit un |
| [[WeatherService]] | 162 | 2 | Wetterzyklus alle 300 s mit drei Wetterlagen (Industrie-Abendrot, Neon-Smog Nacht, Ionen-Sturm) und deren Scha |
| [[WorldBuilderService]] | 10468 | 2 | Baut die Arena-Welt (Saeure-Pegel ACID, Sprungpads, Booster-Ringe, Zipline, Terminals mit Limitern); requires  |
| [[WorldEventService]] | 303 | 2 | Verwaltet Welt-Events (z. B. Blackout mit Kopflampen-SpotLights), sendet den Event-Status an Clients und setzt |
| [[WorldHazardBoundaryService]] | 430 | 1 | Die neue Inselwelt ist viel groesser als die alte Arena (Lageplan docs/o77/lageplan.md) |
| [[WorldPerfAuditService]] | 134 | 0 | Overhaul 72 Pillar 6: Top-N Heavy-Model Deko-Audit. Einmaliger Pass (nie in Heartbeat/RenderStepped). Nur Name |
| [[ZoneTravelService]] | 460 | 3 | Weltausbau W1: Inseln der Zonen aus WorldConfig, Seilbahn-Plaetze, Zugangs-Huerde und Beute. Zugang heute uebe |

## Server-Start (1)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[Server_Init]] | 221 | 0 | Server-Startskript: laedt Konfigs, Remotes und bindet die Server-Services aus dem Ordner services ein (gelesen |

## Server-Welt (12)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[FerrisWheel]] | 186 | 0 | Riesenrad auf der Schrottinsel: von weitem sichtbar, zum Mitfahren. Der Server baut nur; Drehen (SceneryContro |
| [[HubBuilder]] | 881 | 0 | O76 P3: die Stationen rund um den Startplatz als kleine Spielzeug-Haeuser. Jede ist an ihrer Silhouette erkenn |
| [[IslandBuilder]] | 272 | 0 | O76 P3: runde Schrottinsel mit Gelaender, hellem Weg und einem gemeinsamen Verkaufstrichter. Die alte Welt wir |
| [[IslandDecor]] | 371 | 0 | Deko und Tiefe fuer die Schrottinsel: Grashuegel, Schrottplatz, Baeume, kleine Nachbarinseln. Nur Optik aus ei |
| [[IslandDock]] | 528 | 0 | O76: Spielzeug-Dock. Legt eine Deko-Schicht auf das vorhandene Dock: gehoert sichtbar dem Spieler, waechst in  |
| [[IslandLandmarks]] | 245 | 0 | O76 Paket B2: grosse Fernziele hinter dem Titanen. Man sieht sie vom Start aus (Schrottkran, Raketenwrack, Rie |
| [[KenneyProps]] | 184 | 0 | Fertige Kleinmodelle von Kenney (CC0, siehe assets/kenney/LICENSE.txt). Eine hochgeladene Datei; jedes Teil he |
| [[LegacyWorld]] | 90 | 0 | O77 Paket 1: Auf der Insel liegt die alte Welt nicht mehr unsichtbar im Workspace, sondern geparkt in ServerSt |
| [[Playground]] | 134 | 0 | Spielplatz auf der Schrottinsel: drei Trampoline mit Muenzen in der Luft. Nur Aufbau; Huepfen macht das Geraet |
| [[SceneryKit]] | 383 | 0 | O76 Paket B2: Spielzeug-Natur fuer die Insel (Baeume, Felsen, Blumen, Wolken, Klippen). Nur Optik aus einfache |
| [[ScrapProps]] | 235 | 0 | Schrottplatz im Spielzeug-Stil: Foerderbaender, Rohre, Reifen, Kisten, Faesser, Zahnraeder. Alles bleibt neben |
| [[StationKit]] | 106 | 0 | O76 P3: gemeinsame Bausteine fuer Insel und Stationen |

## Server-Welt-Bereich (11)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[Giesserei]] | 416 | 0 | Gebiet 2 "Giesserei" (erste Fassung): Lavainsel mit Schmelzturm, Seilbahn zur Heimatinsel. Nur Optik und Plaet |
| [[HafenBauten]] | 232 | 0 | O77 Schrotthafen: Containerlager, Lagerhalle, Hafenamt, Wasserturm, Tanks und das Ladeband. Jedes Gebaeude ist |
| [[HafenGrund]] | 242 | 0 | O77 Schrotthafen: Deckboden, Wege, Titan-Arena, Kaikante, Hafenbecken und Felsunterbau. |
| [[HafenKit]] | 204 | 0 | O77 Schrotthafen: gemeinsame Bausteine. Ortsangaben sind relativ zur Hafenmitte, x nach rechts, y ueber dem Bo |
| [[HafenKraene]] | 267 | 0 | O77 Schrotthafen: grosser Hafenkran (Wahrzeichen), Magnetkran mit Autostapel, Leuchtturm und Anker-Denkmal (dr |
| [[HafenKram]] | 443 | 0 | O77 Schrotthafen: kleine Hafendinge, die den Platz fuellen. |
| [[HafenPier]] | 233 | 0 | O77 Schrotthafen: Pier von der Heimatinsel zum Hafen mit zwei Foerderbaendern (Abkuerzung in beide Richtungen) |
| [[HafenSee]] | 227 | 0 | O77 Schrotthafen: Schiffe, Bojen, Ruderboote, Moewen und Rauch. |
| [[HafenSpiel]] | 154 | 0 | O77 Schrotthafen: Kletter-Parcours, drei Geheimnisse und zwei Roboter. Noch ohne Belohnung; die Spiellogik fin |
| [[Schrotthafen]] | 39 | 0 | O77 Gebiet 1 "Schrotthafen": Massstab fuer alle weiteren Gebiete. Mitte (0, 0.75, -520), Radius 150, Pier von  |
| [[ZoneIsland]] | 805 | 0 | Weltausbau W1: Inseln fuer Zonen aus WorldConfig (Zahnrad-Wueste, Saeure-Suempfe). Nur Optik und Plaetze; Reis |

## Shared-Hilfsmodul (4)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[EnemyAnimRig]] | 150 | 0 | Abspiel-Bausteine fuer Gegner-Animationen aus Claude-Design-Modellen (Daten: config/EnemyClips/<Id>). Server:  |
| [[RateLimiter]] | 58 | 0 | Shared Token-Bucket-Rate-Limiter mit new(maxTokens, refillPerSecond), consume(key, cost) und clear(key) auf Ba |
| [[SafeLoop]] | 16 | 0 | Ein Fehler in einer Dauerschleife soll sie nicht fuer immer beenden: melden, kurz warten, beim naechsten Durch |
| [[Trove]] | 54 | 0 | Hilfsklasse Trove: sammelt Instanzen, Verbindungen und Funktionen und raeumt sie per Clean oder Destroy wieder |

## Shared-Netzwerk (1)
| Modul | Zeilen | Remotes | Zweck |
|---|---|---|---|
| [[Remotes]] | 632 | 0 | Gemeinsame Typ-Definitionen fuer Spielerstand, Carried-Items, Quests, Relikte, Emote- und Welt-Event-Payloads; |

Siehe auch: [[Gesetze_Uebersicht]], [[Systemkarte]], [[00_Dashboard]], [[00_Regeln]], [[Beleg_Welle2_Stichproben]]
