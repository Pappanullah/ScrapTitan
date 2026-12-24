# Pruefbericht Boss_CoreSovereign (Fassung v1, 2026-12-24)

Automatischer Teil (`annehmen.py`, Stufe C). Urteil mit Auge (Stufe D) und Studio (Stufe B) folgt unten, wenn gemacht.

| Messung | Wert |
|---|---|
| Dreiecke | 4994 von 5000 |
| Teile | 78 |
| Namen eindeutig | True |
| generische Namen | ['head_or_core'] |
| Clips | 17, fehlen keine |
| extras | 78 von 78 |
| Glow-Teile | 15 (falsche Hex: keine) |
| COLOR_0 | 78 von 78 |
| Blick | -Z |
| Box gegen Ziel | [8.92, 14.0, 5.11] gegen [12.0, 14.0, 12.0], Abweichung Prozent [-25.7, 0.0, -57.4] |
| tiefster Punkt Y | 0.0 |
| Dateilaenge | stimmt |
| HTML-Seite mitgeliefert | nein |
| **Urteil Skript** | **ROT** |

## Fix-Nachrichten (je eine in Claude Design in DEMSELBEN Chat senden)

1. `Rename "head_or_core" to "<meaningful_snake_case_name>", change nothing else.`
2. `Scale the whole model so the bounding box is [12.0, 14.0, 12.0] (W x H x D) within 2 percent, change nothing else.`

## Urteil mit Auge
noch nicht gemacht (Teil 2).

Nachtrag von Hand (24.12.2026): Die HTML-Seite liegt unter `seiten/Boss_CoreSovereign_v1.html` und im Design-Artefakt https://claude.ai/code/artifact/647938c2-d883-4440-a33e-cb8dc9cb9030. Selbsttest in der Seite 23 von 23 gruen. Beide ROT-Zeilen sind gewollt: `head_or_core` ist im Auftrag vorgegeben, die Box folgt der Vorlage (wie bei den anderen Bossen). Quelle: `engine_sovereign/` (`python splice.py; node export.js <ordner>; node build.js <bild1> <bild2> page.html`). Noch nicht in Studio.


## Dreiecke je Teil (gesamt 4994 von 5000)

body 164, orb_1 60, orb_2 60, orb_3 60, orb_4 60, chest_trim 58, chest_gear 192, waist 56, belt 80, pelvis 56, neck 28, collar 62, head_or_core 136, pauldron_L/R 92+92, arm_L/R 56+56, rope_L/R 216+216, cape 88, back_gear 160, leg_L/R 36+36, orb_ring_1 50, orb_ring_2 50, orb_ring_3 50, orb_ring_4 50, weak_core_1 32, belt_trim 16, jaw_guard 96, mouth 36, cheeks 40, eye_L/R 36+36, eye_lid_L/R 12+12, brow_L/R 24+24, ear_gear_L/R 84+84, pipe_L/R 44+44, crown 250, pauldron_rim_L/R 74+74, pauldron_gear_L/R 64+64, shoulder_light_L/R 28+28, elbow_light_L/R 28+28, forearm_L/R 32+32, rope_tips_L/R 56+56, weak_core_2 28, knee_L/R 64+64, shin_L/R 44+44, eye_pupil_L/R 28+28, pipe_rim_L/R 28+28, crown_gears 192, weak_core_3 28, cuff_L/R 76+76, hand_L/R 108+108, knee_light_L/R 36+36, foot_L/R 56+56, eye_glint_L/R 12+12, foot_trim_L/R 44+44
