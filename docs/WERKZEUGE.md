# Werkzeuge für SCRAP TITAN

Stand: 13.12.2026, Runde 1 der Werkzeug-Offensive.
Bewertet wird nur, was nachgesehen wurde. „Ungeprüft“ heißt: nicht darauf verlassen.

## 1. Haben wir – nutzen wir – nutzen wir schlecht – fehlt

| Werkzeug | Wofür | Stand | Befund |
|---|---|---|---|
| Rojo 7.6.1, Rokit 1.2.0 | Code nach Studio, Werkzeugversionen | genutzt | in Ordnung |
| Selene 0.30.1, StyLua 2.4.1 | Fehlersuche, Format | genutzt | Format war in 35 Dateien uneinheitlich, behoben |
| Lune 0.11.2 + `tools/release_gate.ps1` | 25 Prüfungen vor jedem Sichern | genutzt | in Ordnung |
| GitHub-Prüfung `.github/workflows/ci.yml` | prüft jeden Stand auf main | **war defekt** | 229 rote Läufe, repariert; erster grüner Lauf 233 (Rokit über `CompeyDev/setup-rokit`, fest auf geprüfte Version) |
| Wally 0.3.2 | Zusatzpakete | schlecht | TopbarPlus, Cmdr, Signal, Zone werden vom Spiel nicht benutzt |
| darklua, luau-lsp, wally-package-types | Code verdichten, Typen | nicht benutzt | schaden nicht |
| asphalt 2.0.2, rbxcloud 0.17.0 | Hochladen, Open Cloud | selten | Schlüssel nie anzeigen |
| Claude-Hooks (nach Änderung, beim Beenden) | Format, Fehler, Tests | genutzt | in Ordnung |
| Eigene Skills | endlos-ausbau, combat-juice, ui-polish, viral-loop | teils | die letzten drei selten benutzt |
| Roblox-Studio-Verbindung (MCP) | bauen, testen, messen | genutzt | wichtigstes Werkzeug |
| Blender 5.3 + Verbindung | 3D-Modelle | genutzt | fremde Bibliotheken und KI-Erzeuger aus |
| Figma, Canva, Browser | Entwürfe, Nachsehen | kaum | für Vorschaubilder möglich |
| ffmpeg 9.1, Python 3.12, Node 24 | Video, Skripte | genutzt | in Ordnung |
| Studio-Plugins | – | nur Rojo | weitere nicht nötig |
| Szenen-Analyse (eingebaut) | Dreiecke, Speicher, Lecks | **neu genutzt** | Titan 124.000, Hafen 119.000 von 388.000 Dreiecken |
| StudioTestService (eingebaut) | Test mit mehreren Spielern | **neu genutzt** | `tools/studio/zweispieler.luau` |
| Geräte-Simulator | Handy-Ansicht | genutzt | in Ordnung |
| Netzwerk-Simulator (eingebaut) | langsames Netz | **neu genutzt** | bei 400 ms: Münzen reagierten erst nach 1 s, jetzt nach 0,09 s |
| MicroProfiler | Ruckler | ungenutzt | braucht Studio im Vordergrund |
| Analytics | Trichter, Geldflüsse | **verbessert** | vorher nur 10 von rund 35 Geldquellen erfasst |
| ConfigService | Werte ändern ohne Neustart, A/B-Test | fehlt | Liste A |
| Abzeichen | Sammeln, Wiederkommen | **neu genutzt** | 5 angelegt am 14.12.2026, 0 Robux; wirken nach dem Veröffentlichen |
| Neue Audio-Schnittstelle, Input Action System | Ton, Eingaben | alt selbstgebaut | Umbau groß, kaum sichtbar |

## 2. Bewertung

A) Sofort (kostenlos, sicher)
- Geldflüsse vollständig messen — **erledigt**
- Zwei-Spieler-Test — **erledigt**
- GitHub-Prüfung reparieren — **erledigt**
- Titan-Netze in Blender vereinfachen (weniger Dreiecke am Handy)
- ConfigService für Münz- und Belohnungswerte
- Netzwerk-Simulator: Münzen geprüft und verbessert — Kampf und Käufe noch offen
- Fünf Vorschaubilder aus dem Spiel erzeugen (Ideen stehen in `LAUNCH_CHECKLIST.md`)

B) Später (braucht Vorbereitung oder dein Ja)
- Abzeichen: freigegeben; 5 pro Tag kostenlos. **erledigt** (Nummern in `src/shared/config/Badges.luau`)
- Vorschaubild-Personalisierung: 2 bis 5 Bilder aktivieren (im Creator-Dashboard)
- UIBlur (Studio-Beta): unscharfer Hintergrund hinter Fenstern
- Ungenutzte Pakete entfernen

C) Nein
- Character Controller Library, High-Fidelity-Bewegung: Beta, Umbau des ganzen Spiels
- Lute statt Lune: kein Gewinn für den Spieler
- Netzwerk-Bibliotheken (Zap, Blink): kein gemessenes Netzproblem
- Zusätzliche Plugins: ungeprüfte Plugins können Hintertüren enthalten, derzeit fehlt nichts

## 3. Fristen von Roblox
- 12.01.2027: `Workspace.RejectCharacterDeletions` Stufe 3 — Textsuche: kein Gerät-Code löscht Figurteile
- 21.01.2027: `GetProductInfoAsync` ohne `ProductId` bei Spielpässen — wir benutzen die Funktion nicht

## Quellen
- https://devforum.roblox.com/t/weekly-recap-december-7-december-11-2026/5027988
- https://devforum.roblox.com/t/rdc26-what-we-announced/4865880
- https://create.roblox.com/docs/production/publishing/badges.md
- https://create.roblox.com/docs/production/publishing/thumbnails.md
- https://create.roblox.com/docs/reference/engine/classes/StudioTestService.md

## Angewendet am 14.12.2026

- Blender: Titan (Rost-Krake) sparsamer gebaut und im Spiel eingetauscht. Gezählt im Studio: 155.720 → 104.412 Dreiecke (19 Modelle, 113 Netze, Größe und Lage höchstens 0,9 % anders). Probeschnitt: Spitze fällt, Beute kommt an. Handy-Bildrate nicht gemessen.
