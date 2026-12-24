---
type: fehler
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [fehler]
aliases: []
quelle: docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fehler_Offene_Schwere

TL;DR: 81 schwere oder blockierende Maengel sind laut Liste noch offen oder nur gebaut ohne Pruefung. Stand der Liste am 24.12.2026, Liste wird nicht mehr gefuehrt.

| Nr | Kategorie | Ort | Problem und Soll | Schwere | Status |
|---|---|---|---|---|---|
| M-0278 | Studio | Beute | Herumliegende Beute schiebt die Figur weg, nach dem Aufwachen 3x unter der Insel gemessen -> **Beute ist fuer Figuren durchlaessig** | B | gebaut-ungeprueft |
| M-0009 | Sonstige | Titan-Einsturz | Nach Ablauf steht wieder 100 %, 10 s spaeter kein sichtbares Ergebnis oder Lohn-Erklaerung -> **Abschlussmeldung mit Beute** | S | gebaut-ungeprueft |
| M-0176 | Studio | Dock-Sockel | Eigener Sockel ohne Pruefung von Leben, Abstand und Haeufigkeit -> **alles drei pruefen** | S | gebaut-ungeprueft |
| M-0199 | Texte | Titan-Leiste | "Stufe 1V" statt "Stufe 4" -> **Ersetzung nach Laenge** | S | gebaut-ungeprueft |
| M-0245 | Fenster | Meldungen Handy | Schild-Warnung und Goldregen liegen uebereinander und auf der Geldkarte -> **untereinander und schmaler** | S | gebaut-ungeprueft |
| M-0246 | HUD | Hinter dem Titan | Kamera steckt im Titan, Figur und Weg kaum zu sehen -> **Titan durchsichtig, wenn er die Sicht verdeckt** | S | gebaut-ungeprueft |
| M-0252 | Texte | Meldung | "Im Bazaar-Terminal abholen!", das es nicht gibt -> **Meldung abschalten** | S | gebaut-ungeprueft |
| M-0309 | Sonstige | Titan-Stufe | Nach dem ersten Sieg kam jede Stufe bis 5 zufaellig, auch fuer Neue -> **eine Stufe je Sieg** | S | gebaut-ungeprueft |
| M-0313 | Sonstige | Geschenk, Quest, Kauf | Fenster und Geld aenderten sich erst, nachdem der Spielstand geschrieben war; wirkte wie ein toter Knopf -> **erst anzeigen, dann speichern (15 Stellen)** | S | gebaut-ungeprueft |
| M-0334 | Sonstige | Kampf, Kern offen | Pinke Flaeche verdeckt kurz ein Drittel des Bildschirms -> **Effekt kleiner oder durchsichtiger** | S | gebaut-ungeprueft |
| M-0345 | HUD | Kampf | Zwei Banner lagen uebereinander -> **Ansage rueckt darunter** | S | gebaut-ungeprueft |
| M-0354 | Texte | Kern offen | "Saeure steigt - hoch auf die Gerueste!", beides gibt es nicht -> **"Schneide ihn heraus!"** | S | gebaut-ungeprueft |
| M-0355 | HUD | Kampf, Handy | "AB! $" lag auf dem Raid-Banner -> **tiefer** | S | gebaut-ungeprueft |
| M-0359 | Sonstige | Kampf, Handy | Grosse gelbe Raute verdeckt kurz die Bildmitte, Quelle noch unbekannt -> **kleiner oder weg** | S | offen |
| M-0378 | Texte | Titan taumelt | Hinweis "Railgun bereit", aber auf der Insel gibt es keine Kanone -> **ausgeblendet** | S | gebaut-ungeprueft |
| M-0395 | HUD | Handy | Hochkant erlaubt, Oberflaeche aber nur quer gebaut -> **Spiel bleibt quer** | S | gebaut-ungeprueft |
| M-0400 | Knoepfe | Shop-Reiter Handy | Reiter 43 px hoch -> **mindestens 48** | S | gebaut-ungeprueft |
| M-0472 | UI | Erfolg-Meldung oben | Text "Goal: Abyssal-Lizenz! (+$5000, +3 SP, Titel <LEGENDE>)": "SP" unverstaendlich, spitze Klammern, "Goal" statt Erfolg, zwei Zeilen -> **"Achievement: ... +3 points, title LEGENDE", kuerzer, ohne Klammern** | S | gebaut-ungeprueft (C: Uebersetzung per S... |
| M-0487 | UI | alle Fenster | Messung im Spiel: nur 42 von 474 Bildern in Shop, Aufgaben, Geschenk, Optionen, Talente, Style, Buch benutzt (Rest: Material-Symbole, Begleiter, Zonen, Truhen, Rang, Boss-Koepfe, Slot-Karten, Toast-Rahmen, Knopf-Zustaende) -> **je... | S | in Arbeit (Karte erledigt) |
| M-0497 | Sonstige | Start, Ladebild | Figur steht am Start bis zu 14 s (Studio) fest, Ladebild war schon nach 2 s weg -> **Ladebild bleibt, bis die Figur Boden hat (hoechstens 10 s)**; Rest 4 s bleibt, weil Welt in Studio 14 s baut | S | gebaut-ungeprueft (C, Studio: Ladebild w... |
| M-0509 | Sonstige | Geld und Teile einsammeln | Jeder Geld-Zuwachs ab 15 spielte den Verkaufs-Ton, jedes Teil im Rucksack einen Klick, dazu flogen bei jedem Zuwachs Muenzen und Zahlen auf (30 Zuwaechse in 6 s = 30 Toene, D) -> **gebuendelt: hoechstens 1 Verkaufs-Ton je 1,5 s, 1... | S | gebaut, gemessen 30 Geld-Zuwaechse in 6 ... |
| M-0510 | Sonstige | Boss-Angriffe (Slam, Regen) | Warnkreis am Boden und "MOVE!", sonst nichts; Boss steht still (Beschwerde des Nutzers) -> **Geschoss fliegt im Bogen vom Boss zum Kreis und schlaegt dort mit Ring, Funken und Staub ein (alle Bosse mit slam/rain)** | S | gebaut: Flug gesehen (B Aussehen), Bogen... |
| M-0513 | Modelle | 3D-Erzeugung (Meshy Gratis-Tarif) | 100 Credits liegen bereit, aber Dateien (FBX/GLB) sind nicht herunterladbar ("Please upgrade plan to download models"); Probemodell Titan-Krake nur als Vorschau (docs/neubau-360/modelle/titan_krake/vorschau_meshy.png) -> **Nutzer ... | S | offen (Entscheidung des Nutzers) |
| M-0515 | Sonstige | Gegner-Auftakt (EnemyService, AttackFx) | Gegner standen im Auftakt still -> **Koerper duckt sich 0,9 Studs, lehnt zurueck, zittert, danach Einschlag-Burst**; gemessen SpringJumper: Y 3,0 auf 2,1 in 0,8 s, Sprung bis 11,9, Landung am Spieler (C). Foto fehlt (Kamera-Test s... | S | gebaut, gemessen C, Foto offen |
| M-0516 | Sonstige | Spucker-Geschoss (EnemyService) | Spucker warf nur einen roten Kreis -> **Geschoss im Bogen zum Warnkreis, Einschlag** gebaut; im Spiel NICHT ausgeloest | S | gebaut-ungeprueft (D) |
| M-0518 | Sonstige | Gegner 3 Angriffe je Typ | Jeder Typ hatte nur 1 Angriff -> **mindestens 3 Angriffe mit Auftakt**. Stand 23.12.: Nahkampf (chaser, tank) Schlag/Bodenschlag/Ausfallschritt und Spucker Einzelwurf/Dreifach-Salve/Grosswurf gebaut und im Spiel gemessen (Warnform... | S | teilweise behoben (B, ohne Foto) |
| M-0520 | Sonstige | EnemyService Auftakt/Zustaende | Fehler aus Opus-Rat: Jumper nah rief Nahkampf mit gleichem Zustand "windup" auf (Sprung zum alten Ziel), Ausloesen blieb nach Aggro-Verlust stehen, Treffer- groesser als Warnflaeche -> **Nahkampf eigener Zustand swing, Abbruch bei... | S | gebaut-ungeprueft (D), Spieltest nur San... |
| M-0539 | UI | Level-Up Anlass | Es gibt kein Spieler-Level, nur die Saison-Stufe; fuer neue Spieler kommt die erste Stufe erst nach 135 XP (etwa 12 Schnitte) -> **frueher feiern: erste Stufe nach wenigen Schnitten oder eigenes Spieler-Level** | S | gebaut-ungeprueft |
| M-0543 | UI | AlwaysOnTop-Schilder im Spiel | Stellen mit AlwaysOnTop=true: DockMarkerController (YOUR DOCK), EmoteController, TutorialController, CutFeelV2 (3 Stellen), CombatVfxController:994, HarbourCrab, Rebirth, ScrapSprinter, SupplyDrop, TitanShield, Bounty, Achievement... | S | offen (Verdacht B auf Studio, A fehlt) |
| M-0549 | Modelle | Uhrwerk-Heiler | Heilstrahl und Reparaturwelle mit echten Schnitten nie ausgeloest -> **mit echtem Schnitt an zwei verletzten Gegnern pruefen** | S | offen (ungeprueft) |
| M-0555 | Sonstige | Warnkreise der neuen Angriffe | Kreise auf Handy-Bildschirm und mit zwei Spielern nie geprueft -> **Handy-Simulation und zweiter Spieler** | S | offen (ungeprueft) |
| M-0557 | Modelle | Luke, Brocken, dickere Risse, Rauch aus ... | Aufbau per Zaehlung gemessen, aber nie auf einem Foto gesehen (Studio-Fenster war minimiert, 3D schwarz) -> **Fotos Stufe 0 bis 3 vom selben Standpunkt** | S | teilweise (B): Luke, Rauch, Rost gesehen... |
| M-0564 | Modelle | Test | Server schreibt IntegrityPercent zurueck auf 100, Testwerte nur ueber das Client-Attribut moeglich (C) -> **echtes Zerlegen bis 25 Prozent** | S | offen (ungeprueft) |
| M-0582 | Modelle | 36 neue Modelle (Etappe C) | alle 36 Bodies sind in Blender gebaut und exportiert, aber im Spiel nicht zu sehen, solange sie nicht hochgeladen sind -> **Upload nach "Upload jetzt", dann Foto im Spiel (Stufe B)** | S | gebaut-ungeprueft |
| M-0590 | Modelle | Ursprung und Bodenlage | Modelle stehen in Blender mit Fuessen bei Z=0; ob EnemyService (ROOT_LIFT 2.2) sie im Spiel auf den Boden setzt, ist nicht gemessen -> **Foto im Spiel, Fuss-Hoehe messen** | S | gebaut-ungeprueft |
| M-0592 | Modelle | Zeremonie auf dem Handy | Zeremonie nur am PC-Fenster gesehen; Banner (440 px) plus Karte plus Balken ist jetzt 290 px hoch und kann auf dem Handy die Sicht auf den Spieler verdecken -> **Handy-Simulation iphone_17_pro, Hoehe messen, ggf. kleiner** | S | gebaut-ungeprueft |
| M-0599 | Prozess | Blickrichtung erzeugter Modelle | AnglerBot kam als Seitenansicht des Fisches mit blauem Rumpf und ohne die zwei Metallbeine der Referenz heraus; die Blickrichtung ist laut `rezepte.json` bei Maul, Lampe und Schneckenaugen einheitlich -Z, wurde aber nicht gegen di... | S | offen |
| M-0602 | Prozess | Modelle nicht im Spiel | die Vorlagen `BB_<Id>` stehen nur dann im Spiel, wenn sie in `ReplicatedStorage.Assets` im gespeicherten Place liegen; ich habe sie nach dem Test aus dem Edit-Place entfernt und nichts gespeichert -> **nach dem Ja des Nutzers per ... | S | offen |
| M-0604 | Prozess | Nutzungsbedingungen | die Lizenz der erzeugten Meshes (Eigentum, Weitergabe, Moderation) wurde nicht aus einer Roblox-Seite gelesen; nur DevForum und Newsroom zu Cube 3D gelesen -> **Roblox-Nutzungsbedingungen zu generativer KI lesen, bevor 36 Gegner d... | S | offen |
| M-0605 | Prozess | Handy-Leistung | 2500 Flaechen und 4 Texturen je Gegner, bei bis zu 15 Gegnern gleichzeitig: Bildrate und Texturspeicher am Handy-Format nicht gemessen -> **Messung mit 15 erzeugten Gegnern im Studio (Geraete-Simulation) und Texturgroesse ablesen*... | S | offen |
| M-0609 | Prozess | Aehnlichkeit Eigenbau | die 36 Blender-Gegner aus Etappe C gleichen den Referenzbildern nur grob (Klotzfiguren: Turret ohne Beine, Schnecke ohne Lava, Angler ohne Zaehne und Beine); die gebauten Modelle sind sauber, aber nicht die gezeichneten Figuren ->... | S | offen |
| M-0616 | Modelle | Aehnlichkeit zur Referenz | ohne angehaengtes Bild weicht die Schnecke stark von der Referenz ab: Kuppel zu hoch, Schale blau statt graubraun, kein grosses Maul mit Lava, nur duenne Lavalinien (`vergleich_claude_design_lavaslug.png`) -> **Zweitlauf mit angeh... | S | offen |
| M-0617 | Modelle | Roblox-Import | ob eine GLB mit Vertexfarben, 10 Teilen und diesen Namen in Studio importiert wird (Farben, Teilnamen, Massstab, Blickrichtung), ist nicht geprueft; ein Import laedt Meshes unter dem Konto des Nutzers hoch -> **ein Test-Import dur... | S | teilweise geprueft |
| M-0626 | Modelle | Import nicht verifizierbar | nach "Import ist da" liegt im ganzen DataModel (Workspace, ReplicatedStorage, ServerStorage, StarterGui, Lighting, ServerScriptService, StarterPack) kein Modell mit "snail", "base_slime" oder "lava_cracks" (0 Treffer); ob der Impo... | S | offen |
| M-0628 | Modelle | Teilezahl je Gegner | v2 hat 21 MeshParts je Gegner (LavaSlug); bei 15 gleichzeitigen Gegnern sind das rund 315 Teile plus 315 WeldConstraints, Auswirkung auf Handy-Bildrate ungemessen -> **Teile nach Farbe zusammenlegen (Ziel hoechstens 12) oder Handy... | S | offen |
| M-0637 | Modelle | Blickrichtung | importiertes Modell schaut nach +Z (Augen und Maul bei z = 4,5 und 4,9, Schale bei 0,7, Rohre bei -0,2; Foto von -Z zeigt den Ruecken), im Spiel gilt -Z als vorne (LookVector) -> **Bruecke dreht um 180 Grad um Y oder Importer "Wor... | S | offen |
| M-0639 | Modelle | Teilfarbe verdunkelt | jedes importierte MeshPart hat Color 163,162,165 (Standardgrau) und Material Plastic; das Grau multipliziert die Vertexfarben (Vergleichsbild: mit Color weiss und Neon deutlich leuchtender) -> **Bruecke setzt Color auf weiss an Te... | S | offen |
| M-0640 | Modelle | Neon ohne Hex | `EnemyService._buildMeshParts` macht nur Teile mit Hex aus `MESH_GLOW` zu Neon; bei Teilen mit Vertexfarben ueberschreibt der Hex die Farbe, ein Leuchtteil bekaeme also eine einzige Farbe statt der Vertexfarben -> **neues Teil-Att... | S | offen |
| M-0641 | Modelle | Ursprung der Vorlage | `_buildMeshParts` rechnet `base * d.CFrame` und erwartet die Teile um den Ursprung (Boden Y = 0, Mitte X und Z = 0); der Import landet an beliebiger Stelle (Pivot-Lesung wechselte zwischen zwei Abfragen von 15,5 / 0 / 14 auf -1,2 ... | S | offen |
| M-0645 | Modelle | Teilezahl nach Import | 15 MeshParts je Gegner bei v1 (v2 mit 21 Knoten rechnerisch bis etwa 30) plus WeldConstraints; Handy ungemessen -> **zusammenlegen oder messen (verknuepft mit M-0628)** | S | offen |
| M-0649 | Modelle | v2 farblos im Import | die erste Fassung mit flachen Materialfarben (v2-Datei, nur POSITION und NORMAL, keine COLOR_0) kommt im Studio grau an; Farben mussten ueber eine Hex-Tabelle aus den extras nachgetragen werden -> **Master v2 Regel C verlangt COLO... | S | offen |
| M-0652 | Modelle | Animation im Spiel ungenutzt | die Gegner im Spiel haben weder Animator noch Motor6D; die importierten Clips laufen nicht, Posen nur ueber die Wurzel (AttackFx.windupOffset) -> **Paket 5: Abspieler fuer Teilbewegungen (Kanone, Unterkiefer, Stiele) aus der Anima... | S | offen |
| M-0653 | Modelle | Farbe im Spiel | im Spiel wirkt die Schnecke gelb-sandig und ausgebleicht (Schale 857668 erscheint gold, Edit-Ansicht zeigt grau-braun), Licht Brightness 3 und Ambient 0,27 hellen auf -> **Teilfarben fuer das Spiellicht abdunkeln oder Sattigung im... | S | offen |
| M-0654 | Modelle | Lavateile nicht Neon | im Spiel sind `lava_cracks` und `lava_drips` SmoothPlastic mit Color 216,128,65 statt Neon FF7A1A, `mouth_glow` mit gleichem Hex ist Neon; Ursache ungeklaert (Schaden-Tint? KeepColor gesetzt) -> **Ursache suchen** | S | offen |
| M-0667 | Prozess | keine Rueckmeldung ueber Lauf | niemand misst, ob Claude Design den Prompt komplett verarbeitet (Prompt ist 24 KB lang); Abbruch oder gekuerzte Antwort faellt erst bei der GLB auf -> **Pilot mit Master v2 abwarten, dann Prompt kuerzen** | S | offen |
| M-0675 | Modelle | Text als haeufigster Fehler | 258 von 270 aelteren Bildern tragen Text, weil die Etappen-Prompts Labels und Zahlen ausdruecklich verlangen (`MUSTERSPIEL_ETAPPE_03.md` Zeile 27 und 213); Auftraege 271 bis 313 ohne Textwunsch: 0 von 43 mit Text -> **Schutzregel ... | S | offen |
| M-0676 | Modelle | Modellboegen mit verschiedenen Koerpern | 30 Bilder zeigen in Vorder-, Seiten- und Rueckansicht unterschiedliche Teile (Beine, Arme, Kranarm, Magnet, Trichter) -> **feste Teileliste vor den Ansichten (Schutzregel 2 und 3) und Neuauftrag fuer die betroffenen Boegen** | S | offen |
| M-0678 | Modelle | Fremde Figur in Kachel Bog Mother | REF_BOSS_150 zeigt ein Baumwesen mit leuchtenden Augen im Stil von Groot -> **Kachel nicht verwenden, Bog Mother aus den Modellboegen 125 bis 127 ableiten** | S | bekannt |
| M-0690 | Modelle | Nachbesserung 2 unvollstaendig | von 206 geplanten v2-Prompts sind 129 geschrieben (Lauf wegen Nutzungsgrenze gestoppt, Dateien einzeln gespeichert) -> **fehlende Prompts nachschreiben (Liste: katalog_teil/nachb2_chunk_N.json gegen nachbesserung2), danach Stapel ... | S | offen |
| M-0693 | Sonstige | Himmel je Insel noch nicht gebaut | LightingController nutzt alte Zonennamen (SalvageCitadel u. a.) und fuer alle Zonen denselben Tageswert DAY; REF_ART_313 liefert Hex je Insel (Mittagsreihe gemessen, sky.json) -> **SkyProfiles.luau und Schalter ZONE_SKY, Vorher-Na... | S | offen |
| M-0695 | Prozess | Teilelisten generisch | alle 80 PROMPT.md sagen "4 bis 8 figure-specific parts you name yourself", keine Hex-Tabelle (Skript: 0 von 80 konkret) -> **Teiletabelle mit Hex und Glow je Paket (V3 L4), Hex-Vorschlag aus bild_pruefen.py** | S | offen |
| M-0699 | Sonstige | Starter-Gegner ohne Paket | WorldConfig Harbor nennt RustMouse, ScrapCrab, GullDrone, BoltHopper; weder in EnemyConfig noch als Paket (SecretIsles: 4 Gegner plus Boss_GoldWhale ebenso) -> **klaeren, was die Startzone zeigt, dann Paket** | S | offen |
| M-0700 | Sonstige | Prompt verlangt Showcase-App | Abschnitte 4 bis 6 (Effekte, Audio, Oberflaeche), Fuzz-Test, Zufallsregler, Boss-Modus: Seite 340 bis 512 KB fuer ein Spielmodell -> **PROMPT_schlank.md messen (Lauf 4)** | S | offen |
| M-0706 | Sonstige | v2-Prompts unvollstaendig | 129 von 207 (206 plus Bild 271) -> **77 plus 271 nachschreiben, Stapel zu 10** | S | offen |
| M-0710 | Prozess | Studio-Weg verlangt Ordner | Open-Cloud-Upload nimmt nur Dateien aus assets\kenney, assets\badges, assets\blender\exports; unsere GLB liegen in docs -> **ein Ja des Users, GLB-Kopien nach assets\blender\exports\claude_design (Unterordner, vom FBX-Sync nicht e... | S | offen |
| M-0712 | Modelle | Animationen ueber Open Cloud unbekannt | ob ein per Open Cloud hochgeladenes GLB Clips als KeyframeSequences mitbringt, ist nicht belegt (Importer per Klick tat es) -> **Probe mit einem Modell nach "Upload jetzt"** | S | offen |
| M-0713 | Sonstige | CamoStalker gegen Referenz | Referenz: glaeserner Roboter-Waran, Schwanz waagerecht; Modell: gruenes Chamaeleon, Schwanz hoch; Umrissdeckung 0,43 Seite -> **drei Fix-Nachrichten im Bericht** | S | offen |
| M-0716 | Sonstige | Doppel-Tint moeglich | EnemyService setzt Color aus dem Hex im Namen, die GLB hat zusaetzlich Vertexfarben; Roblox multipliziert beide -> **im Foto pruefen (Stufe B), sonst Hex weiss lassen oder Vertexfarben weglassen** | S | offen |
| M-0721 | Modelle | Open-Cloud-Upload ohne Animationen | Asset 126415629670056 (LavaSlug, Model, freigegeben) kam mit 21 MeshParts, 21 Motor6D, AnimationController, InitialPoses, aber **ohne KeyframeSequences**; RBX_ANIMSAVES leer -> **Clips muessen ueber den Studio-Importer (Klick) ode... | S | offen |
| M-0722 | Sonstige | LavaSlug im Spiel fast schwarz | Vertexfarben der GLB liegen bei 0,03 bis 0,34 (linear), Roblox liest sie roh; EnemyService setzt zusaetzlich Color=Hex -> doppelt abgedunkelt -> **GLB fuer Roblox mit weissen Vertexfarben (glb_vertexfarben_weiss.py), danach bestim... | S | offen (Neu-Upload braucht Dein Ja) |
| M-0738 | Sonstige | Anteil der Commits mit Aenderung unter s... | 75 % (12.-15.12.) -> 50 % (19.-24.12.) -> 0 von 7 am 24.12. -> **Wochenziel: jeden Tag mindestens ein sichtbares Spiel-Paket (Randidee 111)** | S | offen |
| M-0739 | Sonstige | Erledigte Maengel mit Beweisstufe B/A je... | 5,29 (12.-15.12.) -> 2,34 (16.-24.12.) -> 0,43 (23.12.) -> **Ziel zurueck auf mindestens 5 je Stunde; Messung mit durchsatz.py wiederholen** | S | offen |
| M-0740 | Sonstige | Stufe A fast nie belegt | nur 1 von 733 Maengeln mit Beleg Stufe A (echtes Geraet des Users) -> **Warteschlange-Eintrag Handy und PC, Stufe A einplanen** | S | offen |
| M-0753 | Modelle | Abspieler im Spiel fehlt | Teile haengen per WeldConstraint am Wurzelteil (EnemyService Zeile 158 bis 200); Abspielen braucht Motor6D-Kette nach Elternteil, Client-Controller, Zustandssignale (Auftakt-Beginn fehlt als Attribut, nur HitSeq und Dying existier... | S | offen |
| M-0759 | Sonstige | Vorschaubild mit Wasserzeichen eines Bil... | docs\o76\p8\thumbnail_vizzbees_original.webp (85 KB, 12.12.), laut O76_STATUS "Wasserzeichen bleibt" -> **nie als Spieleseiten-Bild verwenden, eigenes Thumbnail neu erzeugen (Bildwelle B)** | S | offen |
| M-0760 | Sonstige | Kein Thumbnail final, kein Gamepass-Bild | docs\marketing hat nur Vorlagen und Prompts -> **Bildwelle B (Rang 1, 2, 12 in LUECKENLISTE_BILDER.md)** | S | offen |
| M-0761 | Sonstige | Alle 18 IDs = 0 | 4 Gamepaesse plus 14 Produkte ohne echte ID -> **Warteschlange 15; Code liest IDs nur in Monetization.luau** | S | offen |
| M-0762 | Sonstige | Zufallsprodukte ohne angezeigte Wahrsche... | Inventar fand keine Anzeige -> **AP-4, Randidee 126** | S | offen |
| M-0771 | Sonstige | Ampel ohne Stufe A | 25 Dimensionen, keine einzige mit Beleg A -> **jede Ampel gilt nur bis zum Geraetetest** | S | offen |
| M-0772 | Modelle | Abspieler gebaut, aus bei Auslieferung | FeatureFlags.ENEMY_ANIMATIONS = false; an: Server ersetzt Schweissnaehte durch Motor6D (SnowGolem 35, LavaSlug 21 Gelenke), Tag EnemyAnim, Attribut AnimId; Client EnemyAnimController setzt Transform -> **Aus bis Handy gemessen** | S | gebaut (B) |
| M-0774 | Sonstige | Kosten der Animation am PC | 20 Gegner nah (10 SnowGolem, 10 LavaSlug, Schutzschild): Schalter aus 63,6 FPS Mittel und 49,0 schlechtestes Zwanzigstel, an 55,3 und 39,6 (ein Lauf je, Rauschen unbekannt, PC-Studio) -> **ca. 8 FPS weniger; Handy unbekannt, desha... | S | offen |

Grenze: Schwere und Status stammen unveraendert aus der Liste (Stufe D). Ob ein Punkt inzwischen anders erledigt wurde, steht nur dort, wo die Liste es vermerkt.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Gesetze_Uebersicht]], [[Konfig_Uebersicht]]
