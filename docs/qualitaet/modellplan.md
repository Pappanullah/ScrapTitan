# Modellplan und Beratungs-Protokoll

Teil 0 geprueft am 23.12.2026 (claude-code-guide, Quellen: code.claude.com/docs/en/advisor.md, sub-agents.md, model-config.md, desktop.md).

## Was es gibt
- `/advisor opus` existiert (auch Desktop-App ab v2.1.260), ist aber als veraltet markiert: Abschaltung fuer Abos am 5. Januar 2027. Berater muss gleich stark oder staerker sein als das Hauptmodell (Sonnet baut, Opus berät: dokumentiertes Paar).
- Dauerhaft belastbar: Subagent mit `model: opus` (Frontmatter) oder Agent-Aufruf mit `model: "opus"`. Umgesetzt als `.claude/agents/berater.md`.
- Modellwahl der Sitzung: Desktop-App, Picker rechts unten unter dem Eingabefeld; Strg+Shift+I oeffnet das Modellmenue.

## Regeln
- Sonnet (ich) baut und prueft im Spiel. Opus (berater) nur Rat/Plan/Review, hoechstens 3 pro Paket, Auftrag hoechstens 15 Zeilen, Antwort hoechstens 40 Zeilen. bauer fuer klare Bauaufgaben, sucher zum Lesen, pruefer gegen Gesetze. Nie zwei Agenten in einer Datei.
- Spar-Modus (nur Sonnet und sucher), wenn das Limit knapp wird; vorher melden.

## Protokoll
| Datum | Paket | Modell | wofuer | Aufwand |
|---|---|---|---|---|
| 2026-12-23 | Teil 0 | claude-code-guide | Advisor-Modus pruefen | klein (6 Abrufe) |
| 2026-12-23 | Teil 1 | 7x bauer (sonnet) | je ca. 29 Bilder katalogisieren | mittel (Bilder) |
| 2026-12-23 | Gegner-Angriffe | berater (opus) | Plan der Drei-Angriffe-Vorlage gegenlesen; fand Zustandsfehler, Pool- und Fairness-Risiken | klein (3 Dateien gelesen, 48 s) |
| 2026-12-23 | Gesamtsammlung Etappe A | 6x bauer (sonnet) | 69 neue Bilder einzeln katalogisiert (je 10 bis 13), 0 nicht gesehen, ca. 70 bis 95 s je Agent | mittel |
| 2026-12-23 | BillboardGui M-0522 | berater (opus) | 3 Hypothesen und 1 Kreuztest; Test brachte die Loesung (AlwaysOnTop-Gui zeichnet nie), Opus-Hinweis zu ArtDirectionService (nur Server) richtig; eigene Messung widerlegte seine Annahme "Marker war sichtbar" | klein (34 s, 9 Lesezugriffe), nuetzlich |
| 2026-12-23 | Gegner-Angriffe (7 Typen) | nur Sonnet (ich) | Bau und Messung selbst; keine Agenten, weil EnemyService eine Datei ist und Opus-Rat zum Muster schon vorlag | gross |
| 2026-12-23 | Etappe B (15 neue Bilder) | nur Sonnet (ich) | alle 15 Bilder einzeln selbst angesehen (je ein Read), 2 Zoom-Ausschnitte zur Gegenprobe (Beinzahl, 80 Prozent gegen 100 Prozent); keine Agenten, weil Aussehens-Urteile nicht an Haiku gehen und 15 Bilder in einem Rutsch unter einer Hand konsistenter sind; 15 Katalogzeilen, 9 Nachbesserungen, 15 neue Maengel (M-0567 bis M-0581), 13 neue Auftraege | mittel (kein Opus noetig) |
| 2026-12-23 | Etappe C (36 Gegner-Modelle) | nur Sonnet (ich) | Bau in Blender per Skript `tools/referenzen/blender_gegner.py`, 36 Modelle, Renderbilder einzeln angesehen; keine Agenten (Aussehen, eine Skriptdatei), kein Meshy (Credits gehen nur nach Ja) | gross |
| 2026-12-23 | Gratis-3D-Pipeline (Teil 1 bis 4) | berater (opus) 1 von 3, Sonnet (ich) | Berater las Vergleichsbild, Rezepte und zwei Codestellen: bestaetigte `generate_mesh` als Standard, A als Reserve, korrigierte meine Blickrichtungs-Aussage und nannte Handy-Tor und Textur-Risiko; Recherche, Tests und Doku selbst, keine Haiku-Agenten (Aussehensurteile) | gross |
| 2026-12-23 | Claude-Design-Pruefung (Lava Snail Bot) | nur Sonnet (ich) | GLB selbst zurueckgelesen, Bildvergleich selbst angesehen; kein Berater, weil die Entscheidung beim Nutzer lag und die Messung eindeutig war | mittel |
| 2026-12-23 | Pakete 0 und 1 (Studio-Import, Zweitlauf v2) | nur Sonnet (ich) | Studio-Suche, GLB-Messung, Bildvergleich selbst; kein Berater, weil Messung und Bild die Antwort liefern; Haiku nicht noetig | mittel |
| 2026-12-23 | 313-Bilder-Auswertung Teil A | 7 Sonnet-Agenten (je 45 Bilder, nur Ansehen und Beschreiben), ich allein Stichproben | Bild-Aussagen brauchen Auge; ich habe je Gruppe 10 Bilder auf Kontaktboegen nachgesehen (69 von 70 bestaetigt); kein Opus-Berater, weil die Entscheidungen (Regeln, Prio) aus den Zahlen folgen | gross |
| 2026-12-24 | Massenfertigung Claude Design: Vollstaendigkeit, Modellwahl-Versuch, Limit-Plan | nur Sonnet (ich), ein web-fetch-Agent fuer die zwei Hilfeseiten | Skriptmessung statt Bauchgefuehl; Hilfeseiten vom Agenten gelesen, Kernaussage (gemeinsamer Topf) durch eine zweite Suche bestaetigt; Berater nicht noetig | mittel |
| 2026-12-24 | Annahme-Automat und Ansicht der ersten drei Lieferungen | nur Sonnet (ich) | Messung und Bild selbst; kein Berater, kein Agent, weil Skriptzahl und Bildvergleich die Antwort liefern | mittel |
| 2026-12-24 | Durchsatz-Offensive Teil A und B (Zeitmessung, Werkzeuge) | Sonnet (ich), 2 Unteragenten (sucher Inventar 22 Dimensionen, bauer Referenzluecken) | Inventar: 13 von 13 Stichproben stimmen, 4 Gegenzaehlungen gleich; Luecken: 14 von 14 Pfade stimmen; kein berater, weil die Entscheidungen aus Messungen folgen | mittel |
| 2026-12-24 | Angriffe Teil A/B | vorab.py: 4 kaputte Eingaben (strict, rbxassetid, Trove, Glyphe, Format) erkannt, Fehlalarme entfernt; stapel.py: falsche Id, 11 Modelle, fehlende GLB; glb_clips.py: abgeschnittene und falsche Datei -> Abbruch Exit 1; Schlagmoment per zweitem Verfahren gegengeprueft | -- | -- |
| 2026-12-24 | Angriffe Teil C/D/E | Warteschlange: Pfade der Pakete und der Eingangsordner gegen die Dateien geprueft, 3 Fehler gefunden und behoben (Pfad zu PROMPT.md, KORREKTUR.md existiert nicht, Zoo-Idee Nr.); Landkarte: DropScrap nachgesehen und als kein Fehler gewertet; Randideen: Nr. 99 bis 133 lueckenlos, Verweise aus ZEITFRESSER, WARTESCHLANGE, LANDKARTE stimmen | -- | -- |
