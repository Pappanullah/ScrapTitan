# Welle 2 (UI-Gipfel): Design-System v3 als Entwurf

Stand 25.12.2026. Nur Dokumente, nichts in `src/`.

## Ergebnis
- `SYSTEM_V3.md`: Farbe mit 8 Familien x 5 Stufen (gerechnet), 4 Modi, 1.5 Kontrasttabelle aus echten Figma-Werten, Atmosphaere-Mischung (Worst-Case Weiss auf Fenster 5,35), 6 Materialrezepte, Licht-Gesetz, Textur- und Instanzbudget, Typografie 14 bis 48, Raster/Tippflaechen/Daumenzonen, Symbolfamilie und Seltenheitsformen, Ton- und Haptikplan, UX (erste 60 s, 3 HUD-Zustaende), Leistungsbudget, UIScale, 7 Komponentenmodule, 10 offene Punkte.
- `BEWEGUNG_V3.md`: 9 benannte Bewegungen mit ms, Easing, Ueberschwingen, Staffelung, Rueckfall; TweenInfo-Tabelle; Mikrointeraktions-Matrix (11 Elemente x 8 Zustaende); Fenster-, Reiter-, Muenz-, Fundablaeufe; Kappbarkeit; Messplan.
- `IDEEN_V3.md`: 28 Ideen bewertet (10 JA, 12 SPAETER, 6 NEIN), die 10 besten spezifiziert.
- `PRINZIPIEN.md` P-56 aktualisiert (Haptik laut Doku moeglich, Geraetetest offen).
- `messskripte/kontrast_v3.py`: wiederholbar (Kontrast, Stufen, Atmosphaere, Farbenblind-Simulation).

## Wichtigste Messbefunde (Beweis C = gerechnet)
- Gedaempfter Text auf Fenster-oben nur 3,60 zu 1; Lila-Text auf Fenster-unten 2,92; Gefahr-Text auf Fenster-unten 3,50: unter 4,5, werden per Regel ausgeschlossen.
- Meine v2-Knoepfe in Orange, Cyan, Stahl haben weisse Schrift mit Mittel-Kontrast 1,97 bis 2,87: nur ueber die Kontur lesbar. v3 stellt Orange/Gold/Stahl auf Navy-Schrift um.
- Farbenblind: Seltenheit nur 2 von 21 Paaren kritisch (Delta E unter 12), Form der Eckmarke traegt den Rest.

## Beweisstufe und Grenzen
- Kontraste und Farbenblind-Simulation: gerechnet (C), nicht am gerenderten Bild nachgemessen (kommt in Welle 3).
- Alle Bewegungswerte, Zeiten, Instanzzahlen, Daumenzonen, Roblox-Leisten: Entwurf (D/E). Back-Ueberschwingen ca. 10 Prozent ist Vermutung (E), Messplan in BEWEGUNG_V3 Abschnitt 7.
- Haptik auf Handys: laut Doku moeglich, am Geraet ungeprueft (Stufe A offen).

## Offen
Entscheidungstabelle in SYSTEM_V3 Abschnitt 11 (Nr 5 bis 10 unbekannt/offen).
