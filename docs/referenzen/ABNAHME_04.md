# Abnahme 04 – Boss-Modelle Teil 1 (3 Runden Blender)

Bauskript: `tools/referenzen/blender_bosse.py` (läuft nach `blender_modelle.py` und `blender_modelle2.py`).
Ausgabe: `assets/blender/bilderbuch/Boss_*.fbx`, Bilder `docs/referenzen/render/Boss_*/`.
Vergleich: Referenzbild `docs/referenzen/eingang/Boss_*_modell_v1.png` gegen Blender-Render, gleiche vier Ansichten.

Beweisstufe aller Zahlen: **C** (Blender-Render, nicht im Spiel). Ein Blender-Bild beweist nichts im Spiel.

| Boss | Dreiecke | Teile (Gruppen) | Silhouette | Proportionen | Farben | Details | Persönlichkeit | Lesbarkeit weit | Ergebnis |
|---|---|---|---|---|---|---|---|---|---|
| Tiefen-Krake | 6204 | 25 | 6 | 5 | 7 | 4 | 5 | 6 | **5,5 – Nacharbeit** |
| Moor-Mutter | 4226 | 16 | 6 | 6 | 8 | 4 | 6 | 7 | **6,2 – Nacharbeit** |
| Frost-Vorarbeiter | 2670 | 23 | 6 | 6 | 7 | 4 | 5 | 7 | **5,8 – Nacharbeit** |
| Magma-Schmied | 2158 | 21 | 5 | 5 | 6 | 3 | 5 | 6 | **5,0 – Nacharbeit** |
| Sturm-Admiral | 3876 | 23 | 4 | 4 | 7 | 3 | 5 | 5 | **4,7 – Nacharbeit** |

Alle fünf liegen unter 8. Drei Runden sind aufgebraucht. Regel: **Das alte Aussehen bleibt**, die Modelle werden **nicht** hochgeladen und **nicht** eingebaut. Die Dateien bleiben als Zwischenstand im Repo.

## Benannte Fehler (je Boss mindestens drei, Stand nach Runde 3)

**Tiefen-Krake**
1. Die vier unteren Fangarme sind runde Stümpfe ohne die gewellten Streifen und ohne Saugnapf-Ringe des Bildes; sie stehen zu gespreizt.
2. Die beiden oberen Arme enden in dünnen Gabeln statt in einer Greifzange und einem Anker mit Spitze; der Anker ist nur ein Ring.
3. Kopf hat keine Nieten, keine Nähte, kein Ohrenpaar aus Messing; Auge-Ringe sind einfarbig, nicht „Taucherbrille“.
4. Die zwei Rohre am Halsring fehlen, der Hals sitzt zu tief.

**Moor-Mutter**
1. Deckel sitzt zu flach und zu rund, der Henkel ist ein dünner Ring; Nieten am Rand fehlen.
2. Löffel schwebt, die Hand fehlt; die Arme sind gestreift statt gerillt (Ziehharmonika-Rohr).
3. Beine sind glatte Zylinder, keine Gelenke mit Kniekappen und Schrauben; Füße zu eckig.
4. Der Bauch-Bullauge-Ring hat kein Blasen-Inneres, nur eine violette Fläche; Mund zu klein.

**Frost-Vorarbeiter**
1. Kopf trägt eine Polizeimütze statt eines Grubenhelms; Stirnlampe fehlt als Hauptmerkmal.
2. Kristalle auf den Schultern sind Nadeln statt kantiger Eiskristall-Haufen.
3. Körper ist ein glatter Kasten ohne Panzerplatten, Gürtelschnalle, Klemmbrett; die Fäuste sind Kugeln.
4. Eisbart nur ein Klumpen, kein Schnauzer mit Spitzen.

**Magma-Schmied**
1. Kopf versinkt zwischen den Schultern; die Schweißmaske ist ein flacher Balken statt Helmschirm.
2. Die Zange rechts ist ein dünnes Dreibein und deutlich zu klein.
3. Hammer: Kopf zu klein im Vergleich zum Bild, Stiel gerade; die Schürze ist ein flaches Brett.
4. Atemmaske fehlt (nur ein Kegel), Rohre am Rücken zu glatt.

**Sturm-Admiral**
1. Rumpf ist ein Ei statt eines langen Bootsrumpfs mit Bug und Heck (Seitenansicht stimmt nicht).
2. Segel ist ein Ball und schwebt, das Bild zeigt ein faltiges Rechtsegel an der Rahe.
3. Propeller sind drei Stäbe, keine Schraubenblätter; Beine fehlen als Streben mit Fuß.
4. Mütze ist ein Hut, keine Kapitänsmütze mit Schirm und Zahnrad-Abzeichen; Kanonen ohne Rohrwulst.

## Allgemein
- Der Baukasten (Kugeln, Quader, Rohre) trägt Figuren mit klaren Formen (Moor-Mutter, Krake), nicht aber die feinen Plattenpanzer der Roboter-Bosse. Für Stufe 8 braucht es Panzerplatten, Nähte und Nieten als eigene Teile; das ist im nächsten Anlauf einzuplanen und kostet Dreiecke (Limit je Boss 8000, aktuell 2158–6204).
- Fehler im Skript, die ich gefunden und behoben habe: `cyl(..., radius2)` statt `bevel` im Zangen- und Bart-Aufruf (erzeugte Kegel), Propellerblätter lagen flach. Beides in Runde 2/3 behoben.
- Nicht gebaut: Hafenkrabbe, Gold-Koloss, Himmelswal, Schlacken-Herz, Netz-Wächter, Kern-Herrscher, Glocken-Leviathan, Uhrwerk-Sphinx (Teil 2).
