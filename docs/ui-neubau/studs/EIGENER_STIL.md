# EIGENER_STIL: "SCHROTTWERK" (Stand 25.12.2026, Entwurf v1)

Gilt ab jetzt fuer alles. Ersetzt den Leitfaden-Entwurf. Die Vorlagen sind Inspiration (Familie: bunt, dicke Kontur, Glanz oben, Band je Fenster, Zustandsfarben). Der Stil unten ist eigenstaendig: Blech, Fasen, Nieten, Kupfer, Messing. Zahlen aus eigenen Messungen ([messung_eigene_vorlagen.json](werkzeuge/messung_eigene_vorlagen.json), Stufe C, an weichem Bild) nur als Orientierung; Entscheidungen sind meine, Beweisstufe E bis zur Pruefung im Bild.

## 1. Abstand zu den Vorlagen (Pflicht, wird in der blinden Jury geprueft)
| Merkmal | Vorlagen | SCRAP TITAN |
|---|---|---|
| Fensterform | breit ca. 2:1, kleiner Rundradius | **4:3 hochformatiger**, Ecken als **45-Grad-Fase** |
| Band | gerade Leiste, Kristallglanz | **Blechband mit Kerbe links fuer Zahnrad-Medaillon, Schraubenreihe unten** |
| Muster | Noppen, Strahlen | **Nieten, Rautenblech, Zahnradband** |
| Motive | Kisten, Lucky Blocks | **Schrott, Zahnraeder, Schrauben, Kupferrohr, Messingteile** |
| Premium | Regenbogen | **Violett mit Messing-Glanzkante** |
| Seltenheit | nur Farbe | **Farbe + Form + Wort** |
| Innenflaeche | Dunkelblau | **warmes Dunkelstahl-Blau #1B2038 mit Rautenblech 10 Prozent** |

## 2. Messbare Regeln (Referenz: UI-Hoehe 1080 px, im Spiel mit UIScale)
- **Kontur aussen:** #14100C, 3 px. Titel- und Gross-Plaketten 4 px. Innenkante (Lichtkante): Weiss 35 Prozent Deckkraft, 1 px, nur oben und links.
- **Eckform:** Fase 8 px (Fenster), 6 px (Knoepfe), 4 px (Plaketten), Kacheln 6 px. Im Spiel als 9-Slice-Bild, nicht UICorner.
- **Schlagschatten:** Versatz (0, +4 px), Weichheit 0, #14100C bei 55 Prozent. Gedrueckt: Versatz (0, +1 px), Knopf 3 px nach unten.
- **Flaechenverlauf:** vertikal, 3 Stops: 0 Prozent = Grundfarbe +14 Prozent Helligkeit, 50 Prozent = Grundfarbe, 100 Prozent = Grundfarbe -18 Prozent Helligkeit.
- **Glanz:** obere 22 Prozent der Hoehe, Weiss 38 Prozent Deckkraft nach 0 (UIGradient), plus 2 px Kante bei 50 Prozent. Nur auf Knoepfen, Plaketten, Baendern, nie auf Innenflaechen.
- **Raster:** 8 px. Abstand zwischen Elementen mindestens 12 px. Fensterrand innen 16 px.
- **Fenster:** Seitenverhaeltnis 4:3 (plus/minus 0,1). PC: Breite 34 bis 48 Prozent der Bildschirmbreite. Handy-Querformat: Breite hoechstens 70 Prozent, Hoehe hoechstens 85 Prozent. Band 11 Prozent der Fensterhoehe, mindestens 44 px. X-Knopf 44x44 px, rot.
- **Tippflaechen:** mindestens 44x44 px. Schrift mindestens 14 px.
- **Muster:** Nieten Durchmesser 6 px, Abstand 24 px, an Ecken und unter dem Band. Rautenblech-Overlay 10 Prozent Deckkraft. Zahnradband (Streifen mit Zahnradreihe) 8 px hoch unter dem Band bei Premium-Fenstern.

## 3. Schriftleiter (siehe [SCHRIFT.md](SCHRIFT.md))
FredokaOne fuer Titel/Zahlen/Knoepfe, GothamBold fuer Kleintext. Stufen: 14, 16, 18, 22, 28, 36. Weiss #FFFFFF, Kontur #14100C 2 px (bis 22), 3 px (ab 28), Schatten (0, 2). Zahlen/Preise: #FFD23F oder Weiss.

## 4. Farbfamilien (je Funktion; Basis bleibt UiTheme.COLORS, neue Werte werden zuerst als Token angelegt)
| Funktion | Grundfarbe | Dunkel | Hell | UiTheme |
|---|---|---|---|---|
| Hauptaktion / machbar | #43D959 | #1E8F33 | #9BFF8F | ACCENT_SUCCESS |
| Premium | #BC68FF | #6B2FB0 | #E3B8FF | ACCENT_MAGENTA |
| Gold/Belohnung (Claim, Zahlen) | #FFD23F | #C98F0A | #FFF0A0 | ACCENT_GOLD |
| Erledigt | #8C97B0 (Stahlgrau) | #4D566B | #C4CEE8 | neu: DONE |
| Gesperrt | #5A5F70 | #2F3340 | #8A90A3 | neu: LOCKED |
| Gefahr / Schliessen | #FF483E | #A8201A | #FF9C93 | ACCENT_DANGER |
| Info / Aufgaben | #1EC8FF | #0B7FA8 | #A6EEFF | ACCENT_CYAN |
| Kupfer (Shop) | #D9833A | #8F4A12 | #FFC48A | METAL_COPPER |
| Messing (Pass) | #E3B04B | #946A12 | #FFE19A | METAL_BRASS |
| Stahl (Einstellungen) | #8A96AE | #4D566B | #D5DCEB | neu: STEEL |
| Fenster-Innen | #1B2038 | #101326 | #2A3158 | BG_PANEL |
| Kontur | #14100C | | | OUTLINE (bleibt #0E111E im Code; Entscheid siehe Welle 1) |

Bandfarbe je Fenster: Shop Kupfer, Aufgaben/Ziele Cyan, Sammlung/Index Stahlblau (#4B7BC8), Pass Messing, Kampf/Gefahr Rot, Fertigkeiten Violett, Einstellungen Stahl, Karte Gruen, Handel Cyan-Gruen.

## 5. Seltenheit (6 Stufen: Farbe + Form + Wort)
| Stufe | Farbe | Form (Plakette/Kartenecke) | Wort |
|---|---|---|---|
| Gewoehnlich | #B9C2D6 | Kreis mit Niete | GEWOEHNLICH |
| Selten | #4DA3FF | Raute | SELTEN |
| Episch | #BC68FF | Sechskant (Mutter) | EPISCH |
| Legendaer | #FFD23F | Zahnrad 8 Zaehne | LEGENDAER |
| Mythisch | #FF4D6D | Saegeblatt (12 Spitzen) | MYTHISCH |
| Geheim | #FF5CC8 mit dunkler Mitte | Schluessellochschild | GEHEIM |
Kartenrand 3 px in der Seltenheitsfarbe, Namensband unten in Dunkelton.

## 6. Zustandsmatrix Knopf (normal, hover, gedrueckt, gesperrt, erledigt, aktiv, Fehler)
normal = Grundfarbe-Verlauf; hover = +8 Prozent Helligkeit, Glanz +10 Prozent; gedrueckt = -10 Prozent, 3 px runter, Schatten 1 px; gesperrt = #5A5F70-Verlauf, Glanz 0, Symbol 50 Prozent; erledigt = Stahlgrau, Haken-Plakette in der Ecke; aktiv = Gold-Rand 3 px + leichtes Pulsieren (nicht bei LowVfxMode); Fehler = Rot-Rand + 2x Wackeln (0,25 s).

## 7. Tiefe der Bildschirme
Fenster liegt auf halbtransparenter Abdunkelung 35 Prozent (#0A0C18) nur bei Vollfenstern; HUD und Pop-ups ohne Abdunkelung. Welt bleibt sichtbar.

## 8. Grenzen
Alle Hex-Werte sind Entwurf und werden nach Paket 1 bis 3 gegen Gemini-Ergebnisse gemessen und angepasst. Gemini darf keine Schrift liefern.
