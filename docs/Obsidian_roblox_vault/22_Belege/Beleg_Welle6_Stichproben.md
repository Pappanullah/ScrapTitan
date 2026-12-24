---
type: beleg
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 6]
quelle: get_best_practices (Stand 2026-12-15), create.roblox.com/docs, src/, Studio-Edit-Messung 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Beleg: Stichproben Welle 6

TL;DR: Die 17 Roblox-Funktionen stammen wortnah aus dem Roblox-Werkzeug `get_best_practices`, nicht aus meinem Gedaechtnis. Die Aussagen zum Projektstand wurden im Code nachgesucht (Stufe D); drei Einstellungen wurden im Studio gemessen (Stufe B).

## Quellen
- `get_best_practices` ohne Filter und je Bereich (animation, audio, building, camera, characters, data, input, monetization, networking, players, safety, social, streaming, terrain): 17 Eintraege, Stand 2026-12-15.
- Doku-Seiten per `http_get`: AnimationConstraint (Abschnitt "Migrating from Motor6D") und Player (Eigenschaft Presence). Die uebrigen Doku-Adressen stammen aus den Eintraegen des Werkzeugs und wurden nicht einzeln abgerufen (Stufe D, nur Adresse).

## Stichproben gegen Code und Studio (alle richtig)
1. `AnimationController.luau:87-96`: `_getJoint` prueft `IsA("Motor6D")` und merkt `found.C0`. Richtig.
2. `AnimationController.luau:129-133`: Schultern und Hueften werden ueber diese Funktion geholt, Zugriffe stehen hinter `if rightShoulder then`. Richtig, deshalb kein Absturz, nur still ausfallende Pose.
3. `EmoteController.luau:338-341`: dieselbe Bauweise, `rShoulder.C0 = ...`. Richtig.
4. `ExoCutterVisualService.luau:224`: eigene `Motor6D` am Zubehoer. Richtig, nicht betroffen.
5. `PlayerDataService`/Suche `Presence`: 0 Treffer in `src/`. Richtig.
6. `MonetizationService.luau:50-53`: `GetPolicyInfoForPlayerAsync` und `ArePaidRandomItemsRestricted`. Richtig.
7. `DataService.luau:371` und `419`: Schluessel `"Player_" .. tostring(player.UserId)`. Richtig.
8. `RankStatService.luau:47` und `97`: `GetOrderedDataStore`, `SetAsync(tostring(player.UserId), score)`; Speichername `ScrapTitan_TitanRank_v1`, Anleitung in `docs/ui-neubau/RANGLISTE.md`. Richtig.
9. `CrewService.luau:19`: `MAX_CREW_SIZE = 3`. Richtig.
10. `TitanSpawnerService.luau:1741`: `part:SetNetworkOwner(nil)`. Richtig.
11. Studio Edit (Stufe B): `StreamingEnabled` true, `CharacterAutoLoads` true, `AuthorityMode` Automatic.
12. Trefferzahlen (grep, Stufe D): `PreferredInput` 10 Dateien, `UserInputService` 21 Dateien, `WalkSpeed` 30 Dateien, `TextService`, `ContextActionService`, `InputAction`, `AudioPlayer`, `SetParameter`, `PartyId`, `ProjectionType`, `LevelOfDetail` je 0.

## Grenzen
- `StarterPlayer.AvatarJointUpgrade` und `Workspace.PlayerScriptsUseInputActionSystem` waren per Skript nicht lesbar: Wert unbekannt, im Studio nachsehen.
- Ob die Rutsch-Pose oder Emotes nach der Umstellung wirklich ausfallen, ist aus Code und Doku abgeleitet, nicht im Spiel ausprobiert (Stufe D).
- Ob alle bezahlten Zufallsprodukte Prozente zeigen und die Einschraenkung durchsetzen, ist nicht geprueft.

Siehe auch: [[Roblox_Uebersicht]], [[Roblox_Befund_Motor6D_2027]], [[Beleg_Welle5_Stichproben]], [[Beleg_Welle4_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
