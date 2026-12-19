# Abnahme 06 – Boss-Modelle, Runde 5 (alle 13 neu geformt)

Skripte: `tools/referenzen/blender_bosse.py` bis `blender_bosse5.py` (spätere Dateien überschreiben frühere Einträge in `MODELS`).
Neu: `tools/referenzen/silhouette.py` legt Referenzbild und Blender-Render übereinander (rot = Bild, blau = Modell, violett = Deckung) und misst die Deckung (0–1). Ergebnis liegt je Boss als `docs/referenzen/render/<Boss>/umriss.png`.

Beweisstufe **C** (nur Blender). Die Deckung misst nur den Umriss, nicht Farben und Details. Bei Schlacken-Herz und Hafenkrabbe ist die Messung unzuverlässig, weil sich dort die Bildansichten berühren; dort zählt nur der Augenschein.

| Boss | Dreiecke (Limit 8000) | Deckung vorne / Seite | Meine Note | Vorher |
|---|---|---|---|---|
| Gold-Koloss | 4876 | 0,74 / 0,84 | 7,5 | 7,0 |
| Uhrwerk-Sphinx | 7274 | 0,88 / 0,68 | 7,0 | 5,5 |
| Frost-Vorarbeiter | 4242 | 0,69 / 0,79 | 7,0 | 6,3 |
| Magma-Schmied | 3718 | 0,73 / 0,74 | 7,0 | 5,2 |
| Glocken-Leviathan | 5512 | 0,74 / 0,51 | 7,0 | 6,8 |
| Moor-Mutter | 7856 | 0,73 / 0,68 | 6,8 | 6,3 |
| Schlacken-Herz | 5090 | (unsicher) | 6,8 | 6,5 |
| Himmelswal | 4230 | 0,61 / 0,57 | 6,8 | 6,0 |
| Tiefen-Krake | 7906 | 0,65 / 0,68 | 6,8 | 6,0 |
| Sturm-Admiral | 7274 | 0,70 / 0,62 | 6,8 | 5,0 |
| Netz-Wächter | 2374 | 0,63 / 0,64 | 6,5 | 7,0 |
| Hafenkrabbe | 3532 | (unsicher) | 6,5 | 6,5 |
| Kern-Herrscher | 4546 | 0,57 / 0,66 | 6,0 | 5,5 |

Keiner erreicht 8. Deshalb bleibt überall das alte Aussehen, nichts hochgeladen, nichts eingebaut. Der Netz-Wächter ist gegenüber Runde 4 schlechter geworden (Schild zu groß, Kopf zu eckig); das ist mein Fehler dieser Runde.

## Was jetzt ähnlicher ist
Moor-Mutter als Kürbis aus zwei Kugeln mit Deckel, Ladekugel und Eiern. Schlacken-Herz mit Herzkerbe, langen Rohrbeinen, drei Schloten mit Dampf. Himmelswal mit Korb an Seilen, Bullaugen-Propellern, Rauchrohr. Hafenkrabbe als Blechdose mit Augenstielen, Korken, Periskoprohr. Sturm-Admiral als Boot mit Kajüte, Kapitänsmütze, Mast, Kanonen und vier Beinen mit Schrauben. Krake mit acht gestreiften Fangarmen, Taucherhelm und Ventilrad. Sphinx mit Nemes-Kopftuch, Uhr, Zahnrad, Schwanz mit Kugel. Glocke schräg mit Zähnen, Laterne, Kette und Anker.

## Größte Fehler (Stand jetzt)
- **Gold-Koloss:** Finger nur als Kugeln; Tresortür ohne Riegel; Zahnrad-Detail klein.
- **Sphinx:** Gesicht verschwindet im Kopftuch (gleiche Farbe); Beine zu rund; Tuch ohne Falten.
- **Frost:** Kristalle noch Kegel statt Kristallhaufen; Gesicht fehlt unter dem Bart.
- **Magma:** Kopf winzig zwischen Schultern; Zange rechts ein Dreibein.
- **Glocke:** Seitenansicht nur 0,51 Deckung, Fin-Beine zu flach; Laterne ohne Käfig-Muster.
- **Moor-Mutter:** Arme zu weit vom Körper, Hut schwebt; Löffel zu rund.
- **Schlacken-Herz:** Beine zu dünn; Lavarisse nur als Striche.
- **Himmelswal:** Schwanzflosse sieht aus wie zwei Blasen; Mund nur eine Linie.
- **Krake:** Zangen und Anker zu klein; Fangarme ohne Saugnäpfe (Dreiecks-Limit).
- **Admiral:** Mütze flach wie ein Pfannkuchen; Segel Wolkenkugeln statt Stoff; Füße aus Pappe.
- **Netz-Wächter:** Kopf zu eckig, Schild zu groß, keine Gelenke an den Armen.
- **Krabbe:** Beine Stäbe, Klauen ohne Zähne; Körper ohne Henkel.
- **Kern-Herrscher:** Schultern wirr, Hände schweben zu klein.

## Nächste Schritte
Eine Runde pro Boss gezielt an der größten Abweichung; danach Liste „VOR dem Hochladen“ (Anzahl, Größe) und Dein Ja.

## Nachtrag: gezielte Runde (vier Bosse)
| Boss | Dreiecke | Deckung vorne / Seite | Note | Änderung |
|---|---|---|---|---|
| Uhrwerk-Sphinx | 7814 | 0,88 / 0,69 | 7,5 | helle Gesichtsplatte, dunkle Kopftuch-Streifen, leuchtende Augen |
| Sturm-Admiral | 7562 | 0,70 / 0,62 | 7,0 | gewölbte Mütze mit Band, Segel mit Stofffalten |
| Netz-Wächter | 2374 | 0,67 / 0,63 | 6,8 | Schild kleiner und näher, Kopf abgerundet |
| Kern-Herrscher | 4954 | 0,58 / 0,67 | 6,5 | Hände mit Fingerblöcken, Gold-Manschetten |
Kraken, Moor-Mutter, Hafenkrabbe, Himmelswal und Glocke blieben unverändert (Dreiecks-Limit bzw. kein Eingriff in dieser Runde).

## Nachtrag 2: Neubau Kern-Herrscher und Hafenkrabbe (`blender_bosse6.py`)
Beweisstufe C. Ausserdem getestet und verworfen: Huelle aus Vorne- und Seitenumriss (`huelle_*.py`): verzerrt, 194.000 Dreiecke, nicht benutzbar.
| Boss | Dreiecke | Note | Was jetzt stimmt | Groesste Fehler |
|---|---|---|---|---|
| Kern-Herrscher | 5836 | 7,0 | Krone mit 8 Zacken, Goldscheibe auf der Brust, gestufter Bohrer, Haende mit Fingern | Schultern zu rund und flach, Kopf zu kantig, Umhang fehlt als Falten, Umriss-Deckung nur 0,56 |
| Hafenkrabbe | 2844 | 7,0 | offene Zangen mit zwei Backen, dicke Beine mit Knien, Augen auf Staengeln, Rohr mit Kork | Beine ohne Fuss-Spitzen, Zangen ohne Zaehne, Deckung 0,47 (unsicher) |

## Nachtrag 3: Netz-Waechter neu, Himmelswal nachgebessert (Stufe C)
| Boss | Dreiecke | Deckung vorne / Seite | Note | Was jetzt stimmt | Groesste Fehler |
|---|---|---|---|---|---|
| Netz-Waechter | 3636 | 0,63 / 0,72 | 7,2 | dunkle Rüstung mit Goldringen, Fernseher-Kopf mit rosa Augen und Ohr-Scheiben, Schild mit rosa Rand, Stab mit rosa Spitze | Schild zu breit, Hände klobig, Kabel fehlen fast, Fuesse zu flach |
| Himmelswal | 4636 | 0,57 / 0,56 | 7,0 | Lächeln, Augenlichter, kleinere Schwanzflosse | Kopf zu rund (Bild: breiter, Hörner), Propeller zu klein, Schwanz zu dünn |

## Nachtrag 4: Schlacken-Herz neu (`blender_bosse7.py`, Stufe C)
| Boss | Dreiecke | Note | Was jetzt stimmt | Groesste Fehler |
|---|---|---|---|---|
| Schlacken-Herz | 5516 | 7,2 | Kupferfarbe, kurze Knie-Beine mit Messingringen, Stahlgurte, grosse Augen, Gitter-Maul, zwei geknickte Dampfrohre | Gurte zu duenn und ohne Nieten-Reihe, Lava-Risse nur wenige Striche, Maul ohne Rahmen-Zaehne, Herzkerbe oben zu flach |

## Nachtrag 5: Frost-Vorarbeiter und Magma-Schmied nachgebessert (`blender_bosse8.py`, Stufe C)
| Boss | Dreiecke | Deckung vorne / Seite | Note | Was jetzt stimmt | Groesste Fehler |
|---|---|---|---|---|---|
| Frost-Vorarbeiter | 4592 | 0,69 / 0,80 | 7,3 | blaue Schulterpanzer mit Goldkanten statt oranger Kugeln, kleinere Helmkrempe | Gesicht unter dem Bart nur ein weisser Klumpen, Kristalle zu duenn, Faeuste ohne Finger, Koerper zu kastig-breit |
| Magma-Schmied | 3962 | 0,74 / 0,75 | 7,3 | Kopf gross mit Gasmaske, zwei Filtern, orangen Augen in Goldringen, Schweisserkappe | Zange rechts nur Dreibein, Schuerze flach, Arme zu rund statt gepanzert, kein Hammerkopf-Detail |

## Nachtrag 6: Sturm-Admiral nachgebessert (`blender_bosse9.py`, Stufe C)
| Boss | Dreiecke | Deckung vorne / Seite | Note | Was jetzt stimmt | Groesste Fehler |
|---|---|---|---|---|---|
| Sturm-Admiral | 7044 | 0,69 / 0,58 | 7,2 | Segel als Stoff mit Falten und Rahen statt Wolkenkugeln, Muetze kleiner und tiefer | Muetze ohne Schirm-Form und Wappen, Propeller-Beine als Pappe, Rumpf zu rund (Bild: Bootsform mit Kiel), Segel im Bild breiter und gewoelbt |
Moor-Mutter und Krake angesehen: bereits nah am Bild, keine Aenderung in dieser Runde (offene Fehler: Moor-Mutter Loeffel/Arme, Krake Fangarme duenner als im Bild).

## Nachtrag 7: Sphinx-Kopf (`blender_bosse10.py`, Stufe C)
| Boss | Dreiecke | Deckung vorne / Seite | Note | Aenderung | Groesste Fehler |
|---|---|---|---|---|---|
| Uhrwerk-Sphinx | 7814 | 0,89 / 0,65 | 7,5 | Kopf um 20 Prozent flacher und 14 Prozent breiter | Nemes-Tuch ohne Flaerung zu den Schultern, Gesicht klein, Beine rund, Zahnrad ohne Zaehne |
Gold-Koloss: Versuch mit Nieten- und Naehtringen sah wie lose Draehte aus (schlechter), zurueckgenommen; FBX bleibt wie in ABNAHME_06 Nachtrag 1 (Note 7,5).

## Nachtrag 8: Frost und Moor-Mutter (`blender_bosse11.py`, Stufe C)
| Boss | Dreiecke | Note | Aenderung | Groesste Fehler |
|---|---|---|---|---|
| Frost-Vorarbeiter | 4928 | 7,5 | dichte Eiskristall-Haufen auf beiden Schultern, Finger-Rillen an den Faeusten | Gesicht unter Bart nur Klumpen, Koerper zu kastig, Kristalle alle gleich gross |
| Moor-Mutter | 7980 | 7,0 | langer Loeffelstiel in der linken Hand (Kugel wird zur Loeffelschale) | Dreiecke knapp am Limit, Arme zu weit vom Koerper, Hut schwebt, Loeffelschale zu rund |
Sphinx: Kopftuch-Lappen als Bloecke probiert, sah schlechter aus und riss das Dreiecks-Limit (8238); verworfen, FBX bleibt auf Nachtrag 7 (7814).
