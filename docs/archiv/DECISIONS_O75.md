# Entscheidungsprotokoll Overhaul 75

Stand: 2026-12-12. Freigabe: "Interview abgeschlossen, plane jetzt", Entscheidungen an Claude delegiert.

| # | Entscheidung |
|---|---|
| 1 | Ton: "Bright Scrapyard Neon". Helle, gesättigte Welt bei Tageslicht, Neon-Akzente. Ersetzt die frühere Empfehlung "dunkle Welt" |
| 2 | Anker Titan: Cel-Shading-Mech (helle Panzerung, Olivgrün, rote Schwachpunkte). Anker Welt/Thumbnail: bunte Top-Kacheln. Anker UI: Shop-, Button- und Icon-Referenzbilder |
| 3 | Titan mit Persönlichkeit (Auge/Visier), Maskottchen und Thumbnail-Fokus |
| 4 | Mobile zuerst testen |
| 5 | Stylisiert: flache, gesättigte Farben, Fasen, Konturen. PBR nur noch dezent |
| 6 | Je Zone eine Signaturfarbe und eine Silhouette |
| 7 | Besseres Lighting mit Low-GFX-Fallback, gemessen statt geschätzt |
| 8 | Hero-Assets in Blender selbst modelliert; `generate_3d` nur für Props nach Rückfrage |
| 9 | Reihenfolge: Katapult, Cannon, Drohne, Titan |
| 10 | Eigener Icon-Satz als Vektor mit Style-Spec; Upload nur nach Freigabe |
| 11 | Popups: Scale-Pop, Overlay, ein Primär-CTA, Schließen immer sichtbar |
| 12 | Reduced-Motion bleibt |
| 13 | 5 Thumbnail-Varianten aus echten Blender-Assets, Ziel über 3 % CTR |
| 14 | Clip-Momente: Katapult-Start, Titan-Plattenabriss, Cannon-Schuss |
| 15 | Branch `overhaul-75`, Merge nach `main` erst nach OK des Nutzers |
| 16 | O74 abgeschlossen und gepusht (`581b2d9`) |
| 17 | Cut-Cap 14 bleibt bis zur Worst-Case-Tabelle |
| 18 | Shop bleibt Dev-Preview, keine erfundenen Product-IDs |
| 19 | Audio nur aus lizenzsauberen Quellen; Hörabnahme beim Nutzer |
| 20 | rc2: Gate EXIT 0, Live-Smoke grün, keine rote Zeile, Nutzer-OK |
| 21 | Eigene Exploit-Tests (Tod im Flug, Disconnect, Remote-Spam) |
| Ads | Ohne Budget planen. Kleines Testbudget nur, wenn die organische CTR belegt gut ist, und nur nach Rückfrage |
| Aufräumen | Heruntergeladene Videos und Whisper-Modell werden gelöscht |
