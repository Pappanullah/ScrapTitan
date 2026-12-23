# Zusaetze fuer den Claude-Design-Master-Prompt (nach Messung 23.12.2026)

Gemessen an `lava_snail_bot_lava.glb` (erste Fassung ohne Referenzbild): gueltige GLB, 10 Teile mit exakten Namen, Boden Y = 0, Front -Z, 2463 Dreiecke, aber **keine Animationsclips, keine extras, flache Hierarchie, Pivot = Teilmitte, Breite 4,86 statt 4,6 (+5,7 Prozent)**. Diese Zeilen im Master-Prompt ergaenzen:

1. `REFERENCE IMAGE`: immer das Bild anhaengen (Datei `referenz_<Id>_Bogen.png`). Zusatz: "Match the reference silhouette first (shell height, mouth, lava amount, colours); list every difference after the side-by-side."
2. "Every colour region that matters is its OWN named part (pupils: eye_pupil_L/R, gear decal, rivet band, lava drips), because the game colours parts flat per name. Do not hide important detail only in vertex colours."
3. "Scale the finished model so the bounding box is within 2 percent of TARGET SIZE on every axis (measured 5.7 percent off last time)."
4. "After building the GLB, parse it again inside the page and show PASS/FAIL for: node names, clip count (8 expected), extras glow flag, pivot at joint, ground at Y 0, triangle total." (The first export had 0 clips and no extras, and nothing in the page said so.)
5. "Put joint pivots at the natural hinge (stalk base, pipe base), parent stalks and pipes to the body in the node tree."
6. "Do not claim 1:1. State the three biggest differences to the reference."

## Korrekturen am Master-Prompt v2 (Pruefung 23.12.2026, gegen den Spielcode gelesen)
1. **ID:** im Spiel heisst der Gegner `LavaSlug`, nicht `LavaSnail`. `EnemyService` sucht `ReplicatedStorage.Assets.BB_<id>`. Im Briefblock `ID: LavaSlug` setzen und im ganzen Prompt statt `LavaSnail__...` die Namen `LavaSlug__...` verwenden.
2. **Hex-Farbe an ALLEN Teilen, nicht nur an Leuchtteilen:** `EnemyService._buildMeshParts` liest die Farbe nur aus dem Teilnamen (`__RRGGBB` am Ende). Teile ohne Hex bleiben unbemalt (Standardgrau, solange keine Textur da ist). Im Prompt: Spielnamen `<ID>__<part>__<HEX>` fuer jedes Teil, Hex = vorherrschende Farbe des Teils.
3. **Leuchtfarben muessen aus der Liste `MESH_GLOW` kommen**, sonst wird das Teil kein Neon (Zeilen 133 bis 145 in `EnemyService.luau`): `FFF0A0`, `3CC8FF`, `FFB3B8`, `F7F0C0`, `9CFF3C`, `FF4FD8`, `FF7A1A`, `7FE8FF`, `FF3B4E`, `B26BFF`, `5CFFB0`. Fuer die Lava-Schnecke: Lava, Tropfen, Pfuetze, Mundinneres = `FF7A1A`, Augen = `FFF0A0`. Das Beispiel `FF9319` im Prompt ist nicht in der Liste und wird kein Neon.
4. **Checkliste fuer den Studio-Import:** laut Roblox-Doku wird jeder glTF-Knoten ein eigenes `Model` mit einer `MeshPart` je Primitive darin. Der Satz "a flat list of parts" stimmt also nicht. Richtig: "one Model per part, each containing one MeshPart". Welcher Name an der MeshPart landet (Knoten oder Mesh), zeigt erst der Test-Import.
5. Bilder: Rolle `ref_01_modelsheet` = `referenz_LavaSlug_Bogen.png`, Rolle `ref_02_hero` = `referenz_LavaSlug_Held.png`. Die anderen Rollen fehlen; der Prompt behandelt das.
6. Die Animationsdaten (`animations.luau`) liest das Spiel heute nicht; Auftakt-Posen laufen nur ueber die Wurzel (`AttackFx.windupOffset`). Die Daten sind Vorrat, kein sofortiger Gewinn (M-0607).
