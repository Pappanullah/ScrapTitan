# Pruefbericht Boss_MagmaSmith (Fassung v1, 2026-12-24)

Automatischer Teil (`annehmen.py`, Stufe C). Urteil mit Auge (Stufe D) und Studio (Stufe B) folgt unten, wenn gemacht.

| Messung | Wert |
|---|---|
| Dreiecke | 4994 von 5000 |
| Teile | 75 |
| Namen eindeutig | True |
| generische Namen | ['head_or_core'] |
| Clips | 17, fehlen keine |
| extras | 75 von 75 |
| Glow-Teile | 19 (falsche Hex: keine) |
| COLOR_0 | 75 von 75 |
| Blick | -Z |
| Box gegen Ziel | [12.0, 14.0, 5.8] gegen [12.0, 14.0, 12.0], Abweichung Prozent [0.0, 0.0, -51.7] |
| tiefster Punkt Y | -0.0 |
| Dateilaenge | stimmt |
| HTML-Seite mitgeliefert | nein |
| **Urteil Skript** | **ROT** |

## Fix-Nachrichten (je eine in Claude Design in DEMSELBEN Chat senden)

1. `Rename "head_or_core" to "<meaningful_snake_case_name>", change nothing else.`
2. `Scale the whole model so the bounding box is [12.0, 14.0, 12.0] (W x H x D) within 2 percent, change nothing else.`

## Urteil mit Auge
noch nicht gemacht (Teil 2).

## Urteil mit Auge (Stufe D, Claude Code, 24.12.2026)

In Blender (Workbench) und in der HTML-Seite angesehen: Form und Farben nah an der Vorlage. Rot nur wegen Tiefe 5,8 statt 12 (Vorlage, wie beim GoldColossus) und Pflichtname head_or_core. Nicht in Studio, nicht am Handy, Ton nicht angehoert.

## Dreiecke je Teil

body 228, body_joints 76, cracks_body 168, apron_top 20, apron_skirt 20, apron_rivets 32, apron_straps 48, belt 52, belt_buckle 44, anvil 140, chest_gear 112, weak_core_1 28, head_or_core 152, jaw 156, mouth_inner 12, teeth 12, eye_L 36, eye_pupil_L 28, brow_L 44, eye_R 36, eye_pupil_R 28, brow_R 44, helmet 104, helmet_band 116, helmet_pipe 54, furnace_box 44, weak_core_3 44, furnace_door 44, chimney 36, chimney_rings 84, chimney_fire 16, back_gear 128, weak_core_2 36, back_gear_small 80, shoulder_L 108, shoulder_rim_L 92, shoulder_gear_L 96, shoulder_light_L 28, cracks_shoulder_L 36, arm_L 44, elbow_L 48, forearm_L 92, forearm_bands_L 88, cracks_forearm_L 36, hose_L 66, shoulder_R 108, shoulder_rim_R 92, shoulder_gear_R 96, shoulder_light_R 28, cracks_shoulder_R 36, arm_R 44, elbow_R 48, forearm_R 92, forearm_bands_R 88, cracks_forearm_R 36, hose_R 66, hand_L 256, hammer_neck 36, hammer_head 44, hammer_bands 52, cracks_hammer 108, leg_L 44, knee_L 28, leg_light_L 28, shin_L 92, cracks_shin_L 36, foot_L 92, foot_band_L 44, leg_R 44, knee_R 28, leg_light_R 28, shin_R 92, cracks_shin_R 36, foot_R 92, foot_band_R 44

## Im Spiel (B, nur PC, 24.12.2026)

Asset 108790054999198, Vorlage BB_Boss_MagmaSmith (75 Teile, 19 Glow, MeshScale 1.6, 19,2 x 22,4 x 9,3 Studs). Boss erscheint, steht auf dem Boden, schaut zum Spieler. cracks_body und cracks_hammer leuchten nicht (ArtDirectionService, MAX_NEON_EDGE). Keine Animationen, Phase 2 und 3 nicht angesehen.
