# Was an unserem Vorgehen fehlt (Stand 20.12.2026)

1. **Tausch-Fenster:** `FeatureFlags.TRADE = false` ist Absicht. Meine Frage aus Runde 17 war falsch gestellt und ist hinfaellig.
2. **Fehlende Fenster, Reihenfolge:** zuerst Kaufbestaetigung (jeder Kauf, schuetzt vor Fehlklick, Geld-Risiko), dann Offline-Verdienst (Grund, morgen wiederzukommen, klein), dann Tod/Sieg (Spielgefuehl), dann Ladebildschirm (erster Eindruck, haengt am Vorladen), Glueckrad erst mit Quoten-Anzeige (Roblox-Regel fuer Zufallskaeufe), Update-Log zuletzt.
3. **Animation mit Bildern:** Wippen und Druck-Federn bleiben Code (UIScale, billiger). Bilder lohnen bei Glanz-Streifen auf Seltenheits-Rahmen: ein Streifen-Bild, das ueber den Rahmen laeuft.
4. **Seltenheits-Rahmen:** schon da (Gewoehnlich, Selten, Episch, Legendaer, Mythisch, Geheim = sechs Stufen). Es fehlt nur der Einbau in Buch und Werkstatt.
5. **Ton-Satz:** `UiKit` bekommt nach dem Umbau drei Haken (Klick, Kauf, Fehler) auf `AsphaltAudioAssets`. Ton selbst fuellst Du spaeter.
6. **Speicher am Handy:** 13,1 MB Download, im schlimmsten Fall 60 MB Bildspeicher, realistisch 3 bis 8 MB je Fenster (siehe VOR_DEM_HOCHLADEN.md).
7. **Vorladen:** Ohne `ContentProvider:PreloadAsync` auf die Fensterbilder poppen Knoepfe beim ersten Oeffnen auf. Kommt in den Umbau (Start-Leiste und Shop zuerst).
8. **Hover zaehlt nur am PC:** am Handy gibt es kein Hover. Die 17 fehlenden Hover-Bilder sind deshalb nicht dringend.
9. **Text auf Bildknoepfen:** die Bilder haben keine Schrift (gut fuer Deutsch und Englisch), die Schrift liegt als Text darueber und braucht Kontrast: weiss mit dunkler Kontur wie heute.
10. **Zeichen im Bild:** fuenf Symbole tragen ein ?, i oder !. Das widerspricht Deiner Regel. Entscheidung von Dir noetig (Prompts in NACHBESSERUNG_01.md, Teil C).

## Ideen vom 21.12.2026 (Phase E)
1. Bildtest-Skript: jede UiKit-Kennung einmal im Spiel instanziieren und Fehlendes melden (die Konsolen-Warnung zeigt es heute nur bei Benutzung).
2. Farbenblind-Modus fuer Seltenheit: Form oder Muster statt nur Farbe.
3. UI-Groesse in den Einstellungen fuer kleine Handys.
4. Gamepad-Auswahlreihenfolge in jedem neuen Fenster pruefen.
5. Fenster hüpfen beim Oeffnen leicht und klingen kurz, aber nicht bei LowVfxMode oder MuteAudio.
6. Skeleton-Lader statt leerer Karten, solange Daten kommen.
7. NEU-Plakette auf Karten mit ungesehenem Inhalt (Bild kommt aus NACHBESSERUNG_02 B, ohne Text).
8. Ein-Knopf-Modus fuer ganz kleine Kinder: eine grosse Hauptaktion.
9. Pruefliste "10-Jaehriger am billigen Handy" je Fenster.
10. Speicher-Waechter: Szenenbilder (Ladebildschirme, Hintergruende) entladen, wenn das Fenster lange zu ist.

- Geldsenke fuer Reiche (21.12.): nach der letzten Shop-Stufe unendliche „Prestige-Stufen“ mit steigendem Preis, nur Anzeige im Shop, Wirkung ueber vorhandene Felder (Entwurf, braucht Balance-Rechnung).

## Runde 23.12.2026 (Etappe B, Gegner-Welt): zwoelf neue Ideen
1. Gegner-Tagesakte: jeden Tag ein Gegnertyp im Sammelbuch hervorgehoben; erster Sieg fuellt die Karte (aus Bild 308, selbst gezeichnet).
2. Schwaeche-entdeckt-Moment: beim ersten Treffer auf die echte Schwachstelle kurzes Aufleuchten und ein gezeichnetes Symbol, keine Zahl.
3. Spotter-Abzeichen: wer alle 40 Gegnertypen mindestens einmal gesehen hat, bekommt einen Rahmen um das Boss-Portraet.
4. Warnflaechen mit Muster (Streifen, Punkte) schaltbar, auch fuer Spieler ohne Farbschwaeche (Bild 304).
5. Gegnerleisten-Farbe je Typ; im Optionsfenster eine Typ-Legende aus gezeichneten Marken.
6. Hoer-Ersatz: jedes Angriffs-Geraeusch bekommt ein Blitzsymbol am Rand in Richtung des Gegners (fuer Spieler mit Stummschaltung).
7. Gegner-Fairness-Tabelle als automatischer Test: Auftakt unter 0,6 s oder Trefferflaeche groesser als Warnflaeche schlaegt Alarm.
8. Handy-Sparmodus automatisch: unter 30 Bildern pro Sekunde werden Rauch, Brocken und Funken still reduziert (nur aus vorhandenen Attributen).
9. Boss-Medaille als Rahmen um die Bossleiste (Bild 284 nur als Idee, selbst gezeichnet).
10. Gegner-Formationen: Heiler stehen hinter Tanks, Spucker im Halbkreis; Aufstellung aus Bild 307.
11. Beute-Teile je Gegnertyp sichtbar (Beutel-Anzeige zeigt das Teil statt nur Zahlen).
12. Todes-Animation je Typ: Schwarm platzt zu Kugeln, Bluete welkt, Lauerer versinkt (Bild 303).
13. Hint-Bild-Bogen: je Gegner ein heller Einzelbild-Zuschnitt ohne Rauch, damit `generate_mesh` sauber arbeitet (Schnitt-Skript mit Liste).
14. Texturfaerbung per Skript: erzeugte Texturen aufhellen und flaechiger machen, damit sie zum Spielzeugstil passen.
15. Rauch, Funken und Eis als Partikel statt als feste Klumpen im Modell (AnglerBot-Lampe, Turret-Dampf).
16. Teile-Vertrag je Gegner (`cannon`, `mouth`, `eyes`) und Auftakt-Posen, die diese Teile bewegen statt nur die Wurzel.
17. Eine Handy-Pruefszene: 20 erzeugte Gegner gleichzeitig, Bildrate und Texturspeicher auf Knopfdruck.
18. Rezept-Wiederaufbau: ein Studio-Skript liest `rezepte.json` und baut die `BB_`-Vorlage ohne neue Erzeugung.
19. Gegner-Bibel-Karte: Referenz, Eigenbau, erzeugtes Modell nebeneinander im Spielbuch (Sammelalbum der Gegner).
20. Neon-Augen als Standardteil: eine kleine Augen-Vorlage, die jedes erzeugte Modell bekommt (Hex je Zone).
21. Poly-Haven-Texturen (CC0) fuer Boden und Kulissen nach dem Addon-Update pruefen.
22. Zonenweise Umstellung mit Vorher/Nachher-Foto je Gegner im Album `docs/neubau-360/fotos`.
23. Neutralhintergrund-Schalter in der Claude-Design-Seite (Himmel und Boden aus), damit Umrisstests sauber sind.
24. Lavapfuetze, Pfuetzen-Spritzer und Rauch als eigene Teile `lava_pool`, `steam_L/R` in jedem Lava-Gegner-Brief.
25. Teile-Zusammenlegen-Schalter im Export: Teile gleicher Farbe zu einem Mesh verschmelzen (weniger MeshParts im Spiel).
26. Zonen-Palette als Parameter: dieselbe Schnecke in 6 Zonenfarben als billige Zusatzgegner.
27. Test 38: Spielnamen-Export der GLB (`<Id>__<teil>__<HEX>`) gegen `MESH_GLOW` pruefen.
28. Kontaktbogen-Knopf der Seite automatisch per `__snail` fuer jedes Modell erzeugen lassen und im Spielbuch ablegen.
29. Dreh-Teller-Renderbild je Figur aus der Seite als Sammelalbum-Karte.
30. Pupillen-Blick: die Seite liefert eine Tabelle, welche Teile dem Spieler nachschauen (look_at), damit das Spiel es nachbaut.
31. Fehlerseite: die Seite zeigt rot, wenn ein Selbsttest ausfaellt, und sperrt den Download-Knopf.
32. Importer-Spickzettel mit deutschen Menuenamen als Bild im Ordner `claude_design`.
33. Importer-Spickzettel als Bild mit den deutschen Schalternamen, sobald der Nutzer sie nennt.
34. `Glow`-Attribut auch fuer Lichter: Neon-Teile bekommen ein PointLight mit Teilfarbe, begrenzt auf 8 Lichter gleichzeitig.
35. Brueckenskript pruefen lassen: nach dem Bau misst es Boden, Blick und Teilezahl selbst und meldet PASS oder FAIL.
36. Master-Prompt-Regel: Teile, die im Spiel animiert werden (Kanone, Unterkiefer), bekommen das Praefix `move_`.
37. Zweitteile des Importers (Ziffer 2) automatisch zu einem Teil verschmelzen (MeshPart-Merge per EditableMesh).
38. Gegner-Farbvarianten ueber `Color`-Multiplikation: weisse Teile mit Vertexfarben lassen sich billig umfaerben (Frost-Version ohne neues Modell).
39. Test 38: BB-Vorlagen im Place pruefen (Boden, Blick, Namen) per Studio-Skript im Gate-Protokoll.
40. Turntable-Kontaktbogen aus dem Studio-Import je Gegner automatisch fotografieren.
41. Teile-Budget-Anzeige im Studio: Dreiecke je BB-Vorlage per EditableMesh in eine Liste.
42. Blick-Pfeil-Teil im Master-Prompt (nur in der Seite sichtbar), damit die Blickrichtung im Import nie wieder geraten wird.
43. Importierte KeyframeSequences direkt als Gegner-Animation abspielen: ein kleiner Abspieler laedt sie auf einen Animator im Gegner (statt eigener Tween-Tabelle).
44. Master-Prompt-Feld "ANIMATION LOOP FLAGS" je Clip, damit death/hit nicht loopen.
45. Spiellicht-Vorschau in der Claude-Design-Seite (Helligkeit 3 und Ambient 0,27), damit Farben vorab stimmen.
46. Lava-Pfuetze als Boden-Decal-Teil unter dem Gegner, nach dem Tod als Fleck.
47. Farb-Spickzettel je Zone im Master-Prompt (Hex-Palette, die im Spiellicht bunt bleibt).
48. Brueckenskript liest Hex und Glow direkt aus den extras der GLB (statt Tabelle von Hand), per Studio-HTTP oder Einfuegen als Text.
49. Gegner-Foto-Automat: ein Skript spawnt, stellt Kamera, wartet 20 s, fotografiert 3 Winkel.
50. Handy-Messung: 20 Schnecken gleichzeitig und Bildrate lesen (Paket 5).
51. Teile mit Gleichfarbe per Brueckenskript zu einem Teil verschmelzen (21 auf 12).
52. Importierte Motor6D behalten und die Clips mit einem Animator abspielen statt Gegner-Wurzel zu bewegen.
53. Ein Knopf "naechstes Paket" im Handoff: ein Skript sagt dem Nutzer, welches Paket als Naechstes dran ist, anhand der Dateien unter `ausgabe`.
54. Fortschrittsliste `pakete/00_UEBERSICHT.md` automatisch mit Haken fuellen, sobald eine GLB abgegeben und gemessen ist.
55. Gegner-Bogen neu von Gemini zeichnen lassen: je Gegner ein einzelnes grosses Bild in vier Ansichten statt sechs kleiner Zeilen.
56. Master-Prompt in zwei Teile schneiden (Regeln und Brief), damit der Nutzer nur den kurzen Brief austauscht.
57. Brief-Uebersetzer: ein kleiner Wortschatz Deutsch zu Englisch fuer die Zielaussehen-Saetze.
58. Familienbau: ein Paket je Golem-Familie (4 Golems mit gemeinsamem Skelett und je einem eigenen Kopf).
59. Zonen-Palette als Bild im Paket (sechs Farbfelder aus dem Spiellicht gemessen).
60. Kopf-Paket fuer Bosse: zuerst nur der Kopf (Medaille aus Bogen 284), dann der Koerper.
61. Titan-Teileplan: eine Liste je Titan, welche acht Panzerteile abfallen und in welcher Reihenfolge.
62. Begleiter-Mutationen (Bild 173) als Farbvarianten ueber Parameter.
63. Teile-Bibliothek: Augen, Nieten, Zahnraeder, Schrauben, Kronen als eine GLB-Datei, die jedes Paket als Anhang bekommt. Nutzen hoch (weniger Ausgabe je Modell), Aufwand mittel, Risiko klein, Kosten 0. Test: Test: ein Paket mit und ohne Bibliothek, Prozentpunkte vergleichen.
64. Gegner-Familien aus einem Grundkoerper: 4 Golems = 1 Skelett + 4 Koepfe + Hex-Tabelle. Nutzen hoch, Aufwand mittel, Risiko mittel (Aussehen zu aehnlich), Kosten 0. Test: Dubletten-Zahl per Silhouette (Idee 66).
65. Silhouetten-Test Referenz gegen Render als Tor vor jedem Studio-Import (IoU-Schwelle). Nutzen hoch, Aufwand klein (silhouette.py existiert), Risiko klein, Kosten 0. Test: IoU an SandSkitter messen.
66. Varianten (Elite, Mutation, Farbe) als Hex-Tabelle im Spiel statt neues Modell. Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: eine Mutation per Skript in Studio, Foto.
67. Kontaktbogen aller 80 Modelle (Render 96 px) mit Dubletten-Erkennung per Zahl. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: laeuft nach 10 gelieferten Modellen.
68. Claude Design als Testlabor fuer Paletten und Silhouetten (kleine Seite ohne Rig, wenige Nachrichten). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Verbrauch gegen Voll-Lauf messen.
69. Importe in Gruppen zu 5 (ein Studio-Lauf, ein Foto-Lauf, ein Gate). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: 5 GLB, Zeit gegen Einzel.
70. Handy-Messbudget: 20 gemischte Gegner im Spiel messen, daraus neue Dreiecksbudgets je Klasse. Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: Paket 5, Stufe B.
71. Billige Stufen-Modelle (LOD) per Dreiecksreduktion in Blender fuer ferne Gegner. Nutzen mittel, Aufwand mittel, Risiko mittel, Kosten 0. Test: ein Modell auf 600 Dreiecke, Foto auf 60 Studs.
72. Kinder-Standbild-Test: drei Varianten eines Gegners als Standbild, Kind waehlt. Nutzen mittel, Aufwand klein, Risiko klein (Befragung), Kosten 0. Test: Du fragst ein Kind; ich zaehle.
73. Zeitfenster-Planung: Gemini, Claude Design, Studio, Messungen auf verschiedene Tageszeiten legen. Nutzen hoch (Limit), Aufwand klein, Risiko klein, Kosten 0. Test: eine Woche Protokoll.
74. Qualitaets-Tore je Modell: Test 37 gruen, lauf_messen gruen, Silhouette ok, Foto im Spiel (Stufe B). Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: Tor in release_gate fuer neue GLB pruefen.
75. Teiletabelle und Hex-Palette je Paket automatisch aus dem Referenzbild ableiten (bild_pruefen.py Farbextrakt). Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: an SandSkitter erzeugen und mit dem Ergebnis vergleichen.
76. Zweiter Weg bei knappem Limit: einfache Gegner aus Blender-Vorlagen mit Farbtabelle, Claude Design nur fuer Bosse. Nutzen mittel, Aufwand mittel, Risiko mittel (Stilbruch), Kosten 0. Test: ein Gegner im Vergleich zu Design-Lauf.
77. Vor-Lauf-Pruefer: Prompt gegen Liste (kein Widerspruch, Zielgroesse da, Teiletabelle da) vor dem Kopieren. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: vollstaendigkeit.py um Widerspruchsregeln erweitern.
78. Referenz-Ruecklauf: gelieferte Renders als Nachbesserung-Bild fuer den naechsten Gemini-Auftrag nutzen. Nutzen niedrig, Aufwand klein, Risiko klein, Kosten 0. Test: nur wenn Gemini wieder Text malt.
79. Befehl `alles neu pruefen` ueber alle Fassungen mit Ampel-Tabelle (annehmen.py --neu). Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: 3 Modelle, Tabelle gleich INDEX.
80. Regressionswaechter: aendert sich Master oder Paket-Prompt, rechnet ein Skript die betroffenen Pakete und Fassungen. Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: Master absichtlich aendern.
81. Automatische Beschreibung je Modell fuer das Buch im Spiel (aus Manifest: Teile, Farben, Verhalten). Nutzen mittel, Aufwand mittel, Risiko klein, Kosten 0. Test: ein Eintrag im IndexWindow.
82. Handy-Bildraten-Tor vor der Freigabe: 20 gemischte Gegner, Grenze 45 FPS. Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: Studio Handy-Simulation.
83. Bericht `Was sieht ein Kind in den ersten 10 Sekunden` aus Silhouette, Farbkontrast und Gesicht. Nutzen mittel, Aufwand mittel, Risiko klein, Kosten 0. Test: 3 Modelle, Kind urteilt.
84. Rueckabwicklung je Modell mit einem Befehl (BB_<Id>_alt zurueck, Hauptfassung auf Vorversion). Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: LavaSlug v1 -> v2 -> zurueck.
85. Silhouetten-Abstand zwischen allen Modellen als Dubletten-Zahl. Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: 3 Modelle, Matrix.
86. Obsidian-freundliche Modellkarten in einem neuen Ordner (nie 08_Generiert). Nutzen niedrig, Aufwand klein, Risiko klein, Kosten 0. Test: eine Karte oeffnen.
87. Konsistenzpruefung INDEX.md, Test 37, ZAHLEN.md, AssetRegistry in einem Lauf. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: absichtlich ein GLB loeschen.
88. Farbmesser: Hex-Palette der Referenz gegen Vertexfarben der GLB (Abstand je Teil). Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: SnowGolem Schnee grau gegen weiss.
89. Fix-Nachrichten automatisch nach Prioritaet sortieren und auf eine Nachricht je Teil begrenzen (Limit). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: CamoStalker.
90. Lieferung per Foto der Limit-Anzeige: Skript liest die Prozentzahlen aus einem Bild (nur Anzeige, nichts bedienen). Nutzen mittel, Aufwand mittel, Risiko klein (OCR-Fehler), Kosten 0. Test: ein Foto.
91. Stapel-Import: 5 Modelle in einem Studio-Lauf, ein Foto-Lauf, ein Gate. Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: 5 GLB.
92. Vorlagen-Foto-Szene in Studio (fester Platz, feste Kamera, 30 Studs) als Wiederholung statt jedes Mal neu bauen. Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: 2 Fotos gleiche Kamera.
93. Glas-Teile aus dem Manifest automatisch auf Transparenz 0,5 setzen (bb_bauen.luau Erweiterung). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: CamoStalker in Studio.
94. Zonen-Farbcheck: Hauptfarben jedes Modells gegen WorldConfig.accent der Zone. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: 3 Modelle.
95. Ladebildschirm-Vorschau aus den Renders der fertigen Modelle (nur Bilder, Text im Code). Nutzen niedrig, Aufwand klein, Risiko klein, Kosten 0. Test: LoadingCover.
96. Download-Wache: nur lesend Downloads auf neue Dateien mit bekannter Id pruefen und melden. Nutzen mittel, Aufwand klein, Risiko klein (nie Verschieben), Kosten 0. Test: Datei in Downloads legen.
97. Prompt-Linter: jeder Paket-Prompt gegen Liste (Widerspruch, Zielgroesse, Teiletabelle, Clipnamen) vor dem Kopieren. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: vollstaendigkeit.py erweitern.
98. Referenz-Treue-Tor: Annahme nur ab Umrissdeckung 0,60, darunter automatisch 'mit Korrektur'. Nutzen hoch, Aufwand klein, Risiko mittel (Schwelle ist geraten), Kosten 0. Test: 3 Modelle, Schwelle aus den Werten ableiten.
