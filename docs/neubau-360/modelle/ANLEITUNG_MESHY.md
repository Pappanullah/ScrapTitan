# Meshy und Bild-Schluessel einschalten (fuer Dich, 5 Klicks)

Was Du in Blender siehst: Seitenleiste, Reiter **MCP for Blender**, Bereich **AI Model Generation** mit vier Kaestchen (Hyper3D Rodin, Tencent Hunyuan 3D, Tripo, Meshy). Alle vier sind aus. Das ist der Grund, warum ich noch nichts erzeugen konnte.

## Weg 1: Meshy mit Schluessel (die Credits liegen bei Meshy)
1. Im Browser auf **meshy.ai** einloggen. Oben rechts auf Dein Bild, dann **Settings**, dann **API**.
2. **Create API Key** druecken, Schluessel kopieren (Strg+C). Nicht in den Chat schreiben.
3. In Blender: Taste **N**, Reiter **MCP for Blender**, Kaestchen **Meshy** anhaken.
4. Das Feld **API Key** darunter anklicken und mit **Strg+V** einfuegen.
5. Dein Zeichen, dass es klappt: unter Meshy steht kein roter Hinweis mehr. Dann schreib mir "Blender ist an".

Hinweis: Meshy verlangt fuer API-Schluessel oft einen bezahlten Meshy-Tarif. Wenn Deine 100 Credits aus dem Meshy-Konto kommen, aber der Schluessel gesperrt ist, nimm Weg 2.

## Weg 2: Meshy ohne Schluessel (Plugin "meshy-3d-agent", ist bei mir da)
Das Plugin meldet sich per Browser an und braucht keinen Schluessel. Ich starte dann ein kleines Programm (npm-Paket `meshy-cli` Version 0.4.0 von npmjs.com, wenige MB) und gebe Dir einen Link und einen Code: Link oeffnen, einloggen, Code eintippen, "Genehmigen". Danach erzeuge ich Modelle als Dateien und lade sie in Blender. **Dafuer brauche ich Dein Ja zum Herunterladen.**

## Weg 3: "Get Premium" (MCP for Blender Premium)
Ohne Schluessel, aber die Credits sind dort getrennt (nicht uebertragbar von Meshy). Nur nehmen, wenn Deine 100 Credits dort liegen.

## Bild-Schluessel "Images (Nano Banana)" (leeres Feld API Key)
Das ist fal.ai: auf **fal.ai/dashboard/keys** einen Schluessel erzeugen und ins Feld einfuegen. Das kostet separat Geld. **Ohne Schluessel gibt es eine Gratis-Alternative:** ich schreibe die Referenzbogen als Textdatei (`referenz_prompt.txt` je Modell), Du erzeugst das Bild in Gemini und legst es als `referenz.png` in den Ordner des Modells. Das ist genau wie bei Deinen anderen Gemini-Bildern.

## Addon-Update
Das Blender-Addon ist alt (2.7, aktuell 2.11). Mit Deinem Ja aktualisiere ich es; danach in Blender: Bearbeiten, Einstellungen, Add-ons, "MCP for Blender" aus- und einschalten, dann in der Seitenleiste **Start MCP Server**.

## Probelauf Studio-Werkzeug generate_mesh (23.12.2026, kostenlos, Moor-Lauerer)

- Eingabe: Text "cute low-poly toy mud crab ... purple dome shell, magenta eyes, big claws" mit maxTriangles 2500, ein Stueck.
- Ergebnis (gemessen): ein MeshPart, 2492 Flaechen, Textur dran, 4.46 x 4.0 x 4.39 Stud, Erzeugung unter einer Minute, keine Credits.
- Vergleich mit meinem Blender-Modell (1158 Dreiecke, 9 Teile): Studio-Krabbe sieht weicher und "gemalter" aus, hat aber orange statt violette Scheren, Gesicht unter dem Panzer, Augen auf Stielen statt der Leuchtaugen aus dem Bogen. Sie ist ein Stueck: keine Neon-Augen, keine Teilgruppen, Farbe nicht pro Gegner steuerbar, Gesicht folgt nicht dem Bogen. Mein Modell folgt dem Bogen genau und kostet halb so viele Dreiecke.
- Entscheidung: Blender-Eigenbau bleibt der Weg fuer die 36 Gegner; generate_mesh taugt als Ideengeber oder fuer Deko-Props, nicht fuer Gegner mit festem Bogen. Das Probemodell wurde wieder aus dem Place geloescht (nur das Test-Modell im Edit-Place, nichts gespeichert).
