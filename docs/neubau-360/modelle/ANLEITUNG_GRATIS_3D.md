# Gratis-3D-Pipeline (Stand 23.12.2026)

Auftrag: neue Gegner-, Boss- und Titan-Modelle ohne Kosten, ohne Meshy-Credits, nah an den Referenzbildern.
Jede Aussage hat Quelle und Beweisstufe (A Nutzer, B im Spiel gesehen, C Test, D gelesen, E Vermutung).

## 1. Entscheidung (gemessen, vom Berater gegengelesen)

**Standard: Studio `generate_mesh` mit Referenzbild und vier benannten Teilen, Nacharbeit direkt in Studio.**
Reserve: Blender-Eigenbau (`tools/referenzen/blender_gegner.py`). Verworfen: `generate_procedural_model`, lokale KI, fremde Bibliotheken als Gegner-Ersatz.

### Bake-off (3 Gegner, 23.12.2026, Beweis B: Fotos und Messwerte)
Bilder: `docs/neubau-360/modelle/gegner/vergleich_gratis3d.png` (links Referenz, Mitte Blender-Eigenbau, rechts `generate_mesh`), Spielfoto `docs/neubau-360/fotos/gratis3d_lavaslug_im_spiel_pc.jpg`.

| Weg | Dreiecke | Teile | Aehnlichkeit | Farbe je Teil | Zeit je Modell | Kosten | Upload noetig |
|---|---|---|---|---|---|---|---|
| Blender-Eigenbau aus Primitiven | 1000 bis 1500 | 1 FBX, Teile per Name | niedrig (Klotzfiguren) | ja, per Hex im Teilnamen | lang (Skript je Modell) | 0 | ja, FBX durch den Nutzer |
| `generate_mesh` + hintImage + 4 Teilnamen | 2490, 2500, 2492 | 4 MeshParts | hoch (Farbe, Silhouette, Details) | Textur mitgeliefert, keine Hex-Steuerung | ca. 1 bis 2 Minuten | 0 | nein, Studio legt Assets selbst ab |
| `generate_procedural_model` + Bild | n. a. | 72 (54 Part, 18 Union) | sehr niedrig, schwarz, 3 Beine | nein | ca. 1 Minute | 0 | nein |
| Lokale Open-Source-KI | n. g. | n. g. | n. g. | n. g. | n. g. | 0 | nein |

Grafikkarte gemessen: NVIDIA GeForce RTX 4060 Laptop, 8188 MiB (`nvidia-smi`), 31,6 GB Arbeitsspeicher, 125 GB frei auf C:. Python hat kein `torch` (nichts installiert, nichts getestet).

### Was `generate_mesh` kann und nicht kann (Messung, Beweis B)
- Mit `segmentation: explicit` und `partNames` kommen genau die genannten Teile als eigene MeshParts heraus (4 Teile, 4 Texturen je Modell).
- Das Ergebnis haelt sich an die Hint-Farben (Lava orange auf grauer Schale, Messing am Angler).
- Schwaechen: Textur matschig, Neon-Teile (Augen, Lava) nicht steuerbar, Beine sind ein Teil, Blickrichtung und Pose kommen aus dem Hint-Bild (AnglerBot als Seitenansicht).

## 2. Ablauf je Modell (feste Checkliste)
1. **Hint-Bild** aus `docs/ui-neubau/04_ergebnisse/roh/musterspiel` zuschneiden: eine Ansicht, frontal oder Dreiviertel, hell, ohne Rauch, Funken und Schatten (Rauch wurde sonst zu festen Klumpen). Mit `store_image` laden.
2. **Erzeugen** mit `generate_mesh`: `hintImage`, kurzer englischer `textPrompt`, `segmentation: explicit`, `partNames` (vier, die sich bewegen sollen, z. B. `legs`, `body`, `cannon`, `head`), `maxTriangles 2500`, `size` aus der Zieltabelle (1 Stud = 0,28 m), `async: true`, danach `wait_job_finished`.
3. **Messen**: Flaechen (EditableMesh), Teile, Groesse; Foto vor und nach.
4. **Ausrichten**: Boden auf Y = 0, Mitte auf X/Z = 0, Front nach -Z (Root schaut nach vorne). Rezept sichern wie `gratis3d/rezepte.json` (Namen, MeshId, TextureID, Groesse, Lage).
5. **Teilnamen**: `<Id>__<teil>` **ohne** Hex-Suffix, damit die Textur bleibt. Leuchtaugen als kleine Kugel `<Id>__eye__FFF0A0` hinzufuegen (Hex in `MESH_GLOW`, dann Neon).
6. **Als Vorlage ablegen**: `ReplicatedStorage.Assets.BB_<Id>`. Der Spielcode (`EnemyService._buildMeshParts`) schweisst die Teile an die Wurzel und setzt `KeepTexture`, wenn eine Textur da ist. `ArtDirectionService` loescht sonst alle MeshPart-Texturen.
7. **Pruefen im Spiel**: Spawn per DevConsole (`enemy_spawn`), Foto, Treffer, Tod, Auftakt-Pose. Erst dann "gebaut" (Stufe B).
8. **Speichern**: Vorlagen liegen im Place. Speichern und Veroeffentlichen macht nur der Nutzer nach seinem "Ja".

Zieltabelle: Gegner hoechstens 2500 Flaechen, Boss 5000, Titan 8000, Begleiter 3000.

## 3. Kosten (0 Euro, belegt so weit wie gelesen)
- `generate_mesh` im Studio-Werkzeug: im Test ohne Zahlungsabfrage, ohne Credits. **Ein Zaehler fuer das Gratis-Kontingent wurde nicht gefunden (unbekannt).** Gemessen: 3 Erzeugungen hintereinander ohne Sperre. Grenzen aus der Quelle: Mesh-Generation-API fuer Spiele 30 je Minute, weiches Limit ([DevForum, 21.07.2025](https://devforum.roblox.com/t/beta-cube-3d-model-updates-better-quality-and-bounding-box-control/3828156)); `/generate` im Assistant braucht die Beta-Funktion "Assistant Mesh Generation" (selbe Quelle). Dauerlauf-Messung steht aus (M-0606).
- Blender, Rojo, Studio: bereits vorhanden, 0 Euro.
- Meshy: nicht noetig. Gratis-Tarif ohne Download, 76 von 100 Credits uebrig, nur mit ausdruecklichem Ja.

## 4. Quellenlage zu den anderen Wegen (nichts installiert, nichts geladen)
| Weg | Aussage | Quelle (gelesen am 23.12.2026) | Stufe |
|---|---|---|---|
| Roblox CubePart | Teile-Schema als Vertrag, Repo und Paper veroeffentlicht, Studio-Zugang nicht genannt | [Roblox Newsroom 28.05.2026](https://about.roblox.com/de/newsroom/2026/05/cubepart-roblox-open-vocabulary-part-controllable-3d-generator) | D |
| Roblox Cube Open Source | Gewichte auf GitHub und Hugging Face; Lizenz widerspruechlich (OpenRAIL laut DevForum, "other" auf Hugging Face) | [GitHub Roblox/cube](https://github.com/Roblox/cube), [DevForum](https://devforum.roblox.com/t/beta-cube-3d-model-updates-better-quality-and-bounding-box-control/3828156) | D |
| TRELLIS.2 | MIT laut Modellkarte; Abhaengigkeiten nvdiffrast/nvdiffrec getrennt lizenziert; VRAM laut Quellen 16 bis 24 GB (nicht offiziell) | [Hugging Face](https://huggingface.co/microsoft/TRELLIS.2-4B) | D |
| Hunyuan3D 2 | Lizenzgebiet schliesst EU, Grossbritannien und Suedkorea aus; wegen Wohnort in Deutschland **nicht benutzen** | [HF LICENSE](https://huggingface.co/tencent/Hunyuan3D-2/blob/main/LICENSE) (nur ueber Suchergebnis gelesen) | D |
| Hugging-Face-Spaces (ZeroGPU) | 5 Minuten je Tag fuer Gratis-Konten (aeltere Seite: 3,5); zusaetzlich Laufgrenze | [Hub-Doku](https://huggingface.co/docs/hub/spaces-zerogpu) | D |
| Kenney | CC0, auch kommerziell, Namensnennung freiwillig | [kenney.nl/support](https://kenney.nl/support) (nur ueber Suchergebnis) | D |
| Quaternius | CC0 laut Fremdseiten, eigene Lizenzseite nicht gefunden | Suchergebnisse vom 23.12.2026 (flat.social, Poly Pizza), Seite quaternius.com nicht geoeffnet | E |
| Poly Pizza | je Modell CC0 oder CC-BY (Namensnennung); Einzelseite entscheidet | [poly.pizza](https://poly.pizza/docs/press) | D |
| Blender-MCP Bibliotheken | Poly Haven (CC0), Sketchfab (Lizenz je Modell), Poly Pizza; im Test "Addon zu alt", alle drei aus | Werkzeugantwort 23.12.2026 | B |
| Artefakt-Typ "3D Builds" | laut Server-Anweisung nicht fuer Spiel-Figuren (STEP, STL, 3MF fuer Druckteile) | Anweisung des Artefakt-Servers | D |
| Claude baut Modelle per Code (Blender-Python) | Das ist die Methode des Eigenbaus; Beitrag mit Sicht-Rueckkopplung beschrieben | [dev.to, 27.05.](https://dev.to/aleksandr_kossarev_e23623/ai-orchestrated-3d-asset-pipeline-from-jpeg-to-game-ready-glb-without-touching-blender-1akf) (nutzt Meshy fuer Bild zu 3D) | D |
| Die TikTok-Behauptung "1:1 mit Claude Design" | **nicht belegt**; keine Quelle gefunden, die es zeigt | siehe M-0611 | E |

## 5. Offene Punkte vor der Serie (Reihenfolge des Beraters)
1. Besitzer, Rechte und aktuelle Bedingungen der erzeugten Assets lesen (M-0603, M-0604).
2. LavaSlug fertig: Neonaugen, Treffer, Tod, Auftakt-Pose, `KeepTexture` schon in der Vorlage.
3. **Handy-Tor:** 20 gemischte erzeugte Gegner gegen den Eigenbau, Bildrate und Texturspeicher (M-0605). Faellt das durch, bleibt Blender (Reserve).
4. IcicleTurret und AnglerBot mit besseren Hint-Bildern.
5. Zonenweise umstellen, auffaelligste zuerst; die alten `BB_`-Modelle bleiben bis zur Abnahme.

Rezepte der drei Testmodelle: `docs/neubau-360/modelle/gratis3d/rezepte.json`. Die Asset-Nummern gehoeren nur in Vorlagen und Doku, nie nach `src/`.

## Nachtrag: Claude Design als Quelle (23.12.2026)
Der Nutzer hat entschieden, kuenftig Modelle in Claude Design zu bauen (Master-Prompt, eine HTML-Datei mit WebGL, GLB-Export). Erster Lauf: `claude_design/lava_snail_bot.html` (ohne Referenzbild).

Messung der exportierten GLB (Beweis C, Datei zurueckgelesen): gueltig, 10 Teile mit exakten Namen, 2463 Dreiecke (Eis-Variante 2301), Boden Y = 0, Front -Z, Masse 4,86 x 5,32 x 7,39 (Ziel 4,6 x 5,2 x 7,2), Vertexfarben, Leuchtteile als eigene Materialien; **keine Animationsclips, keine extras, flache Hierarchie**. Blender-Import: 10 Meshes, 2463 Dreiecke, Vertexfarben vorhanden (C).

Vergleich: `docs/neubau-360/modelle/gegner/vergleich_claude_design_lavaslug.png` (Referenz, Blender-Eigenbau, Claude Design). Claude Design ist sauberer und kindlicher als der Eigenbau, weicht aber ohne Referenzbild stark von der Vorlage ab; `generate_mesh` lag in der Farbe naeher an der Referenz, hat aber matschige Texturen und keine festen Teile.

Offen vor der Serie: Zweitlauf mit angehaengtem Referenzbogen (`referenz_LavaSlug_Bogen.png`), ein Test-Import der GLB in Studio (durch den Nutzer), Skript GLB zu FBX (M-0619). Prompt-Zusaetze: `claude_design/PROMPT_ZUSATZ.md`. Mischweg moeglich: Claude Design fuer saubere Teile und Rigg-Vorbereitung, `generate_mesh` fuer Referenz-Treue.

## Paket 1: Zweitlauf v2 mit Referenzbild (Messung 23.12.2026, Beweis C und B)
Datei `claude_design/lava_snail_bot_v2_lava.glb` (zurueckgelesen mit `gratis3d`-Messskript, Selbsttest der Seite `runCheck()` stimmt ueberein):

| Was | Lauf 1 (ohne Bild) | Lauf 2 (mit Bild und Zusaetzen) |
|---|---|---|
| Teile mit Mesh | 10, flach | 21, Hierarchie (Tiefe bis 4) |
| Dreiecke | 2463 | 2456 (Budget 2500) |
| Massabweichung | +5,7 % Breite | 0,00 % (4,6 x 5,2 x 7,2) |
| Clips | 0 | 8 (idle, walk, alert, attack, hit, death, victory, respawn) |
| extras je Knoten | keine | glow-Flag und Farbe |
| indiziert | nein (277 KB) | ja (286 KB mit Clips) |
| Boden Y=0, Front -Z | ja | ja |
| Drehpunkte am Gelenk | nein | Rohre und Stiele ja |

Bild: `docs/neubau-360/modelle/gegner/vergleich_5wege_lavaslug.png` (Referenz, Blender-Eigenbau, generate_mesh, Claude Design 1 und 2, darunter 64-px- und 32-px-Graustufen; der Graustufentest ist wegen des Szenenhintergrunds nur eingeschraenkt aussagekraeftig, M-0630).

Urteil: Lauf 2 gleicht der Referenz deutlich mehr als Lauf 1 (graubraune, genietete Schale, dicke Lava, Zahnrad am Rand, orangefarbenes Maul), bleibt aber zu hoch und schmal (Stiele lang und duenn, Kuppel hoch, kein Lavatuempel, M-0629). `generate_mesh` trifft Schalenform und Farbe weiterhin am besten, hat aber keine festen Teile und eine matschige Textur. Der Blender-Eigenbau gleicht der Vorlage am wenigsten.

## Paket 0: Studio-Import (Stand 23.12.2026)
Im ganzen DataModel kein importiertes Modell (0 Treffer, M-0626). Das Studio des Nutzers ist deutsch (Datei, Importieren). Noch offen, bis der Nutzer die Wiederholung mit den deutschen Schritten macht.

## Paket 0, Ergebnis des Studio-Imports (23.12.2026 abends, Beweis B in der Edit-Ansicht)
Der Nutzer hat `lava_snail_bot_lava.glb` (v1, nicht v2) importiert. Gemessen und fotografiert (Bilder `docs/neubau-360/fotos/claude_design_import_vorne_studio.jpg`, `..._seite_studio.jpg`, `..._hinten_studio.jpg`, `..._weiss_neon_studio.jpg`):

| Frage | Ergebnis |
|---|---|
| Hierarchie | `lava_snail_bot_lava` (Model) > `lava_snail_bot` (Model) > je Teil ein Model `<teil>_Node` > MeshPart(s) |
| Teile | 10 Knoten werden 15 MeshParts: Knoten mit zwei Materialien ergeben ein Zweitteil mit Ziffer 2 (`base_slime2`, `shell2`, `eye_L2`, `eye_R2`, `lava_cracks2`) |
| Namen | MeshPart heisst wie der Knoten, exakt |
| Vertexfarben | kommen an und werden dargestellt (blaue Schale, orange Lava, schwarze Pupillen) |
| Part-Farbe und Material | Color 163,162,165 (Standardgrau), Material Plastic; das Grau verdunkelt die Vertexfarben, mit Color weiss und Neon an Leuchtteilen deutlich leuchtender |
| Masstab | 1 GLB-Einheit = 1 Stud; Teile-Box 4,86 x 5,32 x 7,39 wie in der GLB |
| Dreiecke | 2463 (per EditableMesh je Teil gelesen), gleich der GLB |
| Blickrichtung | Gesicht schaut nach +Z, im Spiel ist vorne -Z: 180 Grad drehen |
| Pivot | nach dem Import Boden-Mitte der Teile-Box; die erste Abfrage lieferte noch Platzierungswerte, Model:GetBoundingBox lag neben der Geometrie: Teile-CFrames lesen |
| Texturen | keine (TextureID leer) |

Folgen: `tools/referenzen/studio_bb_aus_import.luau` baut aus dem Import die Vorlage `BB_<Id>` (Boden Y 0, Mitte 0, gedreht, Color weiss, Attribut Glow); `EnemyService` kennt dafuer jetzt das Teil-Attribut `Glow` (Neon ohne Hex). Master-Prompt v2 (`claude_design/MASTER_PROMPT_v2.md`) verlangt Vertexfarben mit weisser Materialfarbe und ein Material je Teil. **Noch offen:** Import von v2 (flache Materialfarben, M-0643) und Test des Brueckenskripts am Import.

## Paket 0, Nachtrag v2-Import (23.12.2026 abends, Beweis B)
Datei `lava_snail_bot_v2_lava.glb` im Studio importiert und gemessen; Bilder `claude_design_v2_import_ohne_farbe_studio.jpg` (Edit) und `claude_design_v2_lavaslug_im_spiel_pc.jpg` (laufendes Spiel):

| Frage | Ergebnis |
|---|---|
| Teile | 21 MeshParts, flach unter dem Modell, Namen exakt wie in der GLB, je ein Motor6D an `RootPart` |
| Massen | Teile-Box 4,60 x 5,20 x 7,20 (Soll 4,6 x 5,2 x 7,2), Dreiecke 2456 |
| Farben | alle Color 163,162,165, keine SurfaceAppearance: flache Materialfarben gehen verloren (M-0649) |
| Clips | 8 KeyframeSequences in `ServerStorage.RBX_ANIMSAVES`, Dauern wie in der GLB, alle Loop = true (M-0650) |
| Blick | wie v1 nach +Z, Brueckenskript dreht um 180 Grad; im Spiel schaut das Gesicht auf den Spieler |
| Brueckenskript | `BB_LavaSlug` mit 21 Teilen, Boden Y 0, Box -2,3..2,3 x 0..5,2 x -3,6..3,6, Auge z -3,0; im Spiel gespawnt (22 Kinder), Neon an Augen und `mouth_glow`, Lavateile nicht Neon (M-0654) |

Lehre fuer jede neue Figur: Studio-Import messen, farblose Teile ueber Vertexfarben (Master v2 Regel C) oder Hex-Namen retten, Brueckenskript laufen lassen, im Spiel fotografieren, Testreste entfernen.

## Paket 8, Bedingungen und Upload (23.12.2026)
- Roblox-Seite `Games with Generative AI` gelesen (Stand 18.12.2026): gilt fuer KI im laufenden Spiel (Moderation, Alterseinstufung, Hinweise). Zu vorab erzeugten Modellen steht dort nichts. Besitz und Nutzungsrechte von `generate_mesh`-Modellen und Claude-Design-Modellen: unbekannt, weil Roblox-Nutzungsbedingungen und Anthropic-Bedingungen ueber die erlaubten Abruf-Adressen nicht lesbar sind (M-0671).
- Importer-Doku: Schalter `Upload to Roblox` ist standardmaessig AN und legt das Modell als neues Asset in Toolbox und Asset-Manager ab; AUS = nur Test. `Add to Workspace` gibt dem gespeicherten Spiel das Recht, das Asset zu nutzen.
- Open Cloud: Rechte `asset:read` und `asset:write` sind erteilt, freigegebene Upload-Ordner sind `assets/kenney`, `assets/badges`, `assets/blender/exports` (M-0672). Dateien aus `docs/` darf ich laut Skill nicht selbst verschieben.
