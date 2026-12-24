---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/modell-pipeline/SKILL.md (Abschnitt Gratis-Standard), docs/AGENT_HANDOFF.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Modell_Gratis_3D

TL;DR: Studio `generate_mesh` mit Hint-Bild, Messen, Ausrichten, Teilnamen ohne Hex-Suffix: der Standard seit 23.12.2026.

## Wann
Fuer jedes neue Modell (Titan, Boss, Gegner, Begleiter).

## Voraussetzungen
Studio mit Rojo; Referenzbild; Anleitung `docs/neubau-360/modelle/ANLEITUNG_GRATIS_3D.md`. Hochladen nur nach dem Satz 'Upload jetzt <Dateiname>'.

## Schritte
1. Hint-Bild zuschneiden (eine Ansicht, hell, ohne Rauch, Funken oder Schatten) und mit `store_image` laden.
2. `generate_mesh` mit `hintImage`, `segmentation: explicit`, vier `partNames`, `maxTriangles 2500`, `size`, `async: true`.
3. Messen (Flaechen, Teile, Groesse), auf Boden 0 und Front -Z ausrichten, Rezept in `docs/neubau-360/modelle/gratis3d/rezepte.json` sichern.
4. Teilnamen `<Id>__<teil>` ohne Hex-Suffix (sonst wird die Textur weiss uebermalt); Leuchtaugen als Kugel `<Id>__eye__<Hex aus MESH_GLOW>`.
5. Vorlage `ReplicatedStorage.Assets.BB_<Id>`; Spielcode setzt `KeepTexture` (ArtDirectionService loescht sonst Texturen). Foto im Spiel per DevConsole `enemy_spawn`, vorher 20 Sekunden auf Texturladung warten.
6. Nie speichern oder veroeffentlichen ohne Ja des Nutzers; Test-Objekte im Edit-Place wieder entfernen.

## Pruefung
Dreiecke und Groesse gemessen, Foto PC und Handy-Simulation, Gate gruen.

## Verlinkte Skills
Skill `modell-pipeline`.

## Wenn es schiefgeht
Nicht benutzen: `generate_procedural_model` (72 Teile, schwarz, falsche Groesse), Hunyuan3D (Lizenzgebiet, EU ausgeschlossen). Generische Teilnamen wie `Part1` fuehren zu Fehlzuordnung: [[Vorfall_Generische_Teilnamen]]. Doppelte Vertexfarben machen die Figur schwarz: [[Vorfall_Vertexfarben_doppelt]]. Meshy nur nach ausdruecklichem Ja mit Kostenrechnung.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Vorfall_Generische_Teilnamen]], [[Vorfall_Vertexfarben_doppelt]], [[ArtDirectionService]], [[Fehlerklasse_Modelle]], [[Entscheidung_Hochladen_und_Speichern]]
