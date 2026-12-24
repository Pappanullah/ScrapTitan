---
type: fehler
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [fehler/klasse]
aliases: []
quelle: docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fehlerklasse_Modelle

TL;DR: Kategorie Modelle, Animation, Bilder: 159 Maengel, davon 34 schwer oder blockierend, 38 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
159 Eintraege. Schwere: K 40, M 85, S 34. Status: behoben 38, gebaut 9, geprueft 3, offen 108, widerlegt 1.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0012: Brocken mit Form und Glut
- M-0337: orange und groesser
- M-0613: Master-Prompt verlangt 8 Clips, Selbsttest liest die GLB zurueck und zeigt Clip-Zahl
- M-0618: wichtige Farbflaechen als eigene Teile (eye_pupil_L/R, Zahnrad, Nietenband)
- M-0726: M-0722 behoben fuer PC

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0012 | Giesserei | Glutbrocken sind nackte gelbe Wuerfel -> **Brocken mit Form und Glut** | behoben |
| M-0337 | Dock, Sockel | Gewoehnlicher Kern war ein weisser Fleck -> **orange und groesser** | behoben |
| M-0513 | 3D-Erzeugung (Meshy Gratis-Tarif) | 100 Credits liegen bereit, aber Dateien (FBX/GLB) sind nicht herunterladbar ("Please upgrade plan to download models"); Probemodell Titan-Krake nur als Vorschau (docs/neubau-360/modelle/titan_krake/vo... | offen |
| M-0549 | Uhrwerk-Heiler | Heilstrahl und Reparaturwelle mit echten Schnitten nie ausgeloest -> **mit echtem Schnitt an zwei verletzten Gegnern pruefen** | offen |
| M-0557 | Luke, Brocken, dickere Risse, Rauch ... | Aufbau per Zaehlung gemessen, aber nie auf einem Foto gesehen (Studio-Fenster war minimiert, 3D schwarz) -> **Fotos Stufe 0 bis 3 vom selben Standpunkt** | offen |
| M-0564 | Test | Server schreibt IntegrityPercent zurueck auf 100, Testwerte nur ueber das Client-Attribut moeglich (C) -> **echtes Zerlegen bis 25 Prozent** | offen |
| M-0582 | 36 neue Modelle (Etappe C) | alle 36 Bodies sind in Blender gebaut und exportiert, aber im Spiel nicht zu sehen, solange sie nicht hochgeladen sind -> **Upload nach "Upload jetzt", dann Foto im Spiel (Stufe B)** | gebaut |
| M-0590 | Ursprung und Bodenlage | Modelle stehen in Blender mit Fuessen bei Z=0; ob EnemyService (ROOT_LIFT 2.2) sie im Spiel auf den Boden setzt, ist nicht gemessen -> **Foto im Spiel, Fuss-Hoehe messen** | gebaut |
| M-0592 | Zeremonie auf dem Handy | Zeremonie nur am PC-Fenster gesehen; Banner (440 px) plus Karte plus Balken ist jetzt 290 px hoch und kann auf dem Handy die Sicht auf den Spieler verdecken -> **Handy-Simulation iphone_17_pro, Hoehe ... | gebaut |
| M-0613 | Animationsclips | die GLB aus Claude Design enthaelt 0 Animationsclips (gemessen: `animations` fehlt), obwohl die Seite Animationen zeigt; im Spiel kaeme nur die Standpose an -> **Master-Prompt verlangt 8 Clips, Selbst... | behoben |
| M-0616 | Aehnlichkeit zur Referenz | ohne angehaengtes Bild weicht die Schnecke stark von der Referenz ab: Kuppel zu hoch, Schale blau statt graubraun, kein grosses Maul mit Lava, nur duenne Lavalinien (`vergleich_claude_design_lavaslug.... | offen |
| M-0617 | Roblox-Import | ob eine GLB mit Vertexfarben, 10 Teilen und diesen Namen in Studio importiert wird (Farben, Teilnamen, Massstab, Blickrichtung), ist nicht geprueft; ein Import laedt Meshes unter dem Konto des Nutzers... | offen |
| M-0618 | Detailfarben | Pupillen, Nieten und Zahnrad stecken in Vertexfarben; der Spielcode faerbt Teile flach per Hex-Teilname, dadurch gingen Pupillen (und Textur-Details) verloren, falls Roblox Vertexfarben nicht darstell... | behoben |
| M-0626 | Import nicht verifizierbar | nach "Import ist da" liegt im ganzen DataModel (Workspace, ReplicatedStorage, ServerStorage, StarterGui, Lighting, ServerScriptService, StarterPack) kein Modell mit "snail", "base_slime" oder "lava_cr... | offen |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Content_Uebersicht]], [[Gegner_Uebersicht]]
