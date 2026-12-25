# PAKET 09: Zerlegung eines Mockups in Einzelteile

**Ziel:** Gemini zerlegt ein Mockup aus Paket 08 (oder ein Bild aus Paket 01 bis 07) in einzeln speicherbare Teile plus eine Liste, damit ich daraus Atlanten baue.
**Erwartete Dateien:** je Mockup ein Ordner `studs_zerlegung_<mockup>/` mit PNG-Teilen und eine Datei `studs_zerlegung_<mockup>.json`
**Referenzbilder zum Hochladen:** das Mockup selbst (eine Datei aus `docs\ui-neubau\studs\eingang\`, die Gemini in Paket 08 erzeugt hat; NIE Bilder aus `001_studs-ui-pack-2`)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne gemini.google.com, "Neuer Chat".
2. Klicke auf das Plus-Zeichen, "Dateien hochladen", waehle ein Mockup aus `docs\ui-neubau\studs\eingang\` (zum Beispiel `studs_mockup_hud_a.png`).
3. Kopiere den Prompt unten, fuege ihn ein, Enter.
4. Speichere die Bilder, die Gemini liefert, in `docs\ui-neubau\studs\eingang\studs_zerlegung_<mockup>\` (Ordner neu anlegen, zum Beispiel `studs_zerlegung_hud`) und den Text der Liste als Datei `studs_zerlegung_hud.json` (rechts kopieren, in Editor einfuegen, speichern).
5. Schreib mir "Paket 09 ist da".

## PROMPT
```
I attach a UI mockup that I created myself with you. Split it into separate parts for use as game assets. Output: (A) each distinct UI element as its own PNG image on a pure magenta #FF00FF background, tightly cropped, in full resolution, named studs_<area>_<element>_<state>.png (for example studs_hud_button_round_normal.png); put repeated identical elements (for example the four square buttons of a column) only ONCE. (B) A JSON list, one object per element: {"file": "...", "x": ..., "y": ..., "width": ..., "height": ..., "role": "button|bar_trough|bar_fill|plate|socket|medallion|window_frame|title_band|tab|pill", "state": "normal|pressed|locked|done|active", "nine_slice": {"left": ..., "top": ..., "right": ..., "bottom": ...} or null, "uncertain": true or false, "note": "..."}. Mark every number you are not sure about with "uncertain": true and say why in "note". Do not invent elements that are not in the image. Do not add any text, letters or numbers to the images.
```

## Annahme-Checkliste (ich messe, Beweisstufe C)
- Jede Teil-PNG hat magenta Hintergrund (98 Prozent) und kein Text.
- JSON ist gueltig, Zahlen liegen im Bild (x plus Breite hoechstens Bildbreite).
- Stichprobe: Teile sitzen an den genannten Koordinaten im Original (Pixel-Vergleich hoechstens 10 Prozent Abweichung); alle als "uncertain" markierten pruefe ich einzeln.
- Doppelte Elemente nur einmal.

## Wenn es misslingt
> Fix: the JSON is not valid or the numbers are outside the image. Output only the JSON again, valid, with all numbers in pixels of the attached image. Re-export the parts that contain text or letters without them.
