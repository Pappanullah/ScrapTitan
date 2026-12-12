# Werkzeuge und Arbeitsweise (Stand 12.12.2026)

"Geprüft" = heute in dieser Sitzung oder an der genannten Quelle gesehen. Sonst steht es dabei.

## Schon da und verbunden

| Name | Wofür | Preis | Quelle | Lizenz für Spiele | Zugriff | Risiko | Empfehlung |
|---|---|---|---|---|---|---|---|
| Roblox Studio MCP | bauen, testen, Bilder; Modell-, Material-, Animations-Erzeugung | gratis | [Doku](https://create.roblox.com/docs/studio/mcp) | Roblox-Bedingungen | dein geöffneter Ort | Erzeugtes prüfen | ja, Hauptwerkzeug |
| Blender MCP | eigene Modelle, Animationen | gratis | blender.org | eigene Werke | führt Skripte in Blender aus | Online-Erzeuger darin können Credits kosten: aus lassen | ja |
| Figma MCP | Oberflächen-Entwürfe | Grundstufe gratis | figma.com | eigene Werke | dein Figma-Konto | gering | nur bei Bedarf |
| Canva | Schrift auf Vorschaubildern | Grundstufe gratis | canva.com | Elemente einzeln prüfen | dein Canva-Konto | Lizenzfalle bei Elementen | nur bei Bedarf |
| Claude in Chrome | nur lesen/recherchieren | im Abo | - | - | dein echtes Chrome | handelt mit deinen Anmeldungen | nur für Forschung |

## Von außen, nichts davon installiert

| Name | Wofür | Preis | Quelle | Lizenz für Spiele | Zugriff | Risiko | Empfehlung |
|---|---|---|---|---|---|---|---|
| Epidemic Sound im Creator Store | Musik | laut Berichten gratis, nicht offiziell bestätigt | [Bericht](https://gamesbeat.com/roblox-teams-up-with-epidemic-sound-to-bring-licensed-music-to-games-and-gameplay-clips/) | nur innerhalb von Roblox | keiner extra | Werbeclips nicht abgedeckt | ja, für Paket F |
| Roblox Creator Store Audio (APM) | Klänge, Musik | gratis | [Doku](https://create.roblox.com/docs/audio/assets) | innerhalb von Roblox | keiner extra | jeden Titel prüfen | ja |
| Kenney | Klänge, Partikel, Symbole | gratis | [kenney.nl](https://kenney.nl/support) | CC0 (früher geprüft) | Download | gering | ja, mit Rückfrage |
| ElevenLabs / Mirelo | Klänge per KI | Konto, teils bezahlt | Anbieterseiten | je nach Tarif, nicht geprüft | Konto | Kosten | nein |
| Fremde Effekt-/Animations-Plugins (VFX Studio, VFX Loom, Sine VFX, IK) | Effekte | teils gratis | Creator Store | unklar | Studio mit Skript-Rechten | versteckter Code | nein |
| Fremde Claude-Skills aus Videos | Abläufe | meist Discord | - | unklar | alles, was Claude darf | fremde Anweisungen | nein, eigene schreiben |
| UI-Bildsammlungen aus Videos | Knöpfe, Symbole | - | - | unklar | Download | Rechte | nein |

## Eigene Projekt-Skills und Prüf-Skripte (Vorschlag, noch nicht angelegt)

| Name | Was es tut | Ändert es etwas? |
|---|---|---|
| Skill `bild-abnahme` | 8 feste Kameras fotografieren, neben das Vorschaubild legen, Kritiker fragen | nur Bilder unter `docs/` |
| Skill `handy-pruefung` | 3 Handy-Größen im Simulator, Knöpfe messen (≥48 px, Überlappungen) | nur Bericht |
| Skript `leistung_messen.luau` | Bilder pro Sekunde, Teile, Dreiecke, Lichter im laufenden Spiel | nur Bericht |
| Skill `modell-pipeline` | Blender-Skript → Export → Upload-Frage → Einbau | Upload nur nach deinem Ja |
| Agent "Kritiker" | vergleicht Bilder mit dem Vorschaubild, nennt das Hässlichste | nein |
| Agent "Kind, ein Monat" | liest Regeln und Spielwerte, sucht Langeweile und Sackgassen | nein |
