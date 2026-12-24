---
type: moc
status: aktuell
beweisstufe: D
bereich: konfig
tags: [moc, konfig]
aliases: [Konfig-Atlas]
quelle: src/shared/config
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Konfig Uebersicht

TL;DR: Jede Konfigurationsdatei unter `src/shared/config` mit Zweck, Zeilen und den erkannten Zahlen und Schaltern samt Zeile. Alle Schalter an einem Ort: [[Schalter_Atlas]]. Die Inhalts-Tabellen (Gegner, Bosse, Titanen) werden in Welle 4 je Eintrag ausgewertet.

| Konfig | Zeilen | Skalare | Zweck |
|---|---|---|---|
| [[AchievementConfig]] | 191 | 56 | Erfolgs-Definitionen mit Titel, Geld- und Skillpunkt-Belohnung sowie optionalem Stufen-Zaehler (counter, need) |
| [[AirshipPath]] | 22 | 3 | Flugbahn des Luftschiffs als Kreis um die Insel. Server und Client rechnen mit derselben Serverzeit. |
| [[AsphaltAudioAssets]] | 104 | 20 | Ordnet Asphalt-Audio-Schluesseln fertige Roblox-Sound-IDs zu. |
| [[AsphaltPbrAssets]] | 532 | 498 | Ordnet Asphalt-Materialien PBR-Texturen (Color, Metalness, Normal, Roughness) zu. Erlaubt laut Gesetz 2 (White |
| [[AssetRegistry]] | 604 | 189 | Registry der Modellnamen aus ReplicatedStorage.Assets. Prueft, ob ein Asset vorhanden ist. |
| [[Badges]] | 10 | 5 | Roblox-Abzeichen-Nummern des Spiels. 0 bedeutet nicht angelegt und wird uebersprungen. |
| [[BoostConfig]] | 104 | 36 | Zeit-Beschleuniger (2x Geld oder Schnitt) und Wachstumspakete. |
| [[BossConfig]] | 607 | 271 | Daten der Bosse (Zonen, HP, Angriffe, Beute, Phasen). Verhalten liegt in BossService. |
| [[BossPhaseConfig]] | 71 | 21 | Drei Kampfphasen der Bosse mit Schwelle, Angriffstempo und Schildknoten-Faktor. |
| [[CoopEventConfig]] | 60 | 19 | Team-Ziele fuer Koop-Events, Synergie-Faktor je Squadgroesse und Banner-Text fuer seltene Titanen. |
| [[DailyRewardConfig]] | 99 | 42 | Tagesbelohnungen fuer die Anmeldeserie mit Geld-Betrag und Texten. |
| [[DockSkinConfig]] | 66 | 30 | Farbdesigns (Skins) fuer das Dock mit Preis und Farben. |
| [[EconomyConfig]] | 102 | 22 | Wirtschaftswerte: Zonen-Profile, Soft- und Hard-Cap fuer Multiplikatoren, Verlust bei KO. |
| [[EnemyConfig]] | 1233 | 801 | Daten aller Gegnerarten (Aussehen, Verhalten, Schaden, Beute, Belohnung). Verhalten liegt im EnemyService. |
| [[FbxAssetIds]] | 198 | 189 | Automatisch erzeugte Zuordnung Modellname zu FBX-Asset-ID. Nicht von Hand aendern. |
| [[FeatureFlags]] | 37 | 19 | Schalter fuer Systeme und neue Features (true = an, false = aus). Nichts wird geloescht. |
| [[GadgetConfig]] | 198 | 81 | Gadgets, Verteidigungen und Quests des Spielers mit Kosten, Abklingzeit und Reichweite. |
| [[GameInfo]] | 13 | 2 | Name und Version des Spiels. |
| [[GearConfig]] | 177 | 69 | Ausruestung (Klinge, Rucksack-Gurt usw.) und Material. |
| [[GoldScrews]] | 46 | 3 | Zehn versteckte Goldschrauben mit Orten, Belohnung und Roboter-Freund-Stufen. |
| [[Monetization]] | 166 | 74 | Robux-Angebote: Gamepaesse, Entwicklerprodukte, Multiplikatoren, Promo-Codes. |
| [[MutationConfig]] | 223 | 30 | Die fuenf Mutationen (Normal, Verrostet, Ueberladen, Radioaktiv, Abyssal) mit Multiplikator, Gewicht und Farbe |
| [[OnboardingConfig]] | 62 | 21 | Einfuehrung (FTUE) mit vier Schritten, Startbonus und Streak-Bonus nach Tagen. |
| [[Overhaul72Config]] | 98 | 24 | Gemeinsame Werte fuer Katapult, Titan-Kanone, Freundes-Bonus, Drohnen-Haul, Pitch-Zufall und Perf-Audit. |
| [[Overhaul73Config]] | 105 | 30 | Live-Haertung: Cut-Multiplikator-Deckel, Rueckerstattung, Katapult-Verweilzeit, Audio-Mix, Perf-Budgets, Drohn |
| [[Overhaul74Config]] | 115 | 32 | Katapult 2.0: Ziele, Rueckkehr-Pad, Flugbogen, Perfect Landing, Titan-Fenster, Assist- und Einladungs-Bonus. |
| [[PetConfig]] | 199 | 1 | Begleiter mit Stat, Preis und Material. |
| [[RelicConfig]] | 123 | 34 | Relikte mit Perk-Typ und Wert, Craft-Kosten und Ausruestungs-Limit. |
| [[SeasonPassConfig]] | 79 | 1 | Saison-Pass mit 30 Stufen, XP-Kurve und Belohnungen. |
| [[SettingsConfig]] | 46 | 11 | Optionen mit Standardwerten (Ton, Musik, Sparmodus, Kamera-Wackeln, Trefferzahlen, Drohnen, Bewegung, Sprache) |
| [[SkillTreeConfig]] | 195 | 83 | Skillbaum mit drei Pfaden, Respec-Kosten und zehn Wiedergeburts-Stufen. |
| [[Sounds]] | 161 | 74 | Zuordnung von Sound-Schluesseln zu Sound-IDs mit Lautstaerke, Tonhoehe und Streuung; IDs ueber AsphaltAudioAss |
| [[TitanConfig]] | 804 | 519 | Titan-Daten: Klassen mit Werten, Bruchgruppen, Kern, Schnitt-Reichweite und Dock-Winkel. |
| [[ToolTiers]] | 74 | 40 | Aussehen und Werte der Schneidewerkzeug-Stufen (Farben, Lauflaenge, Zusatzteile). |
| [[Translations]] | 1736 | 819 | Uebersetzungen deutscher Spieltexte ins Englische. |
| [[Unlocks]] | 88 | 24 | Regelt, welche Menues und Stationen wann freigeschaltet werden, mit Hinweistexten fuer gesperrte Kacheln. |
| [[Upgrades]] | 158 | 25 | Die fuenf Spieler-Upgrades (Staerke, Tragkraft, Tempo, Dock-Schild, Magnet) mit Stufenwerten und Kosten. |
| [[WorldConfig]] | 459 | 201 | Welt-Zonen (Inseln): Zugang, Reisemittel, Stimmung und Geld-Multiplikator je Zone. Nur Daten. |
| [[WorldEventConfig]] | 290 | 170 | Zeitabstaende und Dauer von Ereignissen sowie deren Geld-, Schaden- und Regen-Werte. |

Siehe auch: [[Systeme_Uebersicht]], [[Gesetze_Uebersicht]], [[00_Dashboard]], [[00_Regeln]], [[Beleg_Welle3_Stichproben]]
