# Abnahme 05 – alle 13 Boss-Modelle in Blender (Stand nach Runde 4)

Skripte: `tools/referenzen/blender_bosse.py` (5 Bosse), `blender_bosse2.py` (8 Bosse), `blender_bosse3.py` (Panzerplatten, Nieten, Nähte für die ersten 5).
Beweisstufe: **C** (Blender-Render gegen Referenzbild, nicht im Spiel). Nichts hochgeladen, nichts eingebaut.

Die Noten sind meine Schätzung nach Silhouette, Proportionen, Farben, Details, Persönlichkeit und Lesbarkeit aus der Ferne. Ein 8 oder mehr gibt es nicht. Deshalb ersetzt kein Modell das alte Aussehen.

| Boss | Dreiecke (Limit 8000) | Note | Größte Fehler |
|---|---|---|---|
| Gold-Koloss | 4184 | 7,0 | Beine zu kurz und eckig; Tresortür ohne Scharniere und Riegel; Finger sind Kugeln; Schultern ohne Nieten |
| Netz-Wächter | 2120 | 7,0 | Schild hat keinen Griff und keine Facetten; Körper zu glatt, keine Kabel; Antennen ohne Zickzack; Stab zu dünn |
| Glocken-Leviathan | 3572 | 6,8 | Zähne zu klein und zu weiß; Laterne ohne Gitterkäfig; Kette und Anker von vorn unsichtbar; Flossen flach |
| Schlacken-Herz | 3048 | 6,5 | Beine wie Holzstäbe statt Rohre mit Kniegelenk; Lavarisse fehlen als Muster; Schlote zu geradlinig; kein Dampf |
| Hafenkrabbe | 2888 | 6,5 | Beine sind Stäbe; Zangen ohne Zacken; Körper ohne Deckelnaht und Griffe; Mund kein Zahnrad-Mund |
| Moor-Mutter | 6774 | 6,3 | Deckel noch zu flach; Löffel ohne Hand; Arme gestreift statt Ziehharmonika-Rohr; Bullauge ohne Blasen |
| Frost-Vorarbeiter | 4494 | 6,3 | Kristalle bleiben Nadeln; Fäuste sind Kugeln; Helm hat noch keine Krempe-Schräge; Bart ein Klumpen |
| Tiefen-Krake | 7800 | 6,0 | Arme enden in Gabeln statt Zangen und Anker; Fangarme ohne Wellenstreifen; Kopf-Nähte nur als Reifen |
| Himmelswal | 3186 | 6,0 | Flügel-Propeller sind Streifen, keine Schraubenblätter; Schwanzflosse zu klein; Korb ohne Flechtmuster; kein Nietenkopf auf Rumpf |
| Uhrwerk-Sphinx | 2924 | 5,5 | Körper ein Klumpen statt Löwe mit Pfoten und Schulter; Kopf zu klein; Tuch ohne Falten; Zahnrad flach |
| Kern-Herrscher | 3878 | 5,5 | Hände schweben ohne Gelenk, zu klein; Brust-Kern ohne Fassung; Umhang kaum sichtbar; Bohrer ohne Spirale |
| Magma-Schmied | 3506 | 5,2 | Zange rechts nur ein Dreibein; Kopf zwischen den Schultern, Maske unklar; Rohre am Rücken zu glatt |
| Sturm-Admiral | 6576 | 5,0 | Rumpf zu rund (kein langes Boot); Segel ein Ball; Propeller als Stäbe auf Beinen; Mütze zu hoch |

## Was jetzt neu ist
- Panzerplatten, Nähte, Nieten und Gürtelteile sind eigene Teile (nur an Boss 1–5 nachgerüstet; 6–13 haben Nieten und Ringe schon im ersten Bau).
- Alle 13 liegen unter 8000 Dreiecken. Das Rivet-Mesh wurde auf 5×3 gesenkt, weil Kraken (9080) und Moor-Mutter (8438) sonst über dem Limit lagen.
- Beweglich getrennt: Köpfe, Arme/Zangen, Propeller, Schlote, Schwanz, Ketten, Hände je eigene Gruppe, Füße bei Z=0, vorne −Y.

## Eigene Fehler dieser Runde
- Fehlerhaft: Schild des Netz-Wächters erst als Seiten-Platte (YZ) gebaut, stand edge-on und frei im Raum. In Runde 2 auf XZ gedreht.
- Fehlerhaft: Propellerblätter des Himmelswals erst in falscher Ebene (von vorn unsichtbar). Auf 3 Blätter geändert; sehen aber noch wie Streifen aus.
- Meine Zusage „Panzerplatten für alle fünf“ ist nur teilweise erfüllt: Gesichtszüge und Zangen der Roboter-Bosse sind weiter Quader/Kugeln.

## Nächste Schritte
1. Weitere Runde an den drei besten (Gold-Koloss, Netz-Wächter, Glocken-Leviathan), um 8 zu erreichen.
2. Erst danach: Liste „VOR dem Hochladen“ (Anzahl, Größe) und Dein Ja; dann Einbau mit Rückfall auf die alten Formen.
