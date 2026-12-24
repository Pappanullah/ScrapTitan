---
type: beleg
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 2]
quelle: Skriptlesung von src/ am 24.12.2026, Studio-Messung (Server-Ansicht, Play)
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 2

TL;DR: Systeme und Remotes wurden per Skript aus dem Code gelesen (Stufe D), 73 Zweck-Saetze von drei Lese-Agenten ergaenzt. 14 von 73 Saetzen und 10 von 94 Remote-Richtungen habe ich selbst gegen den Code geprueft: alle 24 stimmen. Ein echter Befund: `OpenContractBoard`.

## Methode
- Skript liest je Datei: Zeilen, `require`-Namen, `Remotes.get("X")` mit Folgeaufruf (`FireClient`, `OnServerEvent` usw.), Sicherheits-Bausteine, Schalter. Fehler im ersten Lauf (Dateiname um ein Zeichen gekuerzt) wurde gefunden und behoben, danach neu erzeugt.
- Zweck-Saetze: 122 aus Kopfkommentaren der Dateien, 73 von Lese-Agenten (Bericht ist Datenquelle, nicht Wahrheit).
- Grenze: Sicherheits-Angaben gelten je Datei, nicht je Remote. Remotes, die ueber Variablen oder Schleifen angesprochen werden, haben "Richtung nicht ermittelt" (HazardDeathFx, DroneFusionFx).

## Stichprobe Zweck-Saetze (14 von 73, alle richtig)
CrewService (max. 3), TitanShieldService (Radius 44, 120 HP), WeatherService (300 s), SupplyDropService (35 bis 75, 500 Bargeld, 40 XP, 90 s), SprintController (100, 35, 2,2 s), RaidRewardService (35/20/10), FinisherChainService (10 s, 8 und 6 Prozent), CoopExtractionService (34), MinimapHud (132, 260, 0,1 s), ActionFeedHud (4, 5,5 s, 0,35 s), HoverboardController (FOV 76 und 70), BossRushService (MK3 bis MK5), RelicService (40).

## Stichprobe Remote-Richtung (10 von 94, alle richtig)
SkipTutorial, UnlockSkill, ClaimPassTier, BuyUpgrade, ToggleHoverboard, HoverboardState, CoopSynergyState, BuyOrEquipDockSkin, EquipTitle, ClaimQuest.

## Befunde
- `OpenContractBoard` wird in `WorldBuilderService.luau:4413` gesendet, fehlt aber in `REMOTE_NAMES` (Stufe B: Ordner hat 94 Remotes ohne diesen). Siehe [[Remotes_Uebersicht]].
- Der alte Vault (Overhaul 64) kannte 60 von 86 Diensten. 4 Notizen betrafen entfernte Module, 18 entfernte Remotes. Alt-Notizen liegen in `_archiv\2026-12-24\vault_ersetzt` (siehe dortige INHALT.md).
- Die Systemkarte ([[Systemkarte]]) zeigt jetzt 0 Module ohne Notiz.

Siehe auch: [[Systeme_Uebersicht]], [[Remotes_Uebersicht]], [[Beleg_Welle1_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
