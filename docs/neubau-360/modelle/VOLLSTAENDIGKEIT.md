# Vollstaendigkeit der Claude-Design-Fertigung (24.12.2026)

Gemessen mit `tools/referenzen/vollstaendigkeit.py` (Stufe C, Skript; Bildurteile Stufe D). Rohausgabe des Skripts: `VOLLSTAENDIGKEIT_roh.md`.

## 1. Soll gegen Ist
| Was | Soll (Code) | Ist (Pakete) | fehlt | Ursache | Behebung |
|---|---|---|---|---|---|
| Gegner (EnemyConfig) | 40 | 40 | 0 | | |
| Bosse (BossConfig) | 12 | 12 | 0 | | |
| Begleiter (PetConfig) | 8 | 8 | 0 | | |
| Titanen | 5 Klassen im Code (MK1 bis MK5) | 20 Pakete (Titan01 bis Titan20) | Zuordnung | Die 20 Namen stammen aus Gemini-Bildern, nicht aus TitanConfig; keine ID verbindet sie | Entscheidung des Users noetig (M-0698). Titanen sind in der Planung die letzte Welle, bis dahin kein Schaden |
| Hafen-Gegner (WorldConfig Harbor) | 4 (RustMouse, ScrapCrab, GullDrone, BoltHopper) | 0 Pakete, 0 EnemyConfig-Eintraege | 4 | Startzone wird von ScrapSprinterService und alten Blender-Modellen bedient; Namen stehen nur in WorldConfig | Claude (naechster Lauf): klaeren, welche echten Gegner die Startzone zeigt (M-0699) |
| Geheiminseln (SecretIsles) | 4 Gegner + Boss_GoldWhale | 0 | 5 | Zone noch nicht gebaut, BossConfig kennt Boss_GoldWhale nicht | spaeter; kein Paket vor Zonenbau (M-0699) |
| Pflichtdateien je Paket | 80 | 80 PROMPT, 80 ANLEITUNG, 80 mit Bild, 80 mit Zielgroesse/Budget/Glow | 0 | | |
| Konkrete Teileliste je Paket | 80 | 0 | 80 | Alle Pakete schreiben "4 bis 8 figure-specific parts you name yourself"; deshalb kam LavaSlug mit base_or_stem, top_shell_or_petals | Teiletabelle und Hex-Tabelle je Paket (v3, M-0695) |
| Hex-Palette je Paket | 80 | 0 | 80 | Farben stehen nur im Referenzbild | wie oben; Hex per `bild_pruefen.py`-Farbextrakt vorschlagen |
| v2-Gemini-Prompts (nachbesserung2) | 206 Kandidaten + Bild 271 = 207 | 129 | 77 (+271) | Lauf wegen Nutzungsgrenze gestoppt | Claude (naechster Lauf), Stapel zu je 10 |
| Modelle geliefert (GLB in ausgabe) | 80 | 3 (LavaSlug, SnowGolem, CamoStalker) | 77 | Fertigung steht am Anfang | Wellenplan in `LIMIT_PLAN.md` |

Waisen: Paket ohne ID im Code (ausser Titanen): keine. ID im Code ohne Paket: keine.
Fehlende v2-Prompts (Dateinamen ohne `_v2.md`): REF_ART_035_Himmel_Tag, REF_ART_036_AbgrundWrack_Tag, REF_ART_037_SaeureMoor_Tag, REF_ART_038_NeonSpielplatz_Tag, REF_ART_039_ZahnradWueste_Tag, REF_ART_040_Reaktorkern, REF_ART_041_Hafen_Abend, REF_ART_225_Shake, REF_BOSS_082_Titan11_RaketenRoller, REF_BOSS_083_Titan12_EisZermalmer, REF_BOSS_084_Titan13_LavaSchmelzer, REF_BOSS_085_Titan14_MoosGolem, REF_BOSS_086_Titan15_NeonNarr, REF_BOSS_087_Titan16_SandSkorpion, REF_BOSS_088_Titan17_WolkenKite, REF_BOSS_089_Titan18_AnkerRiese, REF_BOSS_090_Titan19_Uhrturm, REF_BOSS_092_Schwachstellen, REF_BOSS_093_Teile_Zerlegung, REF_BOSS_094_Schadensstufen, REF_BOSS_102_Titan_Groesse, REF_BOSS_103_Titan_Idle, REF_BOSS_104_Titan_Gesichter, REF_BOSS_105_Titan_Mutationen, REF_BOSS_110_Kontaktbogen_Titanen, REF_BOSS_111_RostKrake_3Ansichten, REF_BOSS_133_NetzWaechter_Phasen, REF_BOSS_134_NetzWaechter_Arena, REF_BOSS_135_KernHerrscher_3Ansichten, REF_BOSS_136_KernHerrscher_Phasen, REF_BOSS_137_KernHerrscher_Arena, REF_BOSS_138_Himmelswal_3Ansichten, REF_BOSS_139_Himmelswal_Phasen, REF_BOSS_140_Himmelswal_Arena, REF_BOSS_141_GoldKoloss_3Ansichten, REF_BOSS_278_Gegner_Reaktorkern_Modellbogen, REF_BOSS_282_Titan_Rueckseite_Detail, REF_BOSS_283_Titan_Teile_fallen_ab, REF_CHAR_167_Begleiter_Jaeger, REF_CHAR_168_Begleiter_Schildi, REF_CHAR_169_Begleiter_Goldi, REF_CHAR_170_Begleiter_NeuA, REF_CHAR_171_Begleiter_NeuB, REF_CHAR_173_Begleiter_Mutationen, REF_CHAR_176_Begleiter_Posen, REF_CHAR_295_Figur_Ausruestung_Seite_Stufen, REF_CHAR_296_Emote_Posen_ohne_Gesichter, REF_ITEM_017_Startausruestung_Stufe1, REF_ITEM_151_Blade_Stufen, REF_ITEM_152_PackStrap_Stufen, REF_ITEM_153_Boots_Stufen, REF_ITEM_154_Helmet_Stufen, REF_ITEM_155_Gloves_Stufen, REF_ITEM_156_Jetpack_Stufen, REF_ITEM_157_Hoverboard_Stufen, REF_ITEM_174_Eier, REF_ITEM_179_Schrottteile, REF_UI_019_Erste5min_02_Titanfall_EN, REF_UI_020_Erste5min_03_ErsterSchnitt_EN, REF_UI_021_Erste5min_04_Beute_EN, REF_UI_023_Erste5min_06_Verkaufen_EN, REF_UI_269_Shop_Geraete_EN, REF_UI_270_Kontaktbogen_Fenster, REF_UI_290_Icon_Raster_Reiter_Status, REF_UI_305_Gegnerleiste_Typfarben_Elite, REF_UI_311_Tutorial_Zeiger_und_Tippringe, REF_VFX_096_Absturz_Storyboard, REF_VFX_098_Zerlegen_Storyboard, REF_VFX_100_Landezone, REF_VFX_101_Titan_Himmel, REF_VFX_160_Aufwertung, REF_VFX_175_Schluepfen, REF_VFX_191_Sparks, REF_VFX_192_Steam, REF_VFX_230_Kontaktbogen, REF_VFX_279_Gegner_Angriffsauftakt_Nahkampf, REF_VFX_308_Status_Marker_ueber_Gegnern

## 2. Welche Spielobjekte haben noch gar kein Modell und keine Referenz (nur was im Code steht, Stufe D)
| Prio | Objekt | Beleg im Code | Referenzbild vorhanden |
|---|---|---|---|
| 1 | Hafen-Gegner RustMouse, ScrapCrab, GullDrone, BoltHopper | WorldConfig Zeile 89 | Bogen 271 (Blechflitzer, Hafenkrabbe als Zeichnungen), kein Paket |
| 2 | Werkzeuge/Schneider je Stufe | `GearConfig` (10 Eintraege), REF_ITEM_189/151 | ja (Bilder), kein 3D-Paket |
| 3 | Gadgets (14) | `GadgetConfig` | keine REF_ITEM-Bilder dazu |
| 4 | Andockplatz-Skins (5) | `DockSkinConfig` | nein |
| 5 | Reliquien (4) | `RelicConfig` | nein |
| 6 | Truhen, Eier, Beute | REF_ITEM_174, 184 | ja (2D) |
| 7 | Wildlife je Zone (mind. 10 je Zone geplant) | WorldConfig `wildlife` | nein |
| 8 | Drohnen, Fahrzeuge, Schilder, Gebaeude | `DroneWindow`, `SignController`, `GEB_verkaufsstand.fbx` | teilweise |
Alle Zeilen: nur Liste, keine neuen Spielinhalte erfunden. Props nutzen das Budget PROP 1500 des Masters.

## 3. Frage 1 verbindlich: sind die Prompts endgueltig?
| Datei | Stand | Grund | Was aendert es |
|---|---|---|---|
| `MASTER_PROMPT_v2.md` | **eingefroren** (bleibt als Reserve und Vergleichswert) | Basis der gelieferten GLB | nichts; Aenderung nur als neue Datei |
| `pakete/*/*/PROMPT.md` (80) | **eingefroren bis zum Messversuch**, danach veraltet fuer Massenlauf | enthalten Master v2 mit Widerspruechen (5 gegen 2 Prozent, attack1 gegen attack) und ohne Teiletabelle | Ergebnis Messversuch (`MODELLVERGLEICH.md`) |
| `pakete/*/*/PROMPT_schlank.md` (4 Testpakete) | **offen (Kandidat v3)** | Messvariante: nur GLB, feste Clipnamen, Teiletabelle zuerst | wird nach Lauf 4 Standard oder verworfen |
| `ANLEITUNG.md` je Paket | offen | sagt nichts zu Modellwahl und Limit | wird nach Messversuch ergaenzt |
| `gemini_auftraege/nachbesserung2/*_v2.md` (129) | **eingefroren** je Bild, sobald das neue Bild vorliegt | Fehlerbild wird durch das neue Bild geprueft | neue Version `_v3` nur, wenn das neue Bild den Fehler wiederholt |
| `gemini_auftraege/nachbesserung/*.md` (9 alt) | veraltet | ersetzt durch `_v2` | nichts, bleibt als Archiv |
| `gemini_auftraege/00_ANLEITUNG.md` (Schutzregeln) | offen | waechst mit jedem neuen Fehlerbild | Regel nur ergaenzen |

**Neue Version (_v3) wird ausgeloest durch:** (1) das Ergebnis zeigt denselben Fehler wie die Fehlerzeile des v2-Prompts, (2) eine neue Projektregel (Budget, Clipliste, Zielgroesse) aendert sich, (3) ein Messversuch zeigt eine bessere Fassung. Alte Versionen werden nie ueberschrieben oder geloescht.
