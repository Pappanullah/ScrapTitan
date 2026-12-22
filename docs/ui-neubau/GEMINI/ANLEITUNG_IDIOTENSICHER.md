# Bilder automatisch mit Gemini erzeugen: Anleitung für alle

**Kurz:** Du kopierst nichts mehr von Hand. Ein kleines Programm liest alle 70 (später mehr) Prompt-Pakete, schickt sie an Gemini und legt die fertigen Bilder mit dem richtigen Namen in einen Ordner. Das kostet **kein** Nutzungslimit von Claude, weil es auf Deinem PC läuft.

Claude kann Gemini nicht selbst bedienen (in dieser Sitzung gibt es dafür keine Verbindung und Claude darf keine fremden Konten anlegen oder Schlüssel anfassen). Darum macht das Programm es, und Du gibst ihm einmal Deinen eigenen Schlüssel.

## Was Du brauchst
- Einen Google-Account (Du hast sicher einen, sonst: gmail.com).
- 10 Minuten, einmalig.
- Der PC mit diesem Projekt (hier ist schon alles installiert).

## Schritt 1: Schlüssel holen (einmalig)
1. Öffne im Browser: **aistudio.google.com/apikey**
2. Melde Dich mit Deinem Google-Account an.
3. Klicke **Create API key** (oder "API-Schlüssel erstellen").
4. Es erscheint ein langer Text aus Buchstaben und Zahlen. Das ist Dein **Schlüssel**.
5. Klicke auf das kleine Kopieren-Symbol daneben. Jetzt ist er in der Zwischenablage.

**Wichtig:** Schick den Schlüssel **niemals** in den Chat, an Claude oder an andere. Er ist wie ein Passwort.

## Schritt 2: Schlüssel im PC speichern (einmalig)
1. Öffne den Ordner `C:\Dev\Roblox\ScrapTitan\tools`.
2. Doppelklick auf **gemini_schluessel_speichern.bat**.
3. Ein schwarzes Fenster geht auf. **Rechtsklick** ins Fenster (das fügt den Schlüssel ein), dann **ENTER**.
4. Es steht "Fertig!". Fenster schließen.

## Schritt 3: Testen mit einem einzigen Bild
1. Im selben Ordner: Doppelklick auf **gemini_test.bat**.
2. Warte 30 bis 90 Sekunden. Es muss stehen: `001 OK REF_ART_001_KeyArt_Titanfall.png`.
3. Öffne den Ordner `docs\ui-neubau\04_ergebnisse\roh\musterspiel`. Dort liegt das Bild.
4. Gefällt Dir das Bild grob? Dann weiter. Wenn eine rote Fehlermeldung steht, schreib mir den Text der Meldung (der Schlüssel ist darin schon durch *** ersetzt).

## Schritt 4: Alle Bilder erzeugen lassen
1. Doppelklick auf **gemini_alle.bat**.
2. Das Fenster offen lassen. Es macht ein Bild nach dem anderen, mit Pausen. Fertige Bilder werden beim nächsten Start **übersprungen**, Du kannst es also jederzeit schließen und später wieder starten.
3. Wenn Gemini "Pause" verlangt, wartet das Programm von allein 60 Sekunden.
4. Am Ende steht, wie viele Bilder fertig sind und welche Nummern Fehler hatten.

## Schritt 5: Mir Bescheid geben
Schreib mir einfach **"Bilder sind fertig"**. Ich schaue sie mir an, sortiere sie, benenne nichts um (die Namen stimmen schon) und baue danach nach.

## Wenn etwas nicht klappt (nur Ja/Nein-Fragen)
- **Steht "GEMINI_API_KEY ist nicht gesetzt"?** Schritt 2 noch mal machen, dann das Fenster ganz schließen und neu öffnen.
- **Steht "403" oder "PERMISSION"?** Dein Konto darf Bildmodelle nicht benutzen. Dann auf aistudio.google.com die Abrechnung prüfen (kostenloser Rahmen kann für Bilder fehlen). **Du entscheidest selbst**, ob Du dort etwas bezahlen willst. Ich mache nichts mit Geld.
- **Steht "404" (Modell nicht gefunden)?** Doppelklick auf eine Eingabeaufforderung wäre zu kompliziert: schreib mir "Modell 404", ich ändere den Modellnamen.
- **Bild sieht falsch aus (verzerrte Schrift, falsche Anzahl)?** Das passiert. Im Paket in der .md-Datei steht unter "Oft falsch" ein Nachbesserungs-Satz. Sag mir die Nummer, ich bastle die Nachbesserung und erzeuge das Bild neu.

## Wichtige Ehrlichkeit
- Ich habe das Programm hier **nur trocken getestet**: Es erkennt alle 70 Pakete und deren Dateinamen. Ein echter Aufruf bei Gemini geht erst mit Deinem Schlüssel. Ob Gemini das Modell `gemini-2.5-flash-image` für Dein Konto freigibt, weiß ich nicht.
- Gemini liefert Bilder meist nur in etwa 1024 bis 2048 Pixel Breite, nicht in den 3840 oder 5040, die in den Prompts stehen. Für Referenzbilder reicht das.
- Raster-Blätter (viele kleine Bilder in einem) misslingen oft. Sag mir, welche, ich erzeuge die Einzelteile dann einzeln.
- Kosten: Der kostenlose Rahmen kann begrenzt sein. Ich rechne keine Preise vor, weil ich sie nicht sicher kenne.

## Mehr Etappen später
Neue Etappen (`MUSTERSPIEL_ETAPPE_03.md` usw.) werden automatisch mitgelesen. Du klickst wieder nur auf **gemini_alle.bat**.

## Für Fortgeschrittene (nicht nötig)
```powershell
python -X utf8 tools\gemini_bilder.py --liste
python -X utf8 tools\gemini_bilder.py --von 18 --bis 27
python -X utf8 tools\gemini_bilder.py --nummern 28,18,19
python -X utf8 tools\gemini_bilder.py --modelle
```
