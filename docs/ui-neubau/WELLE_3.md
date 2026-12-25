# Welle 3 (UI-Gipfel): Figma-Bausteine v3, Zwischenstand

Stand 25.12.2026. Nur Figma (Datei "Scrap Titan UI Kit", Seite "Bausteine v3", Seiten-ID 39:43) und Dokumente. Nichts in `src/`. Die alten Seiten (Bausteine v2, Bildschirme v2) sind unangetastet.

## Fertig (Beweis B: im Figma-Bild gesehen)
| Baustein | Figma-ID | Inhalt |
|---|---|---|
| Sammlung "Farben v3" | VariableCollectionId:39:2 | 40 Variablen: 8 Familien x 5 Stufen (licht, hell, mittel, dunkel, boden), Scopes gesetzt, Code-Syntax `var(--farbe-<familie>-<stufe>)` |
| Knopf v3 | 40:142 | 7 Farben x 3 Zustaende (Normal, Gedrueckt, Gesperrt) = 21 Varianten; Boden an Variable gebunden; Schrift Orange/Gold/Stahl Navy, uebrige weiss mit Kontur (SYSTEM_V3 1.5); Schloss gezeichnet |
| Seltenheit v3 | 41:30 | 7 Marken mit Form: Kreis, Quadrat, Raute, Sechseck, Stern (gold gefuellt), Funke, Secret (Navy-Raute mit Regenbogenrand) |
| Stufenpunkte v3 | 41:82 | 0 bis 5 Punkte |
| Fortschrittsring v3 | 41:107 | 0, 25, 50, 75, 100 Prozent, echter Ring (erste Fassung hatte Tortenstuecke, korrigiert) |
| Karte Sammlung v3 | 43:33 | Secret (Regenbogenrand ohne Naht), Mythisch mit Holo-Streifen, Album-Silhouette "Unbekannt" mit gezeichnetem Fragezeichen |
| Titan-Auge v3 | 44:28 | 5 Zustaende: Ruhe, Blinzeln, Freude, Sorge, Schlaf |
| Storyboard Muenzkaskade | 44:29 | 5 Bilder: 0, 150, 350, 600, 900 ms |

## Eigene Fehler in dieser Welle
- Fortschrittsring zuerst falsch (Tortenstuecke statt Ring): korrigiert.
- Regenbogenrand hatte eine harte Naht (letzte Stufe Rosa, erste Rot): letzte Stufe jetzt Rot.
- Blinzel-Auge war auf dunklem Grund fast unsichtbar: jetzt hell gefuellt.
- Storyboard Bild 3: Muenzen deckten die Geldzahl: verschoben (jetzt leicht uebereinander, akzeptiert).

## Bekannte Grenzen (ehrlich)
- Farbverlaeufe sind in Figma nicht an Variablen bindbar: nur Boden und Kontur sind gebunden, die Verlaufsfarben sind Festwerte mit den Hex-Werten aus SYSTEM_V3 1.2.
- Das Schlaf-Auge (Oberlid als Kasten) wirkt grob: Nachbesserung offen.
- Knopfzustaende Hover, Fehler, Erfolg, Laden fehlen noch (Hover nur PC).
- Kontraste sind aus Hex gerechnet (C), noch nicht am gerenderten Bild gemessen.

## Nachtrag (25.12.2026, zweite Runde, Beweis B: im Figma-Bild gesehen)
| Baustein | Figma-ID | Inhalt |
|---|---|---|
| Reiter v3 | 47:38 | 3 Farben x aktiv, inaktiv, gesperrt; Leuchten in Familienfarbe (Fehler "alle orange" korrigiert) |
| Schalter v3 | 47:54 | an, aus, gesperrt; Tippflaeche 56x44 unsichtbar |
| Regler v3 | 47:69 | 0, 50, 100; Tippflaeche 220x44 |
| Haken-Kasten v3 | 47:81 | an, aus, gesperrt; Haken gezeichnet; Tippflaeche 44 |
| Schliessen v3 | 47:92 | normal, gedrueckt; Tippflaeche 56 |
| Fensterrahmen v3 | 49:86 | 3 Kopffarben (Orange, Cyan, Lila), Metallstreifen, Titelplakette, 4 Nieten, harter Schatten, Schliessen als Instanz, Tablett mit 3 Platzhaltern |
| Banner v3 | 49:115 | Fund, Neu, Warnung ("Dir fehlen $1.200"), Info; Ikonen gezeichnet |
| Storyboard Oeffnungsrituale | 50:66 | 7 Stufen mit Strahlen, Partikeln, Dauer, Ton, Haptik |
| Text-Stile | - | 7 Stile "Text v3/14" bis "Text v3/48" (Fredoka One) |
| Effekt-Stile | - | 5: Schatten hart 4 und 6, Halo Leuchtmasse, Halo Secret, Kantenlicht innen |
| Masse v3 | VariableCollectionId:50:14 | 18 Variablen (Abstaende, Tippflaechen, Radien, Striche) |
| Bewegung v3 | VariableCollectionId:50:33 | 20 Variablen (Zeiten in ms, Prozentwerte) |

Weitere eigene Fehler: Ritual-Storyboard zeigte den Stufennamen doppelt (Marke hatte eigene Beschriftung): ausgeblendet. Leuchten-Farbe der Reiter war bei allen orange: korrigiert.

## Noch offen (Welle 3)
Hinweisleiste, Geld-Pille mit Titan-Auge als Baustein, Karte v3 mit 7 Stufen x 4 Zustaende, Knopfzustaende Hover/Fehler/Erfolg/Laden, Handy- und PC-Groessen der Bausteine, Schlaf-Auge nachbessern. Die Bausteine werden in Welle 4 an den Bildschirmen geprueft und dabei nachgezogen.
