---
tags: [o76, entscheidungen, offen]
project: ScrapTitan
---

# O76 – Stand, Entscheidungen, offene Punkte

Von Hand gepflegt (der Generator fasst diese Datei nicht an). Zurück zum [[00_Dashboard]].

## Pakete
C Schneiden und Beute → D Fenster/HUD → A2 Titanen → B2 Welt → F Ton → G Spielgefühl/Wiederkommen → E Außenauftritt → H Leistung/Abnahme

## Befunde
- Forschung: `docs/research/videos.md`, `erkenntnisse.md`, `top30.md`
- Vorher war beim Schneiden der Bildschirm überstrahlt: viele Lichter, Strahlen und zwei Werkzeuge lagen übereinander.

## Entscheidungen (Paket C, Schalter `FeatureFlags.NEW_CUT`)
- Nur noch eine Treffer-Rückmeldung (`CutFeelController`): ein Strahl, ein Licht, ein Werkzeug.
- Überlast-Phase aus (`OVERLOAD_PHASE = false`): vier Banner und grelles Orange versteht kein Kind.
- Kleinster Titan hat doppelte Teil-Leben, damit man Risse sieht.
- Offen aus Kritik: Teilname liegt hinter der Titanleiste; Rucksack noch klein; im schmalen Fenster überlappt "Mehr" die Zielleiste; Risse wirken noch wie Striche.
- Rucksack in zwei Spalten bis zur Schulter, verdeckt die Figur nicht.
- Beim Verkauf nur Stempel und Münzen, keine dreifache Betragsanzeige.

## Offen
- Spielstände unverändert: `SCHEMA_VERSION = 6`.
- Game-Pässe muss die Inhaber:in selbst anlegen.
- Prüfskripte und Projekt-Skills: Vorschlag in `docs/o76/next/werkzeuge.md`, noch nicht angelegt.
