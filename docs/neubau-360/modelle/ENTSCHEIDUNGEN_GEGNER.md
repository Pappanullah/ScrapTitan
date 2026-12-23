# Entscheidungen je Gegner, Boss und Titan (Etappe B, 23.12.2026)
Grundsatz: Eine Referenz ist Inspiration, kein Bauteil. Jede Zeile sagt: *Referenz X wird so veraendert (Grund Y), Zielaussehen so.* Quellen: Bogen-Bilder 271 bis 285 (jeweils einzeln angesehen, siehe `00_BILDKATALOG.md`), Spielwerte aus `src/shared/config/EnemyConfig.luau` und `BossConfig.luau`. Reihe = Zeile im Bogen (R1 oben). Alle Aussagen ueber die Bilder sind Stufe D (Bild gesehen, nicht im Spiel). Blechflitzer steht nicht in EnemyConfig (eigener Dienst `ScrapSprinterService.luau`).
**Messung Leistenfarbe (Code, Stufe D):** Die Leiste faerbt sich mit `def.accent` (`EnemyService.luau` Zeile 260), also je Gegner und nicht je Typ. Von 40 Gegnern haben 5 weisse (SpringJumper, FrostDrone, BalloonBomber, WindWisp, FusionHopper) und 11 gelbliche Akzente (SandSkitter, CogBeetle, BogLurker, ToxicBloom, MudThief, EmberImp, KiteDrone, EelSnapper, ScrapBandit, CoreGuard, RodCharger). Die vier Heiler haben vier verschiedene Farben (gruen, weiss, rot, magenta). Dazu Mangel M-0567.
## Gegner (EnemyConfig, 40) plus Blechflitzer
| Id | Name | Zone | Typ | Leiste heute | Referenz | Eignung | Referenz wird so veraendert (Grund) | Zielaussehen | Ansatzpose (M-0552) |
|---|---|---|---|---|---|---|---|---|---|
| SandSkitter | Sandflitzer | GearDesert | chaser | 255,232,150 | 271 R1 | A | Beinzahl (4 Beine plus 2 Zangen sichtbar) und Orange wie Staubwirbel | flacher sandgelber Halbmond-Koerper, sechs duenne Beine (3 je Seite), keine Zangen | tiefer Sprungansatz, Arme zurueck |
| CogBeetle | Zahnrad-Kaefer | GearDesert | tank | 226,160,48 | 271 R2 | B | Vorder-, Seiten- und Rueckenbild zeigen drei Koerper (Humanoid, Nashorn, Kaefer) | ein breiter Panzerkaefer: Kuppelschale, grosses Messing-Zahnrad auf dem Ruecken, sechs kurze dicke Beine | Arm/Waffe hoch, Koerper kippt zurueck |
| SpringJumper | Sprungfeder | GearDesert | jumper | 255,255,255 | 271 R3 | A | keine; nur Leiste weiss | blauer Rundkoerper auf grosser Sprungfeder, zwei duenne Arme, Antenne; Leiste hellblau | Hocke, Feder/Beine zusammengedrueckt |
| DustDevilBot | Staubwirbel | GearDesert | charger | 255,120,60 | 271 R4 | B | wirkt wie Bohrer-Panzer, nicht kreiselnd (M-0547: Kreisel dreht den Koerper) | runder Kreiselkoerper mit Spiralring in der Mitte, flache Basis; Spiralring dreht beim Kreisel-Angriff | Scharren: Vorderteil gesenkt, ein Vorderfuss kratzt |
| ClockMender | Uhrwerk-Heiler | GearDesert | mender | 80,220,120 | 271 R5 | A | keine | tuerkis-gruener Kettenroboter, Uhrwerk-Fenster in der Brust, ein langer Reparaturarm mit Schluessel | Arme hoch, Reparaturarm hebt sich |
| SludgeCrawler | Schlammkriecher | AcidSwamp | swarm | 160,240,80 | 272 R1 | A | keine; fuer Schwarm klein und mit wenigen Segmenten | blaugruene Raupe, 4 Segmente, grosse Cyan-Augen, kleine Beine | Teile ziehen sich zur Kugel zusammen |
| AcidSpitter | Saeurespucker | AcidSwamp | spitter | 190,255,60 | 272 R2 | A | Storyboard 280 zeigt einen zweibeinigen Spucker; dieses Bogen-Bild (Kettentank) gilt | olivgruener Kettentank mit Frontkanone, zwei Glas-Saeuretanks, Manometer | Rohr hebt sich, Oberkoerper lehnt zurueck |
| BogLurker | Moor-Lauerer | AcidSwamp | lurker | 255,240,120 | 272 R3 | A | Leiste im Spiel gelb, Figur violett | violette Schlammkrabbe mit leuchtenden Augen, Schlammsockel; Leiste violett | Augen reissen auf, Koerper schnellt aus dem Boden |
| ToxicBloom | Giftbluete | AcidSwamp | bloom | 255,230,90 | 272 R4 | A | wirkt rein organisch, kaum Mechanik | rosa Blume auf Messing-Gelenkstiel, Blaetter aus Nietenblech, Messingkelch mit Magenta-Glut | Aufblaehen: Koerper waechst, Kelch oeffnet sich |
| MudThief | Schlamm-Dieb | AcidSwamp | thief | 255,205,60 | 272 R5 | A | gleiches Dieb-Skelett wie Glut-Kobold und Neon-Bandit | orangegelber Kobold mit grossem Beutesack und Schlammspritzern (Sack unterscheidet ihn) | Duck mit Schwung aus dem Beutesack |
| FrostDrone | Frost-Drohne | IceFactory | chaser | 255,255,255 | 273 R1 | A | Leiste weiss | graublaue Kugel mit Propeller, Eiskristall unter dem Bauch, zwei Greifarme; Leiste hellblau | tiefer Sprungansatz, Arme zurueck |
| IcicleTurret | Eiszapfen-Turm | IceFactory | spitter | 130,230,255 | 273 R2 | B | Vierbeiner wie Laser-Posten; Auftrag sagt fester Turm | fester Turm mit breitem Sockel statt Beinen, Eiszapfen-Kanone, Dampfrohre; orange bleibt | Rohr hebt sich, Oberkoerper lehnt zurueck |
| SkidBot | Rutsch-Bot | IceFactory | charger | 60,90,140 | 273 R3 | B | Fahrzeug ohne Roboter-Merkmale, rot gegen orange Turm | rote Kufen-Kiste mit zwei Greifarmen vorn und Scheinwerfer-Augen; Leiste im Spiel dunkelblau, besser rot | Scharren: Vorderteil gesenkt, ein Vorderfuss kratzt |
| SnowGolem | Schnee-Golem | IceFactory | tank | 130,210,255 | 273 R4 | A | gleiche Golem-Grundform wie drei andere | Gold-Weiss-Golem mit dicker Schneehaube und weissen Beinen (Haube unterscheidet) | Arm/Waffe hoch, Koerper kippt zurueck |
| EmberImp | Glut-Kobold | LavaForge | thief | 255,220,80 | 274 R1 | A | wirkt wie Teufelchen; Orange wie Lava-Schnecke | gelb-oranger flinker Kobold mit Glutkern im Bauch, Ohren statt Hoerner | Duck mit Schwung aus dem Beutesack |
| LavaSlug | Lava-Schnecke | LavaForge | bloom | 255,130,30 | 274 R2 | A | keine | Schnecke mit Kuppelhaus voller Lavarisse, zwei Rauchrohre, brauner Schleimsockel | Aufblaehen: Koerper waechst, Kelch oeffnet sich |
| AnvilBrute | Amboss-Brocken | LavaForge | tank | 255,150,40 | 274 R3 | A | Golem-Grundform | Goldgolem mit Amboss als Kopf, Hammer als Ansatzpose | Arm/Waffe hoch, Koerper kippt zurueck |
| SparkSwarm | Funken-Schwarm | LavaForge | swarm | 255,90,40 | 274 R4 | A | Leiste rotorange, Figur blaugrau | fuenf Metallkugeln mit blauem Strom; Leiste cyan | Teile ziehen sich zur Kugel zusammen |
| KiteDrone | Drachen-Drohne | SkyArchipelago | jumper | 255,230,90 | 275 R1 | B | gleiche rotorange Palette wie Ballon-Bomber | gelb-tuerkise Drachenraute mit Propeller und Fledermausfluegeln, kein Rot | Hocke, Feder/Beine zusammengedrueckt |
| CloudSniper | Wolken-Schuetze | SkyArchipelago | spitter | 120,220,255 | 275 R2 | A | realistisches Gewehr | blauer Roboter mit Fliegerbrille auf Wolke, Rohrkanone statt Gewehr | Rohr hebt sich, Oberkoerper lehnt zurueck |
| BalloonBomber | Ballon-Bomber | SkyArchipelago | bloom | 255,255,255 | 275 R3 | B | Leiste weiss, Figur rot | roter Flickenballon mit Korb und Bombe; Leiste rot | Aufblaehen: Koerper waechst, Kelch oeffnet sich |
| WindWisp | Wind-Geist | SkyArchipelago | mender | 255,255,255 | 275 R4 | A | gleiches Konzept wie Plasma-Geist; Leiste weiss | messing-tuerkiser Wirbelkoerper ohne Beine, Wirbel unten; Leiste tuerkis | Arme hoch, Reparaturarm hebt sich |
| AnglerBot | Angler-Bot | AbyssWreck | lurker | 150,255,220 | 276 R1 | A | keine | Messing-Angler mit Lampe an der Angel, grosses Maul mit Zaehnen | Augen reissen auf, Koerper schnellt aus dem Boden |
| JellyDrifter | Qualle | AbyssWreck | chaser | 220,190,255 | 276 R2 | A | Leiste lila, Figur blau | blaue Qualle mit Propeller und Kabeltentakeln; Leiste hellblau | tiefer Sprungansatz, Arme zurueck |
| CrabTank | Panzer-Krabbe | AbyssWreck | tank | 255,180,90 | 276 R3 | A | keine | rote Panzerkrabbe mit grossen Zangen, cyanfarbene Augen | Arm/Waffe hoch, Koerper kippt zurueck |
| EelSnapper | Blitz-Aal | AbyssWreck | charger | 230,255,80 | 276 R4 | A | Drachenkopf statt Aalkopf; Leuchtton wie Qualle | grauer Aal mit rundem Kopf und Cyan-Adern, Rueckenflosse; Leiste cyan statt gelbgruen | Scharren: Vorderteil gesenkt, ein Vorderfuss kratzt |
| InkSpitter | Tinten-Spucker | AbyssWreck | spitter | 90,210,255 | 276 R5 | A | keine | violetter Tintenfisch mit Rohr im Kopf (Farbe unterscheidet vom Kupfer-Titan) | Rohr hebt sich, Oberkoerper lehnt zurueck |
| PearlThief | Perlen-Dieb | AbyssWreck | thief | 255,245,210 | 276 R6 | A | keine | tuerkise Muschel auf Beinchen mit Perle | Duck mit Schwung aus dem Beutesack |
| GlitchBot | Glitch-Bot | NeonRuins | jumper | 255,70,200 | 277 R1 | A | keine | grauer Kastenroboter mit Magenta-Bildschirmen auf Federbeinen | Hocke, Feder/Beine zusammengedrueckt |
| LaserSentry | Laser-Posten | NeonRuins | spitter | 255,60,90 | 277 R2 | B | gleicher Bau wie Eiszapfen-Turm | fester Turm mit rundem Betonsockel, drehender Kopf, rote Laserlinse | Rohr hebt sich, Oberkoerper lehnt zurueck |
| MirrorDouble | Spiegel-Roboter | NeonRuins | chaser | 90,230,255 | 277 R3 | A | wenig Neon | Chrom-Ei-Roboter mit Cyan-Streifen und rosa Randlinien | tiefer Sprungansatz, Arme zurueck |
| CamoStalker | Tarn-Schleicher | NeonRuins | lurker | 120,255,170 | 277 R4 | A | Transparenz nur ueber Part-Transparenz loesbar | graugruene Echse mit Transparenz 0.5 und neongruenen Adern | Augen reissen auf, Koerper schnellt aus dem Boden |
| DroneMedic | Sani-Drohne | NeonRuins | mender | 255,70,90 | 277 R5 | A | baugleich zur Frost-Drohne; Leiste rot (Heiler anderswo gruen) | flache Scheibendrohne mit zwei Seitenrotoren und Pflaster-Kreuz aus zwei Balken; Leiste gruen | Arme hoch, Reparaturarm hebt sich |
| ScrapBandit | Neon-Bandit | NeonRuins | thief | 255,220,70 | 277 R6 | B | gold wie Schlamm-Dieb, nicht neon | dunkler Roboter mit Cyan-Neonmaske, rosa Sack | Duck mit Schwung aus dem Beutesack |
| CoreGuard | Kern-Waechter | ReactorCore | tank | 255,220,60 | 278 R1 | B | gleiche Golem-Silhouette wie Schmelz-Brocken | hoher Golem mit schmaler Taille, rundem Cyan-Reaktorbrustkern, blau-gold | Arm/Waffe hoch, Koerper kippt zurueck |
| PlasmaWisp | Plasma-Geist | ReactorCore | mender | 255,120,255 | 278 R2 | A | gleicht Wind-Geist; Leiste magenta, Figur cyan | violett-magenta Plasmakugel mit drei Ringen, ohne Beine | Arme hoch, Reparaturarm hebt sich |
| MeltdownBrute | Schmelz-Brocken | ReactorCore | bloom | 255,140,30 | 278 R3 | B | gleiche Golem-Silhouette wie Kern-Waechter | kurzer breiter Brocken ohne Hals, riesige Faeuste, Schlote auf den Schultern, glimmender Bauch | Aufblaehen: Koerper waechst, Kelch oeffnet sich |
| ShardSwarm | Splitter-Schwarm | ReactorCore | swarm | 90,230,255 | 278 R4 | A | keine | violette Splitter mit Blitzen; Leiste cyan | Teile ziehen sich zur Kugel zusammen |
| RodCharger | Brennstab-Ramme | ReactorCore | charger | 255,250,120 | 278 R5 | B | gleicht Saeurespucker (Kettentank mit gruenen Roehren) | niedriger Rammbock auf vier dicken Raedern, Schild vorn, sechs Brennstaebe hochkant auf dem Ruecken | Scharren: Vorderteil gesenkt, ein Vorderfuss kratzt |
| FusionHopper | Fusions-Huepfer | ReactorCore | jumper | 255,255,255 | 278 R6 | A | Leiste weiss; Federbeine wie Sprungfeder | orange Fusionskugel auf Federbeinen, Kugel leuchtet; Leiste orange | Hocke, Feder/Beine zusammengedrueckt |
| (Blechflitzer) | Blechflitzer | Arena | Hilfsgegner | goldene Aufzieh-Maus | 271 R6 | B | Bogen zeigt Dosenroboter mit Korb, der Code beschreibt eine goldene Aufzieh-Maus (`ScrapSprinterService.luau` Zeile 3) | goldene Aufzieh-Maus mit Schluessel im Ruecken; vom Bogen nur Beinstil | flieht, kein Auftakt |

## Typ-Regeln fuer alle Gegner
- **Golem-Familie** (Schnee-Golem, Amboss-Brocken, Kern-Waechter, Schmelz-Brocken): vier gleiche Koerperbauten, nur Farbe verschieden. Entscheidung: gemeinsames Skelett, aber je ein Kopf- oder Silhouettenmerkmal (Schneehaube, Amboss, Reaktorkern, breiter Brocken ohne Hals).
- **Zwei Tuerme** (Eiszapfen-Turm, Laser-Posten): gleicher Bau. Entscheidung: Eiszapfen-Turm Sockel mit Kanone, Laser-Posten rundes Betonpodest mit drehendem Kopf; keine Vierbeiner.
- **Drei Diebe** (Schlamm-Dieb, Glut-Kobold, Neon-Bandit): gleiches Skelett. Entscheidung: Beutesack nur beim Schlamm-Dieb, Ohren beim Kobold, Neonmaske beim Bandit.
- **Typ-Leistenfarbe (Vorschlag, Umsetzung hinter FeatureFlag):** Heiler gruen, Dieb gelb, Schwarm limette, Springer cyan, Charger magenta, Spucker orange, Lauerer violett, Bluete rosa, Tank stahlblau, Chaser rot. Weiss entfaellt. Gilt nur fuer die Leiste, nicht fuer Warnflaechen.
- **Ansatzposen:** jeder Typ bekommt seine eigene Pose (Tabelle oben, Spalte Ansatzpose). Heute nutzt jeder Gegner dieselbe Duck-Pose (M-0552).

## Bosse (BossConfig, 12)
| Boss | Referenz | Eignung | Referenz wird so veraendert (Grund) | Zielaussehen |
|---|---|---|---|---|
| Tiefen-Krake (Boss_RustKraken) | 284 Medaille 1, 282, 283 | A | Rueckseite aus 282 mit Geisterarmen: nur acht feste Arme uebernehmen; Luke mit einem Kern aus 283 statt drei | Kupfer-Kraken mit gelben Linsenaugen, Messingnieten, Luke mit Manometer |
| Uhrwerk-Sphinx | 284 M2 | B | echte Pharaonenmaske zu nah an bekanntem Motiv | Sphinx-Kopf aus Messing mit Zahnrad-Stirn und Uhr statt Kopftuch-Streifen |
| Moor-Mutter | 284 M3 | A | frueherer Groot-Verdacht bei REF_BOSS_150 (Kachel nicht verwenden); diese Medaille ist eine moosige Kuppel und gilt | Schlammtopf-Kuppel mit Rohren, gruenen Augen, Moosbehang |
| Frost-Vorarbeiter | 284 M4 | A | keine | Eis-Helm mit Schutzbrille und Gitterkinn auf hellblauem Grund |
| Magma-Schmied | 284 M5 | A | keine | dunkler Visierhelm mit orangen Augenschlitzen, Dampfrohre |
| Sturm-Admiral | 284 M6 | A | Hintergrund nachtblau statt blau, damit er sich von Netz-Waechter trennt | Dreispitz auf Roboterkopf mit blauen Blitzen |
| Glocken-Leviathan | 284 M7 | A | keine | Messingglocke mit Gittergesicht und violetten Augen |
| Netz-Waechter | 284 M8 | B | drei aehnliche Visierkoepfe (mit Gold-Koloss und Kern-Herrscher) | eckiger Monitor-Kopf mit Cyan-Scanlinie auf Tuerkis |
| Kern-Herrscher | 284 M9 | B | Aehnlichkeit mit anderen Koepfen | Kopf mit Strahlenkranz aus roten Staeben auf Karminrot |
| Himmels-Wal | 284 M10 | B | zeigt den ganzen Koerper statt des Kopfes, tuerkis wie die Krake | Walkopf mit rundem Bullauge auf Himmelblau |
| Goldener Koloss (Boss_GoldColossus) | 284 M11 | B | Gold-Hintergrund wie Sphinx | schwerer Goldkopf mit breitem flachem Kiefer ohne Visier auf Warmorange |
| Schlacken-Herz | 284 M12 | A | keine | brennender Rippenkaefig mit Glut auf Anthrazit |

Auftritt: Storyboard 285 gibt den Ablauf vor (Boden bricht, Faust, Aufstieg, Ganzkoerper, Gebruell mit Ring, Scheinwerfer). Der gezeigte Golem ist kein Boss der BossConfig und bleibt nur Ablauf-Vorlage. Phasenwechsel (M-0514): neuer Auftrag 313 `Boss_Phasenwechsel_Storyboard`.
## Titan
| Teil | Referenz | Eignung | Referenz wird so veraendert (Grund) | Zielaussehen |
|---|---|---|---|---|
| Luke bei 25 Prozent | 282 Nahaufnahme, 283 Bild 5 | A | 282 zeigt drei Kerne, 283 einen; im Spiel entscheidet die Zahl der Schwachstellen (WeakpointController) | Doppeltuer mit Manometer-Rahmen, runde klar getrennte Kerne mit Cyan-Ring |
| abfallendes Teil | 283 Bild 3 | A | im Spiel faellt heute nur ein Klon als Brocken (M-0560) | ein echtes Armglied loest sich (Funke, Fall, Rauchfahne), das Original wird ausgeblendet |
| Rauch und Funken | 283 Bild 6 | A | Rauch verdeckt in 283 Teile (wie M-0566) | Rauch seitlich der Luke, Funken am Armstumpf |
| Rueckseite | 282 Rueckansicht und Draufsicht | B | Geisterarme; Luke im Spiel vorn (+Z) | acht feste Arme, Auspuffrohre am Ruecken |
