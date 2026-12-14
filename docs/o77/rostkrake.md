# Titan "Rostkrake"

Stand: Modelle gebaut und in Blender gerendert. **Noch nicht** hochgeladen, nicht in Studio gesehen, nichts unter `src/` geändert.

- Skript: `tools/titan/rostkrake.py`
- FBX: `assets/blender/exports/TitanV2_Krake*.fbx` (19 Dateien, zusammen rund 3,8 MB)
- Bilder: `docs/o77/p1/rostkrake_{vorne,seite,hinten,schraeg_oben}.png`

```
blender --background --factory-startup --python tools/titan/rostkrake.py -- <bildordner> --export assets/blender/exports
```

Achtung: `tools/sync_fbx_assets.ps1` lädt ohne `-Only` alle neuen FBX hoch. Gezielt: `-Only "TitanV2_Krake*"`.

## Sparfassung (14.12.2026)

`DETAIL = 0.68` im Skript senkt nur die Eckenzahl der runden Teile: 155.700 → 104.400 Dreiecke, Masse und Mitten praktisch gleich. Bildvergleich: `docs/o77/p1/titan_sparsam_vergleich.png`. Am 14.12.2026 hochgeladen und eingetauscht (neue Nummern in `FbxAssetIds.luau`; die alten stehen in Git). Achtung: `asphalt.lock.toml` und der Sync-Merker kennen die neuen Dateien nicht.

## Masse

42 breit, 34,5 hoch, 33 tief (Studs). 19 Module, 113 MeshParts, rund 156.000 Dreiecke, grösstes Mesh 7.772 (Grenze 20.000). Das ist viel für ein Handy: im Spiel messen. Sparregler im Skript: Saugnäpfe (`suckers`), Ketten (`chain`), Nieten (`rivet`).

## Farben

Mesh-Name `TitanV2_<Modul>__<farbe>`.

| Schlüssel | RGB | Wofür |
|---|---|---|
| rost | 242, 116, 31 | Hauptbleche (Rostorange) |
| rostdunkel | 192, 76, 31 | Wechselbleche |
| gelb | 255, 204, 28 | Signalgelb |
| dark | 38, 48, 78 | Fugen, Gelenke (Umriss) |
| stahl | 143, 154, 175 | Ketten, Rohre, Nieten |
| weiss | 242, 238, 224 | Augen, Zähne, Saugnapf-Ringe |
| glow | 255, 214, 60 | Neon: Iris, Periskop, Antenne, Kern (alle höchstens 3 Studs) |

## Teileliste

Offset = Mitte relativ zu `PIT_CENTER`, Vorderseite +Z. `width` = X-Ausdehnung für `_place`. Arm 1 ist vorne auf der +X-Seite, dann nach hinten herum bis Arm 8 vorne auf -X. `A` = Wurzel, `B` = Spitze.

### Feste Teile

| Modul | Mitte | Grösse | Farben |
|---|---|---|---|
| KrakeBody | 0, 7.175, 0.011 | 19.0 x 14.4 x 18.8 | dark, rostdunkel, stahl, gelb, rost, weiss |
| KrakeHead | 0, 23.027, -0.716 | 25.6 x 22.9 x 23.5 | dark, rostdunkel, stahl, rost, gelb, weiss, glow |
| KrakeCore | 0, 8.6, 9.01 | 4.1 x 4.1 x 3.8 | glow, dark, gelb, stahl |

Der Körper steht mit einer Säule auf dem Boden. Sind alle Arme ab, schwebt nichts.

### Abtrennbare Teile (16)

Alle haben die Farben rost, rostdunkel, gelb, dark, stahl, weiss. Trefferbox = etwa 80 % der Modellgrösse.

| Id | Name | offset (Mesh-Mitte) | width | Mesh-Grösse | Trefferbox `size` |
|---|---|---|---|---|---|
| KrakeArm1A | Fangarm 1 Wurzel | 7.979, 6.969, 7.961 | 8.495 | 8.5 x 11.9 x 8.1 | 6.5, 9.5, 6.5 |
| KrakeArm1B | Fangarm 1 Zange | 14.504, 7.730, 9.936 | 9.194 | 9.2 x 15.5 x 4.3 | 7, 13, 4 |
| KrakeArm2A | Fangarm 2 Wurzel | 11.894, 7.169, 0.344 | 8.441 | 8.4 x 11.7 x 6.1 | 6.5, 9.5, 5 |
| KrakeArm2B | Fangarm 2 Haken | 17.283, 3.754, 0.888 | 7.651 | 7.7 x 7.5 x 5.0 | 6, 6, 4 |
| KrakeArm3A | Fangarm 3 Wurzel | 9.738, 6.969, -5.701 | 8.101 | 8.1 x 11.9 x 7.9 | 6.5, 9.5, 6.5 |
| KrakeArm3B | Fangarm 3 Haken | 14.515, 5.135, -9.186 | 7.564 | 7.6 x 10.2 x 6.2 | 6, 8, 5 |
| KrakeArm4A | Fangarm 4 Wurzel | 3.137, 7.080, -11.201 | 7.045 | 7.0 x 11.7 x 8.3 | 5.5, 9.5, 6.5 |
| KrakeArm4B | Fangarm 4 Haken | 5.440, 3.908, -16.339 | 5.366 | 5.4 x 7.8 x 7.7 | 4.5, 6, 6 |
| KrakeArm5A | Fangarm 5 Wurzel | -3.736, 7.100, -11.044 | 7.983 | 8.0 x 11.8 x 8.5 | 6.5, 9.5, 6.5 |
| KrakeArm5B | Fangarm 5 Haken | -4.935, 3.881, -16.572 | 4.488 | 4.5 x 7.7 x 7.9 | 4, 6, 6 |
| KrakeArm6A | Fangarm 6 Wurzel | -9.561, 6.996, -6.216 | 8.295 | 8.3 x 11.9 x 8.6 | 6.5, 9.5, 6.5 |
| KrakeArm6B | Fangarm 6 Haken | -14.803, 5.132, -8.814 | 7.974 | 8.0 x 10.2 x 5.6 | 6, 8, 4.5 |
| KrakeArm7A | Fangarm 7 Wurzel | -11.850, 7.168, 0.974 | 8.511 | 8.5 x 11.7 x 6.9 | 6.5, 9.5, 5.5 |
| KrakeArm7B | Fangarm 7 Haken | -17.339, 3.742, 0.880 | 7.704 | 7.7 x 7.5 x 4.8 | 6, 6, 4 |
| KrakeArm8A | Fangarm 8 Wurzel | -8.460, 7.003, 7.599 | 8.912 | 8.9 x 11.9 x 7.9 | 7, 9.5, 6.5 |
| KrakeArm8B | Fangarm 8 Zange | -14.412, 7.729, 10.293 | 9.076 | 9.1 x 15.5 x 5.0 | 7, 13, 4 |

Die Arme sind gebogen, die achsparallele Box trifft sie nur ungefähr. In Studio prüfen, ob man Luft anschneidet oder Arm verfehlt.

### Werte (Vorschlag)

| Teil | maxHp | value | weight |
|---|---|---|---|
| jede Wurzel A | 85 | 36 | 11 |
| jede Spitze B | 55 | 22 | 7 |

Summe 1.120 HP und 464 Wert, also wie die heutigen 14 Teile (1.130 / 463). Mit `CUT_V2`/`NEW_CUT` neu abstimmen.

### Schwachpunkte

- Spitze `B`: gelber Ring am Boden, wo sie an der Wurzel sitzt. Vom Boden aus gut erreichbar, gut als erstes Ziel.
- Wurzel `A`: gelbe Endmanschette neben diesem Ring. Die Armfassung am Körper wäre die zweite Schwachlinie (Höhe etwa 10).
- Regel nötig: Wird `A` vor `B` abgetrennt, muss `B` mit abfallen oder liegen bleiben. `B` ruht am Boden und schwebt nicht, sieht ohne `A` aber abgerissen aus. Empfehlung: `B` mit abwerfen (oder `A` erst schneidbar, wenn `B` ab ist).
- Kern: sitzt vorne im Maul bei 0, 8.6, 9.1 zwischen den Armen 1 und 8, offen ab 12 von 16 Teilen (`CORE_EXPOSE_RATIO` 0,7).

## Nötige Änderungen (Vorschlag, nicht gemacht)

Zeilennummern vom Stand beim Schreiben. An `TitanConfig.luau` wurde parallel gearbeitet, also nach dem Namen suchen.

Empfehlung: `MK1_RostKrake` umbauen statt neue Klasse. Kern-Id, Index und Spielstände bleiben gleich.

### `src/shared/config/TitanConfig.luau`
1. Zeile 131, unter `BASE_14_GROUPS`: neue Liste `KRAKE_GROUPS` mit den 16 Einträgen oben (`offset`, `size`, Werte, `color` = rost).
2. Zeile 538: `breakGroups = table.freeze(KRAKE_GROUPS)` nur bei MK1. MK2 bis MK5 leiten weiter von `BASE_14_GROUPS` ab.
3. Zeile 44 (`TitanClassDef`): `rig: string?` (`"Krake"`) und `coreOffset: Vector3?`; bei MK1 `coreOffset = Vector3.new(0, 8.6, 9.1)`.

### `src/server/services/TitanVisuals.luau`
1. Zeile 20: eigene Tabelle `KRAKE_SLOTS`, `center`/`width` aus der Teileliste, `rig = "Static"`. In `_place` (Zeile 530) mit abfragen.
2. Zeile 68: `KRAKE_FRAME_SLOTS = { "KrakeBody", "KrakeHead" }`; `dressFrame` (572) wählt nach `classDef.rig`. `HIDDEN_FRAME` um die neuen Gerüstnamen ergänzen (`Pelvis`, `Head` stehen schon drin).
3. `isAvailable` (107): je Rig die passende Liste prüfen.
4. `_palette` (89), nur für die Krake:

```lua
if classDef.rig == "Krake" then
	return {
		rost = Color3.fromRGB(226, 104, 30),
		rostdunkel = Color3.fromRGB(176, 70, 30),
		gelb = Color3.fromRGB(240, 190, 30),
		dark = Color3.fromRGB(38, 48, 78),
		stahl = Color3.fromRGB(135, 146, 166),
		weiss = Color3.fromRGB(228, 224, 210),
		glow = Color3.fromRGB(255, 200, 61),
	}
end
```
(Etwas dunkler als im Render, wie bei den vorhandenen Titanen wegen Licht und Bloom.)

5. `_decorate` braucht nichts: Nieten und Details sind schon im Mesh.
6. Zeile 15, `DEBRIS_MAX_EXTENT = 4.2`: abgetrennte Krakenarme schrumpfen sonst stark. Für `Krake*` 9 verwenden.

### `src/server/services/TitanSpawnerService.luau`
1. Zeile 746, `frameSpecs`: für die Krake nur zwei unsichtbare Gerüstteile:
   - `Pelvis`, pos `0, 6.6, 0`, size `12, 13, 12`, als `PrimaryPart` (der `TitanRigAnimator` nimmt `Pelvis` als Mitte).
   - `Head`, pos `0, 22, -0.6`, size `17, 18, 16`.
   - Der Abgasrauch hängt an `BackSpine`: für die Krake an `Head` setzen (Schornsteine bei etwa `±5, 33, -7`).
2. Zeile 1023, `TitanEye`: für die Krake klein (`0.8, 0.8, 0.2`) bei `±4.65, 20.7, 10.5` oder weglassen. Die Iris ist schon Neon und wird bei Wut rot.
3. Zeile 1165: `core.Position = origin + (classDef.coreOffset or coreCfg.offset) + dropOffset`.
4. Zeile 1184: bei der Krake `TitanV2_KrakeCore` statt `CoreStandard` verwenden.
5. Zeile 1074 (`ChestHatch_F`): betrifft die Krake nicht.
6. Zeile 600, `_checkFourLegCollapse`: greift nur bei Bein-Ids. Krake-Gegenstück: alle 8 Spitzen ab, dann sackt sie ein. Kein `PivotTo` um 3,2 nach unten mit Kippen, sonst steckt sie im Boden.
7. Zeile 1471, `assetName`: passt (Mesh bleibt über `detach`).
8. Nach Zeile 1480: "Weiterzappeln", zum Beispiel einige Sekunden lang wechselnde `AssemblyAngularVelocity` auf dem abgetrennten Teil.

### Weitere Stellen
- `AssetRegistry.luau` (nach Zeile 188): 19 Namen `TitanV2_Krake...` eintragen; `FbxAssetIds.luau` entsteht durch den Sync; Vorlagen in `ReplicatedStorage.Assets` anlegen. `TitanVisuals` erwartet je Name ein `Model`.
- Ohne `ShoulderPod_L/R` liefern `getCannonPositions`/`getAliveCannonCount` nichts (`TitanBossAttackService` Zeile 222 und 616). Die Krake braucht eigene Angriffe (Armschlag); prüfen, was dort ohne Kanonen passiert.
- `IndexModal.luau` Zeile 102 verweist auf `LegArmor_L`: für MK1 kommt das Teil dann nur noch aus MK2 bis MK5.
- `TitanRigAnimator`: die Arme haben `RigGroup = "Static"` und stehen still. Armbewegung wäre ein eigener Schritt (Gruppe je Arm, Drehpunkt an der Fassung).
- `TitanCannonService`, Tutorial und Smoke-Tests nach dem Umbau einmal durchlaufen lassen.
