# ZUORDNUNG: Spiel-Bildschirm zu Referenz (Stand 25.12.2026, Beweis D: Dateinamen und Referenzen gelesen)

Quelle der Spiel-Fenster: src/client/ui und src/client/ui/hud. Referenz-Kuerzel: P1 bis P6 = 001 slide_01 bis slide_06, R01 bis R30 = 00 Zelle 01 bis 30.

| Spiel-Datei | Bildschirm | Referenz | Status |
|---|---|---|---|
| MainHud.luau, hud/StartHud.luau | Haupt-HUD (Anzeigen, Tabs, Kacheln, XP, Geld) | P1 (Rahmen aller Dauerteile), alle R (Dauerteile) | direkt |
| hud/ShopWindow.luau, ShopModal.luau | Shop | P1, P6, R06 bis R10 | direkt |
| hud/DailyWindow.luau, DailyRewardModal.luau | Taegliche Belohnung | P2, R02 | direkt |
| hud/IndexWindow.luau, IndexModal.luau | Index/Sammlung | P3, R12 | direkt |
| SeasonPassModal.luau | Season Pass | P4, R18 | direkt |
| hud/StarterPackWindow.luau, ContextOfferHud.luau | Starter-Pack, Angebote | P1 (Starter Pack Karte), R05 | direkt |
| QuestAndCodesModal.luau, hud/QuestWindow.luau | Aufgaben und Codes | R27, R15, R01 | abgeleitet fuer Aufgaben |
| hud/SettingsWindow.luau, SettingsModal.luau | Einstellungen | R29 | direkt |
| TradeModal.luau | Handel | R16 | direkt |
| DroneFusionModal.luau, hud/DroneWindow.luau | Drohnen-Fusion | R13 | direkt |
| SkillTreeModal.luau, hud/SkillWindow.luau | Fertigkeiten | R04 (Upgrades), R21 bis R23 | abgeleitet |
| CustomizationModal.luau, hud/StyleWindow.luau | Aussehen | R25 (Base Skins) | direkt |
| hud/ZoneMapWindow.luau, MinimapHud.luau | Karte | R19 (Teleport) | abgeleitet |
| hud/BoostPage.luau | Boosts | P1 (X2-Plaketten), R06 bis R10 | direkt |
| hud/NextGoalPill.luau, ChipStack.luau | Ziel-Pille, Chips | P1 (Geld-Anzeige, Pillen) | abgeleitet |
| VictoryPanel.luau | Sieg/Beute | R26 (Offline Earnings), P2 (Tag 7 Regenbogen) | abgeleitet |
| ToastView.luau, ActionFeedHud.luau | Toasts, Meldungen | R20 (Dialog), R28 | abgeleitet |
| ComboBannerHud.luau | Kombo-Banner | keine | **LUECKE**, aus Stil abgeleitet |
| Overhaul72Hud.luau | Kampf-HUD (Leisten, Herzen, Boss) | keine (P1 nur Leisten XP) | **LUECKE**, Leisten aus P1, Rest abgeleitet |
| LoadingCover.luau | Ladebild | keine | **LUECKE** |
| hud/DevConsoleWindow.luau | Entwickler-Konsole | R30 | direkt (nur fuer Entwickler) |

Wichtig: Die Referenzen zeigen ein Sammel-/Shop-Spiel. SCRAP TITAN hat ein Kampf-HUD (Gegnerleiste, Herzen, Schild, Fahigkeiten, Schnitt-Knopf), das es in beiden Ordnern nicht gibt. Das ist die groesste Luecke und wird komplett aus dem Stil abgeleitet (Beweis D, Pruefung offen).
