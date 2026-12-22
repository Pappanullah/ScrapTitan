---
name: modell-pipeline
description: Neue 3D-Modelle fuer SCRAP TITAN bauen (Titan, Boss, Gegner, Begleiter) nach dem TikTok-Ablauf von Demonic_Moons_02: Referenzbogen, 3D-Erzeugung, auf 5000 Dreiecke verkleinern, spiegeln, rigg en, Animation, Einbau. Immer benutzen, wenn ein neues Modell entsteht.
---

# Modell-Pipeline (nach dem Video "How I made this studded gorilla using Claude")

Quelle: https://vm.tiktok.com/ZN8VGs4em/ (Demonic_Moons_02). Gilt fuer JEDES neue 3D-Modell. Der Nutzer hat 100 Credits fuer die Erzeugung freigegeben (Stand 22.12.2026); nie mehr Credits ausgeben als noetig, je Modell hoechstens eine Erzeugung und ein Rigg.

## Ablauf (jeder Schritt mit Beleg: Bild oder Zahl)
1. **Referenzbogen schreiben.** Ein Prompt fuer EIN legendaeres Low-Poly-Wesen, mehrere Ansichten (vorn, Seite, hinten, schraeg), neutraler Hintergrund. Aufbau: `CREATURE:` (Grundform), `CROWN/HEAD:` (Kopf, Krone), `DETAILS:` (Zahnraeder, Nieten, Schmuck). Hell, bunt, spielzeughaft, dicke Formen, kein Text.
2. **Bild erzeugen** (`generate_image` im Blender-MCP, braucht "Images (Nano Banana)" in der Blender-Seitenleiste; oder der Nutzer zeichnet den Bogen in Gemini/ChatGPT und gibt den Dateipfad). Datei in `docs/neubau-360/modelle/<name>/referenz.png`.
3. **3D erzeugen** (`generate_3d(image=Pfad)`; Meshy mit `pose_mode="a-pose"` wenn spaeter geriggt wird). Ergebnis ist viel zu schwer (Beispiel Video: 1,6 Millionen Dreiecke).
4. **Verkleinern auf hoechstens 5000 Dreiecke** (Decimate-Modifier in Blender, danach pruefen; Normalen, Farben/Textur behalten). Zahl vor und nach notieren.
5. **Spiegeln fuer Symmetrie** (Mirror-Modifier an der Mittelachse, Mittelnaht verschweissen), dann anwenden.
6. **Riggen** (`rig_model`; Biped oder Quadruped; Kraken/Mehrbeiner: Rigg selbst in Blender). Einmal pro Modell.
7. **Animation**: Leerlauf (atmen), Angriff mit Auftakt, Treffer, Tod. Jede Animation als eigene Aktion in Blender.
8. **Ausgabe**: FBX nach `assets/fbx/<name>.fbx` (Skala Studs beachten), dann nach den Projektregeln `tools/sync_fbx_assets.ps1` (nicht von Hand ausserhalb der Regeln). **Hochladen macht nur der Nutzer** (Liste "VOR DEM HOCHLADEN"), erst nach "Upload jetzt".
9. **Einbau und Pruefung im Spiel**: Foto am Handy-Format und PC, Dreiecke und Bildrate messen, Mangelliste, Gate, Commit.

## Regeln
- Nichts Kostenpflichtiges ohne dass der Nutzer es freigegeben hat (hier: bis 100 Credits).
- Keine fremden Modelle kopieren; Kenney (CC0) und eigene Arbeit erlaubt.
- Dreiecks-Obergrenze 5000 je Modell, Titan-Haupt 8000 nur mit Begruendung.
- Referenzbilder und Zwischenstaende in `docs/neubau-360/modelle/<name>/` ablegen.

## Erfahrung Probelauf Titan-Krake (22.12.2026)
- Meshy ueber den Remote-MCP-Server (`claude mcp add --transport http meshy https://mcp.meshy.ai/mcp`, Anmeldung im Browser, kein Schluessel). Preise: Bild 4, 3D (smart topology + meshy-n1) 20, Rigg-Pruefung 1, Rigg 5, je Animation 3.
- Meshy macht schon ca. 8000 Dreiecke (smart topology, Dreiecke) und die Vorschau ist stark besser als unsere Bloecke.
- **Gratis-Tarif: kein Datei-Download** ("Please upgrade plan"). Ohne bezahlten Tarif bleibt es bei Vorschaubildern. Nicht umgehen.
- Einzelansicht in A-/T-Pose statt Mehrfach-Bogen als Eingabebild verwenden (Meshy nimmt ein Bild).
