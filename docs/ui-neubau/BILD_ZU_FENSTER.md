# Bild zu Fenster zu Datei (REF_UI, 23.12.2026)

Zuordnung aller 84 REF_UI-Bilder zu Fenstern und Dateien in `src/client`. Stand `vorhanden` heisst: Es gibt die Datei (aus `ls` und `grep` gelesen, Stufe D); ob sie dem Bild gleicht, ist nicht gemessen. Gesetze: nichts in `MainHud.init()`, nur Modul-Helfer darueber; Symbole sind gezeichnete Bilder, nie Zeichen.

| Nr | Bildname | Fenster | Datei | Stand | Hinweis |
|---|---|---|---|---|---|
| 006 | 006_Hauptmenue_Handy_EN | Hauptmenue Handy | src/client/ui/hud/StartHud.luau | teilweise vorhanden | Mehr-Menue Kacheln gegen 255 abgleichen |
| 008 | 008_Karte_Fenster_Handy_EN | Karte | src/client/ui/hud/ZoneMapWindow.luau | umgesetzt (laut NACHBAU_AUS_REFERENZEN) | Kartentitel-Leiste abgleichen |
| 018 | 018_Erste5min_01_Ankunft_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 019 | 019_Erste5min_02_Titanfall_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 020 | 020_Erste5min_03_ErsterSchnitt_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 021 | 021_Erste5min_04_Beute_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 022 | 022_Erste5min_05_RucksackVoll_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 023 | 023_Erste5min_06_Verkaufen_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 024 | 024_Erste5min_07_SchnellKauf_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 025 | 025_Erste5min_08_Werkstatt_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 026 | 026_Erste5min_09_LevelUp_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 027 | 027_Erste5min_10_Blechflitzer_EN | Erste fuenf Minuten (zehn Schritte) | src/client/controllers/FtueGuideController.luau, TutorialController.luau | Ablauf vorhanden | Bilder 018 bis 027 gegen die echten Schritte legen; Figur in 018 bis 028 uneinheitlich (M-0675 ff.) |
| 028 | 028_HUD_Ruhe_KleinHandy_EN | HUD in Ruhe (Handy und Tablet/PC) | src/client/ui/hud/StartHud.luau, MainHud.luau | umgesetzt, Feinabgleich offen | MainHud: nur Modul-Helfer oberhalb init() |
| 029 | 029_HUD_Ruhe_Tablet_PC_EN | HUD in Ruhe (Handy und Tablet/PC) | src/client/ui/hud/StartHud.luau, MainHud.luau | umgesetzt, Feinabgleich offen | MainHud: nur Modul-Helfer oberhalb init() |
| 030 | 030_Ladebild_Schrottinsel_EN | Ladebild | src/client/ui/LoadingCover.luau | vorhanden | Bild 312 liefert die Hinweisbilder |
| 047 | 047_Ladebilder_Gebiete_EN | Ladebild | src/client/ui/LoadingCover.luau | vorhanden | Bild 312 liefert die Hinweisbilder |
| 062 | 062_Teamziel_Tafel_EN | Teamziel-Tafel in der Welt | src/server/services/TeamGoalService.luau (Welt), SignController.luau | teilweise | Text im Bild gewollt (EN), Zahlen aus dem Dienst |
| 066 | 066_Gebietsschilder_EN | Gebietsschilder | src/client/controllers/SignController.luau | vorhanden | Namen nach Zonenliste, nicht aus dem Bild |
| 067 | 067_Pfeile_Wegweiser | Wegweiser und Boden-Markierungen | src/client/controllers/GoalArrows.luau, DockMarkerController.luau | vorhanden |  |
| 095 | 095_Titan_Leiste_EN | Boss- und Titan-Lebensleiste | src/client/controllers/BossBarController.luau | vorhanden | Bild 147 Handy-Bossleiste als Vorbild |
| 106 | 106_Buch_Gegner_EN | Buch: Gegner, Sammlung, Kerne, Farben, Dossier-Karte | src/client/ui/IndexModal.luau, src/client/ui/hud/IndexWindow.luau, CollectionController.luau | vorhanden | 307: drei Kartenzustaende (unbekannt, entdeckt, gold) als Vorlage |
| 108 | 108_Teile_Sammlung_EN | Buch: Gegner, Sammlung, Kerne, Farben, Dossier-Karte | src/client/ui/IndexModal.luau, src/client/ui/hud/IndexWindow.luau, CollectionController.luau | vorhanden | 307: drei Kartenzustaende (unbekannt, entdeckt, gold) als Vorlage |
| 109 | 109_Titan_Regen_EN | Ansagen, Titan-Regen, Stufenaufstieg | src/client/controllers/AnnounceBanner.luau, LevelUpController.luau | vorhanden |  |
| 147 | 147_Boss_Leiste_EN | Boss- und Titan-Lebensleiste | src/client/controllers/BossBarController.luau | vorhanden | Bild 147 Handy-Bossleiste als Vorbild |
| 148 | 148_Boss_Besiegt_EN | Boss besiegt, Boss-Beute | src/client/ui/VictoryPanel.luau | vorhanden |  |
| 149 | 149_Boss_Beute_EN | Boss besiegt, Boss-Beute | src/client/ui/VictoryPanel.luau | vorhanden |  |
| 172 | 172_Begleiter_Seltenheit | Begleiter: Seltenheit, Fenster, Level-Up | src/client/controllers/CompanionController.luau | kein eigenes Fenster | neu: src/client/ui/hud/CompanionWindow.luau; Zahni in 172/177/178 weicht von Bogen 162 ab (M-0680) |
| 177 | 177_Begleiter_Fenster_EN | Begleiter: Seltenheit, Fenster, Level-Up | src/client/controllers/CompanionController.luau | kein eigenes Fenster | neu: src/client/ui/hud/CompanionWindow.luau; Zahni in 172/177/178 weicht von Bogen 162 ab (M-0680) |
| 178 | 178_Begleiter_LevelUp_EN | Begleiter: Seltenheit, Fenster, Level-Up | src/client/controllers/CompanionController.luau | kein eigenes Fenster | neu: src/client/ui/hud/CompanionWindow.luau; Zahni in 172/177/178 weicht von Bogen 162 ab (M-0680) |
| 183 | 183_Rahmen_Atlas | Rahmen-Atlas Seltenheit | src/client/ui/UiKit.luau, hud/WindowKit.luau | teilweise |  |
| 221 | _221_UI_EN | Klangplan Oberflaeche | src/client/controllers/AudioEngineController.luau | kein Bild noetig | Datenblatt, unbrauchbar als Bildvorlage |
| 227 | 227_Emote_Rad_EN | Emote-Rad | src/client/controllers/EmoteController.luau | vorhanden |  |
| 228 | 228_LowEffekt_Vergleich_EN | Optionen: Ton, Grafik, Sprache, Low-Effekt-Vergleich | src/client/ui/hud/SettingsWindow.luau, LanguageController.luau | vorhanden | LowVfxMode laut Gesetz 7 |
| 229 | 229_Fotomodus_EN | Fotomodus | (keine) | neu | nur falls gewollt; kein Auftrag |
| 231 | 231_Shop_Werkzeuge_EN | Shop: Werkzeuge, Eier, Style, Spezial; Geraete-Pruefbogen; Handy-Shop | src/client/ui/hud/ShopWindow.luau, ShopModal.luau | vorhanden | 288: grosse Tippflaechen als Handy-Vorlage; 269 Pruefbogen fuer Skill rbx-device-simulator |
| 232 | 232_Shop_Boosts_EN | Shop: Boosts | src/client/ui/hud/BoostPage.luau | vorhanden |  |
| 233 | 233_Shop_Eier_EN | Shop: Werkzeuge, Eier, Style, Spezial; Geraete-Pruefbogen; Handy-Shop | src/client/ui/hud/ShopWindow.luau, ShopModal.luau | vorhanden | 288: grosse Tippflaechen als Handy-Vorlage; 269 Pruefbogen fuer Skill rbx-device-simulator |
| 234 | 234_Shop_Style_EN | Shop: Werkzeuge, Eier, Style, Spezial; Geraete-Pruefbogen; Handy-Shop | src/client/ui/hud/ShopWindow.luau, ShopModal.luau | vorhanden | 288: grosse Tippflaechen als Handy-Vorlage; 269 Pruefbogen fuer Skill rbx-device-simulator |
| 235 | 235_Shop_Spezial_EN | Shop: Werkzeuge, Eier, Style, Spezial; Geraete-Pruefbogen; Handy-Shop | src/client/ui/hud/ShopWindow.luau, ShopModal.luau | vorhanden | 288: grosse Tippflaechen als Handy-Vorlage; 269 Pruefbogen fuer Skill rbx-device-simulator |
| 236 | 236_Aufgaben_Taeglich_EN | Aufgaben taeglich und woechentlich | src/client/ui/hud/QuestWindow.luau | vorhanden |  |
| 237 | 237_Aufgaben_Woechentlich_EN | Aufgaben taeglich und woechentlich | src/client/ui/hud/QuestWindow.luau | vorhanden |  |
| 238 | 238_Talente_EN | Talente | src/client/ui/hud/SkillWindow.luau | vorhanden |  |
| 239 | 239_Talente_Detail_EN | Talente | src/client/ui/hud/SkillWindow.luau | vorhanden |  |
| 240 | 240_Optionen_Ton_EN | Optionen: Ton, Grafik, Sprache, Low-Effekt-Vergleich | src/client/ui/hud/SettingsWindow.luau, LanguageController.luau | vorhanden | LowVfxMode laut Gesetz 7 |
| 241 | 241_Optionen_Grafik_EN | Optionen: Ton, Grafik, Sprache, Low-Effekt-Vergleich | src/client/ui/hud/SettingsWindow.luau, LanguageController.luau | vorhanden | LowVfxMode laut Gesetz 7 |
| 242 | 242_Optionen_Sprache_EN | Optionen: Ton, Grafik, Sprache, Low-Effekt-Vergleich | src/client/ui/hud/SettingsWindow.luau, LanguageController.luau | vorhanden | LowVfxMode laut Gesetz 7 |
| 243 | 243_Tagesgeschenk_EN | Tagesgeschenk und Serie | src/client/ui/hud/DailyWindow.luau | vorhanden |  |
| 244 | 244_Tagesgeschenk_Streak_EN | Tagesgeschenk und Serie | src/client/ui/hud/DailyWindow.luau | vorhanden |  |
| 245 | 245_Sammlung_Kerne_EN | Buch: Gegner, Sammlung, Kerne, Farben, Dossier-Karte | src/client/ui/IndexModal.luau, src/client/ui/hud/IndexWindow.luau, CollectionController.luau | vorhanden | 307: drei Kartenzustaende (unbekannt, entdeckt, gold) als Vorlage |
| 246 | 246_Sammlung_Farben_EN | Buch: Gegner, Sammlung, Kerne, Farben, Dossier-Karte | src/client/ui/IndexModal.luau, src/client/ui/hud/IndexWindow.luau, CollectionController.luau | vorhanden | 307: drei Kartenzustaende (unbekannt, entdeckt, gold) als Vorlage |
| 247 | 247_Style_EN | Style und Namensschilder | src/client/ui/hud/StyleWindow.luau, CustomizationModal.luau | vorhanden |  |
| 248 | 248_Drohnen_EN | Drohnen | src/client/ui/hud/DroneWindow.luau, DroneFusionModal.luau | vorhanden |  |
| 249 | 249_Rangliste_EN | Rangliste und Rang-Abzeichen | src/server/services/LeaderboardService.luau (Daten) | kein Fenster | neu: src/client/ui/hud/LeaderboardWindow.luau |
| 250 | 250_Rang_Abzeichen_EN | Rangliste und Rang-Abzeichen | src/server/services/LeaderboardService.luau (Daten) | kein Fenster | neu: src/client/ui/hud/LeaderboardWindow.luau |
| 251 | 251_Freunde_EN | Freunde und Teamziel-Fenster | (Teamziel: TeamGoalService) | kein Fenster | neu: FriendsWindow, TeamGoalWindow |
| 252 | 252_Teamziel_EN | Freunde und Teamziel-Fenster | (Teamziel: TeamGoalService) | kein Fenster | neu: FriendsWindow, TeamGoalWindow |
| 253 | 253_Handel_EN | Handel | src/client/ui/TradeModal.luau | vorhanden |  |
| 254 | 254_Dev_Konsole_EN | Entwickler-Konsole | src/client/ui/hud/DevConsoleWindow.luau | vorhanden | nur intern |
| 255 | 255_Mehr_Menue_EN | Mehr-Menue | src/client/ui/hud/StartHud.luau | teilweise | neun Kacheln |
| 256 | 256_Mengen_Eingabe_EN | Mengen-Eingabe und Extremfaelle | src/client/ui/UiKit.luau | neu als Bauteil | Extremfaelle als Testfall fuer lange Namen |
| 257 | 257_Popup_Info_EN | Hinweis-Popup und Toasts | src/client/controllers/PopupQueue.luau, src/client/ui/ToastView.luau | vorhanden |  |
| 258 | 258_Toasts_EN | Hinweis-Popup und Toasts | src/client/controllers/PopupQueue.luau, src/client/ui/ToastView.luau | vorhanden |  |
| 259 | 259_Ansagen_EN | Ansagen, Titan-Regen, Stufenaufstieg | src/client/controllers/AnnounceBanner.luau, LevelUpController.luau | vorhanden |  |
| 260 | 260_LevelUp_Belohnung_EN | Ansagen, Titan-Regen, Stufenaufstieg | src/client/controllers/AnnounceBanner.luau, LevelUpController.luau | vorhanden |  |
| 261 | 261_Statistik_EN | Statistik, Erfolge, Spielstand, Verbindung, Wartung, Update | (keine) | kein Fenster | neu; Verbindung und Wartung als einfache Hinweisfenster zuerst |
| 262 | 262_Erfolge_EN | Statistik, Erfolge, Spielstand, Verbindung, Wartung, Update | (keine) | kein Fenster | neu; Verbindung und Wartung als einfache Hinweisfenster zuerst |
| 263 | 263_Titel_Namensschilder_EN | Style und Namensschilder | src/client/ui/hud/StyleWindow.luau, CustomizationModal.luau | vorhanden |  |
| 264 | 264_Spielstand_EN | Statistik, Erfolge, Spielstand, Verbindung, Wartung, Update | (keine) | kein Fenster | neu; Verbindung und Wartung als einfache Hinweisfenster zuerst |
| 265 | 265_Verbindung_EN | Statistik, Erfolge, Spielstand, Verbindung, Wartung, Update | (keine) | kein Fenster | neu; Verbindung und Wartung als einfache Hinweisfenster zuerst |
| 266 | 266_Wartung_EN | Statistik, Erfolge, Spielstand, Verbindung, Wartung, Update | (keine) | kein Fenster | neu; Verbindung und Wartung als einfache Hinweisfenster zuerst |
| 267 | 267_Extremfaelle_EN | Mengen-Eingabe und Extremfaelle | src/client/ui/UiKit.luau | neu als Bauteil | Extremfaelle als Testfall fuer lange Namen |
| 268 | 268_Update_EN | Statistik, Erfolge, Spielstand, Verbindung, Wartung, Update | (keine) | kein Fenster | neu; Verbindung und Wartung als einfache Hinweisfenster zuerst |
| 269 | 269_Shop_Geraete_EN | Shop: Werkzeuge, Eier, Style, Spezial; Geraete-Pruefbogen; Handy-Shop | src/client/ui/hud/ShopWindow.luau, ShopModal.luau | vorhanden | 288: grosse Tippflaechen als Handy-Vorlage; 269 Pruefbogen fuer Skill rbx-device-simulator |
| 270 | 270_Kontaktbogen_Fenster | Kontaktbogen Fenster | docs/ui-neubau/RANGLISTE.md | Uebersicht |  |
| 286 | 286_Zustaende_leer_gesperrt_fehler | Zustaende Knopf, Karte, Zaehler | src/client/ui/UiKit.luau | teilweise | fuenf Zustaende als Standard |
| 287 | 287_Handy_HUD_Kampf_Querformat | Handy-HUD im Kampf | src/client/ui/MainHud.luau | teilweise | Daumenzonen messen |
| 288 | 288_Handy_Fenster_Shop_Querformat | Shop: Werkzeuge, Eier, Style, Spezial; Geraete-Pruefbogen; Handy-Shop | src/client/ui/hud/ShopWindow.luau, ShopModal.luau | vorhanden | 288: grosse Tippflaechen als Handy-Vorlage; 269 Pruefbogen fuer Skill rbx-device-simulator |
| 289 | 289_Icon_Raster_Werkzeuge_Ressourcen | Icon-Raster Werkzeuge, Ressourcen, Reiter | src/client/ui/hud/ShopIcons.luau | teilweise | Symbole nur als gezeichnete Bilder; 290 mit Gesichtern: Neuauftrag |
| 290 | 290_Icon_Raster_Reiter_Status | Icon-Raster Werkzeuge, Ressourcen, Reiter | src/client/ui/hud/ShopIcons.luau | teilweise | Symbole nur als gezeichnete Bilder; 290 mit Gesichtern: Neuauftrag |
| 294 | 294_Ladebildschirm_Boss | Ladebild Boss-Arena | src/client/ui/LoadingCover.luau, BossCinematicController.luau | neu |  |
| 300 | 300_Level_Up_Zeremonie_Figur | Level-Up-Zeremonie | src/client/controllers/LevelUpController.luau | vorhanden |  |
| 305 | 305_Gegnerleiste_Typfarben_Elite | Gegner-Lebensleisten je Typ | src/server/services/EnemyService.luau (Anzeige) | teilweise | Schild als duenner Ueberzug (Fehler in 305) |
| 307 | 307_Dossier_Karte_Gegner_Entdeckt_Unbekannt | Buch: Gegner, Sammlung, Kerne, Farben, Dossier-Karte | src/client/ui/IndexModal.luau, src/client/ui/hud/IndexWindow.luau, CollectionController.luau | vorhanden | 307: drei Kartenzustaende (unbekannt, entdeckt, gold) als Vorlage |
| 311 | 311_Tutorial_Zeiger_und_Tippringe | Tutorial-Zeiger und Tippringe | src/client/controllers/TutorialController.luau | neu als Bauteil | eigene Hand statt weisser Handschuhe (M-0679) |
| 312 | 312_Ladehinweis_Bilder | Ladehinweis-Bilder | src/client/ui/LoadingCover.luau | neu | Text nur im Code |
