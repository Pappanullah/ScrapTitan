---
type: moc
status: aktuell
beweisstufe: D
bereich: roblox
tags: [moc, roblox]
aliases: []
quelle: get_best_practices (Stand 2026-12-15)
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Uebersicht

TL;DR: 17 aktuelle Roblox-Funktionen mit Quelle, Stand im Projekt und Bewertung. Wichtigster Befund: Avatar Joint Upgrade am 18.02.2027.

Quelle: das Roblox-Werkzeug `get_best_practices` (Stand 2026-12-15) und die verlinkten Roblox-Dokumentationsseiten. Meine Trainingsdaten sind hier nicht massgeblich, weil Roblox sich schnell aendert.

| Funktion | Relevanz | Bewertung fuer SCRAP TITAN |
|---|---|---|
| [[Roblox_Avatar_Joint_Upgrade]] | Hoch | Hohe Prioritaet vor dem 18.02.2027: `AnimationController` und `EmoteController` auf `AnimationConstraint` oder `Transform` umstellen und im Spiel pruefen. Eintrag im Vorfall-Stil: [[Roblox_Befund_Motor6D_2027]]. |
| [[Roblox_Player_Presence]] | Mittel | Mittel: Der Start der ersten 60 Sekunden (Tutorial, Startpaket) sollte am Handy nicht hinter einem Werbespot ablaufen. Erst messen, ob es auftritt (Player Emulator, Show Preroll Ad). |
| [[Roblox_TextService_Filter]] | Niedrig | Niedrig, solange es keine Spieler-Namen oder -Schilder gibt. Wird so etwas gebaut (Haustier-Namen, Team-Namen), ist der Filter Pflicht. |
| [[Roblox_Orthographic_Camera]] | Niedrig | Nicht relevant. |
| [[Roblox_Custom_Terrain_Materials]] | Niedrig | Niedrig; relevant, falls Zonen Gelaende bekommen sollen (Bilderbuch-Optik). |
| [[Roblox_Friends_Global_Leaderboards]] | Mittel | Umgesetzt; offen ist nur die Registrierung im Creator Hub. |
| [[Roblox_Animation_Graphs]] | Mittel | Mittel: Kandidat fuer die Gegner-Animation, falls die eigene Clip-Kette zu teuer fuer Handys bleibt. |
| [[Roblox_Server_Authority]] | Mittel | Mittel: grosser Umbau, nur sinnvoll, wenn Hacks zum Problem werden. Der Skill `rbx-server-authority` beschreibt das Vorgehen. |
| [[Roblox_Input_Action_System]] | Niedrig | Niedrig: `ContextActionService` wird nicht benutzt, es gibt nichts zu migrieren. Neue Eingaben koennten das neue System nutzen. |
| [[Roblox_Paid_Random_Items]] | Hoch | Hoch (Recht und Reichweite): vor der Veroeffentlichung jedes bezahlte Zufallsprodukt gegen diese Liste abhaken. |
| [[Roblox_Procedural_Models]] | Niedrig | Niedrig. |
| [[Roblox_SLIM]] | Niedrig | Niedrig bis mittel (Leistung am Handy), Beta, nur durch den Nutzer aktivierbar. |
| [[Roblox_User_IDs_in_Keys]] | Mittel | Mittel (Recht). Der Schluessel `"Player_" .. tostring(player.UserId)` (`DataService.luau:371`) hat bereits festen Praefix plus UserId (Stufe D); offen ist die Registrierung im Creator Hub und das Mitgeben der UserIds. Beta, evtl. nicht aktiv. |
| [[Roblox_Character_Controller_Library]] | Niedrig | Niedrig: es gibt keine Abschaltung; ein Wechsel waere ein grosser Eingriff in Sprint, Hoverboard, Rutschen. |
| [[Roblox_PreferredInput]] | Niedrig | Umgesetzt: `PreferredInput` steht in 10 Dateien, `TouchEnabled` in keiner (Stufe D). |
| [[Roblox_Party_API]] | Niedrig | Niedrig: waere fuer Koop (`CoopExtractionService`) ein Zusatz. |
| [[Roblox_Audio_API]] | Niedrig | Niedrig: `Sound` bleibt gueltig; Umstieg nur bei neuem Audio-Bedarf. |

## Befunde
- [[Roblox_Befund_Motor6D_2027]]: Rutsch-Pose und Emotes schreiben Motor6D-`C0`.
- `Player.Presence` wird nicht benutzt ([[Roblox_Player_Presence]]).
- Einstellungen im Studio-Edit-Modus gemessen (Stufe B): `StreamingEnabled` true, `CharacterAutoLoads` true, `AuthorityMode` Automatic.

## Pruefrhythmus
Diese Notiz hat `naechste_pruefung` 2027-01-15 (30 Tage): Roblox aendert sich schnell, `get_best_practices` stammt vom 2026-12-15.

## Grenzen
- Beta-Funktionen (Orthographic Camera, SLIM, User-ID-Schluessel) sind eventuell in diesem Place nicht aktiv.
- Die Spalte "Stand im Projekt" ist eine Suche im Code (Stufe D), kein Test im Spiel.
- Ergaenzend gibt es Roblox-Skills (`rbx-server-authority`, `rbx-debug`, `rbx-perf-profiling`, ...), die Schritt fuer Schritt beschreiben, wie man eine Funktion einbaut.

## Siehe auch
[[Systeme_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[00_Dashboard]], [[Beleg_Welle6_Stichproben]]
