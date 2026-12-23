---
name: vorher-nachher-foto
description: Vorher/Nachher-Fotos im laufenden Spiel vom gleichen Standpunkt (Kamera-Override per RenderStepped, PC und Handy-Simulation), Dateinamen nach Schema, Ablage docs/neubau-360/fotos. Benutzen bei jedem sichtbaren Paket.
---

# Vorher/Nachher-Foto
- Name: `<thema>_vorher|nachher_<pc|handy>.jpg` in docs/neubau-360/fotos. Vorher-Foto VOR der ersten Aenderung.
- Kamera: pro Aufruf EINE RenderStepped-Verbindung, die CameraType=Scriptable und CFrame.lookAt setzt; Verbindung in `_G.__cam` merken und vor dem naechsten Foto trennen (sonst zeigt sie auf zerstoerte Modelle und das Bild ist schwarz); am Ende CameraType=Custom.
- Ziel halten: GetBoundingBox des Modells. Gegner nicht in Schnittreichweite stellen (Auto-Schnitt zerlegt sie): 30 Studs Abstand.
- Handy: StudioDeviceSimulatorService:SetDeviceAsync("iphone_17_pro") + SetOrientationAsync(LandscapeLeft) VOR Play; am Ende StopSimulationAsync().
- Kopie aus tool-results (`...\tool-results\mcp-Roblox_Studio-blob-*.jpg`) mit cp.
- Foto belegt nur Aussehen. Bewegung nur mit Messwerten (Positionen ueber Zeit) belegen.
