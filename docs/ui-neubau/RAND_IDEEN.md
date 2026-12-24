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
99. Foto-Regression: bei jeder Aenderung dieselben 5 Standfotos (Hafen, Gegner-Zoo, Titan, UI Haupt, UI Shop) und Pixelvergleich gegen das letzte Foto, Abweichung ueber 3 Prozent meldet das Skript. Nutzen hoch (faengt kaputte Optik), Aufwand mittel, Risiko klein (Rauschen), Kosten 0. Test: absichtlich Farbe eines Teils aendern, Skript muss anschlagen.
100. Vorlagen-Foto-Szene: feste Studio-Szene im Himmel (Y 300, Schutzschild, Kamera per BindToRenderStep, 20 s Wartezeit auf Ereignis), ein Skript statt 9 Anlaeufe je Foto. Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: LavaSlug und SnowGolem in einem Lauf fotografieren.
101. Gegner-Zoo-Szene: alle BB_-Modelle in einer Reihe nach Zone, ein Foto, Groessenvergleich. Nutzen hoch (sofort sichtbar was fehlt), Aufwand klein, Risiko klein, Kosten 0. Test: Foto zeigt alle 40 Gegner ohne Ueberlappung.
102. Silhouetten-Matrix: jedes Modell als einfarbige Silhouette von vorn und von der Seite, Zehnjaehriger muss Gegnerarten unterscheiden koennen; Skript misst Umrissdeckung zwischen Paaren (zu aehnlich = Warnung). Nutzen mittel, Aufwand mittel, Risiko klein, Kosten 0. Test: zwei absichtlich gleiche Modelle muessen auffallen.
103. Farbpalette je Zone: Hauptfarben jeder Zone als Datei, Skript prueft Gegner- und Weltfarben gegen die Palette. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Gegner mit falscher Farbe wird gemeldet.
104. LOD und Dreiecksbudget-Tabelle: je Modell Dreiecke, Teile, geschaetzte Zeichenaufrufe, Summe je Zone bei 20 Gegnern. Nutzen hoch (billiges Handy), Aufwand klein, Risiko klein, Kosten 0. Test: Summe gegen gemessene 61 FPS vergleichen.
105. Handy-Bildraten-Tor im Gate: Device Simulator iphone_17_pro, 20 Gegner, Mindestwert; unter dem Wert rotes Gate. Nutzen hoch, Aufwand mittel, Risiko mittel (Simulation ist nicht echtes Handy), Kosten 0. Test: Wert absichtlich hoch setzen, Tor muss rot werden.
106. Kinder-Standbild-Test: Standbilder der ersten Fenster mit Schriftgroesse und Kontrastmessung (Mindesthoehe der Schrift auf dem Handy). Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: Schrift absichtlich verkleinern.
107. Stapel-Upload-Trockenlauf: Stapel (5 bis 10 Modelle) mit Tabelle und genauem Upload-Satz vor dem Hochladen (umgesetzt: tools/referenzen/stapel.py). Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: falsche Id, 11 Modelle, fehlende GLB.
108. Replay-Bots: aufgezeichnete Eingaben (Schneiden, Tragen, Verkaufen) im Studio abspielen, Ergebnis gegen Erwartung (Geld nach 60 s). Nutzen hoch (Kernschleife ohne Dich testen), Aufwand gross, Risiko mittel, Kosten 0. Test: Bot erreicht ersten Verkauf.
109. Wirtschafts- und Telemetrie-Simulator: simulierter Spieler durchlaeuft Upgrades, Funnel-Ereignisse werden ausgegeben (alle 5 Schritte), Zeit bis Rebirth als Kurve. Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: Funnel zeigt 5 Schritte, Kurve ist monoton.
110. Tagesbericht-Datei: aktive Stunden, Commits mit src, erledigte Maengel mit B/A je Tag (umgesetzt: tools/durchsatz.py --tagesbericht). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: zweites Verfahren gleiche Summe (274 von 733).
111. Wochenziel-Tafel: Datei mit "heute mindestens ein sichtbares Spiel-Paket mit Foto"; Tagesbericht meldet Tage mit 0 src-Commits (24.12.: 0 von 7). Nutzen hoch gegen Selbstbeschaeftigung, Aufwand klein, Risiko klein, Kosten 0. Test: Tag ohne src-Commit wird rot.
112. Animations-Bibliothek: gemeinsame Clips fuer Gegnertypen (Laufen, Treffer, Tod) statt je Modell 115 KB; Clip-Daten pro Verhaltensart wiederverwenden. Nutzen mittel (Datenmenge), Aufwand mittel, Risiko mittel (passt nicht zu jedem Skelett), Kosten 0. Test: gleicher Clip auf zwei Skeletten.
113. Auto-Rueckabwicklung: nach jedem Studio-Bau Zustand vorher merken (Namen und Kinderzahl) und bei Fehler wiederherstellen (heute von Hand, in M-0750 gemacht). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: absichtlicher Fehler mitten im Bau.
114. Ein-Seiten-Spielvorschau (HTML): alle Fotos, Modellstand, Ampel, Warteschlange auf einer Seite, die Du am Handy oeffnen kannst. Nutzen hoch fuer Deine Uebersicht, Aufwand mittel, Risiko klein, Kosten 0. Test: Seite zeigt Zahlen gleich ZAHLEN.md.
115. Regressionswaechter: Gate vergleicht Kennzahlen (Dateien, Zeilen, Pruefungen, Flags) mit dem letzten Stand und meldet unerwartete Spruenge. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Datei ohne --!strict einfuegen.
116. ENEMY_MODELS pro Id: statt eines Flags je Gegner ein Schalter, damit ein Modell einzeln ein- und ausgeschaltet werden kann. Nutzen hoch (Rueckfall bei Fehler), Aufwand klein, Risiko klein, Kosten 0. Test: ein Modell aus, Gegner kommt als alter Block.
117. ConfigService fuer Preise, Drop-Raten, Flags (kein neues Speicherfeld, kein Schema). Nutzen hoch (Live-Ops), Aufwand mittel, Risiko mittel (Studio-API), Kosten 0. Test: Wert im Studio aendern ohne Neustart.
118. Bild-Zuschneiden fuer die Spieleseite: aus dem Thumbnail alle Pflichtgroessen automatisch (1920x1080, 512x512, 150x150). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: drei Dateien mit richtigen Massen.
119. Limit-Kostenzaehler: Du nennst vor und nach einem Claude-Design-Lauf die zwei Prozentzahlen von claude.ai/settings/usage; Skript traegt in die Messtabelle ein und rechnet Verbrauch je Modellklasse. Nutzen hoch (Wellenplanung), Aufwand klein, Risiko klein, Kosten 0. Test: drei Laeufe, Tabelle fuellt sich.
120. Kopierschutz-Check: Wortliste bekannter fremder Figuren und Spiele gegen Quelltext (umgesetzt in tools/vorab.py Regel 9) und spaeter gegen Modellnamen und Bilddateinamen. Nutzen hoch (Rechtsrisiko), Aufwand klein, Risiko klein (Fehlalarme bei Namen), Kosten 0. Test: "Pikachu" in einer Wegwerf-Datei wurde erkannt, 0 Fehlalarme auf 266 Dateien.
121. Vorab-Pruefung unter 1 Sekunde (umgesetzt: tools/vorab.py, 0,57 s). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: fuenf kaputte Dateien erkannt.
122. Animationen aus der GLB messen (umgesetzt: tools/referenzen/glb_clips.py), zweites Verfahren fuer den Schlagmoment. Nutzen hoch, Aufwand klein, Risiko klein, Kosten 0. Test: abgeschnittene Datei bricht ab.
123. Einstellung "Wenig Effekte" mit Knopf (LowVfxMode wird gelesen, aber nie gesetzt, M-0757). Nutzen hoch fuer billige Handys, Aufwand klein, Risiko klein (kein neues Speicherfeld, Attribut je Sitzung), Kosten 0. Test: Knopf im Spiel, Bildrate steigt.
124. Farbblind-Modus: Warnringe und Rarity-Farben zusaetzlich mit Form unterscheiden. Nutzen mittel, Aufwand mittel, Risiko klein, Kosten 0. Test: Foto im Simulationsfilter.
125. Schriftgroesse einstellbar (Klein/Normal/Gross) ueber UIScale, nicht ueber neue Speicherfelder. Nutzen mittel, Aufwand mittel, Risiko mittel (200-Local-Grenze in MainHud), Kosten 0. Test: Foto in drei Stufen.
126. Zufallsprodukte mit angezeigten Wahrscheinlichkeiten und PolicyService (Roblox-Pflicht bei Zufallsgegenstaenden). Nutzen hoch (Freigabe), Aufwand mittel, Risiko mittel, Kosten 0. Test: Anzeige im Foto, Pruefung mit gesperrter Policy.
127. Remote-Handler-Tabelle: Skript listet alle 94 Remotes mit SecurityAudit, Rate-Limiter und Cleanup; Abweichungen rot (DropScrap manuell geprueft, hat Limiter und Cleanup). Nutzen hoch (Server-Autoritaet), Aufwand mittel, Risiko klein, Kosten 0. Test: Wegwerf-Remote ohne Limiter wird gemeldet.
128. Textfilter-Vorbereitung: TextService-Filterung als fertiger Baustein, bevor je Freitext (Haustiernamen) erlaubt wird. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Wortliste im Studio.
129. Doku in einem Rutsch: Skript erzeugt je Werkzeug die WERKZEUGE-Zeile und je Teil den HANDOFF-Absatz aus dem letzten Commit. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Zeile entspricht Werkzeugkopf.
130. Maengel nach Wert durch Aufwand sortieren: Skript liest Schwere und Aufwand aus der Liste und erzeugt die Rangfolge (Warteschlange). Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Top 10 stimmen mit Hand-Rangfolge ueberein.
131. Foto-Katalog aus dem Fotoordner: alle Fotos mit Datum und Thema in eine Seite, Luecken (Handy fehlt) rot. Nutzen mittel, Aufwand klein, Risiko klein, Kosten 0. Test: Datei lenkt auf fehlende Handy-Fotos.
132. Gate-Zeitwaechter: meldet, wenn Gate ueber 30 s oder run_all ueber 5 s braucht (heute 11,2 s und 1,3 s). Nutzen klein, Aufwand klein, Risiko klein, Kosten 0. Test: kuenstlich langsamer Test.
133. Handy-Schrifthoehe messen: kleinste Schrift im sichtbaren Fenster in Pixeln auf dem simulierten iPhone, Mindest 14. Nutzen hoch, Aufwand mittel, Risiko klein, Kosten 0. Test: bekanntes zu kleines Fenster wird gefunden.
