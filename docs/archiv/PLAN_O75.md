# Plan Overhaul 75

Branch `overhaul-75`. Jede Stufe: spielbar, Gate grün, committet, gepusht.

## Mängelliste (Stand 2026-12-12, Studio 1599×571)
| # | Mangel | Schwere | Stufe |
|---|---|---|---|
| 1 | Oben rechts überlappen Flash-Deal, Event-Banner und Drohnen-Knopf | Blocker | 2 |
| 2 | Oben Mitte 5 gestapelte Leisten, rund ein Drittel der Höhe | Major | 2 |
| 3 | Links 8 Knöpfe, Geldkarte und Arena-Pille | Major | 2 |
| 4 | Sechs Tastaturhinweise in Kleinschrift am unteren Rand | Major | 2 |
| 5 | Verbotene Glyphe in Server-Strings | behoben | 0 |
| 6 | Alles dunkelgrau und flach, kaum Farbflächen | Major | 2 |
| 7 | Katapult: Zielwechsel kaum möglich, Pad startet nach 0,6 s | Major | 4 |
| 8 | 3D-Welt, Geometrie, Schweben/Überlappen | **ungeprüft**: Viewport wurde nicht gerendert | 1/3 |

## Stufen
| Stufe | Inhalt | Hauptdateien | Messkriterium | Risiko | Rollback |
|---|---|---|---|---|---|
| 0 | O74 abschließen | erledigt | Gate 0, 36 Smoke-Flags | | |
| 1 | Licht, Himmel, Farbkorrektur, Zonenpalette | `LightingController`, `WorldBuilderService` | Vorher/Nachher je Zone | Mobile-Leistung | Commit zurücknehmen |
| 2 | UI neu: Tokens, Komponenten, HUD-Warteschlange, Shop, Popups | `UiTheme`, `MainHud` und Module | 0 Overlap auf 5 Viewports, Kontrast ≥ 4,5 | 200-Register-Limit | je Komponente ein Commit |
| 3 | Welt-Art und Geometrie-Fix | `WorldBuilderService` | Raycast-Bericht: 0 Schwebende | Kollision, Pfade | je Zone ein Commit |
| 4 | Katapult, Cannon, Drohne, Titan (Blender) | `assets/`, Services | Polygonbudget, Pivot, Animation | Upload, Rig | alte Assets bleiben |
| 5 | Juice: VFX-Schichten, Kamera, Audio, Boss | `CombatVfxController` (IIFE) | Pools ≤ 24, Frametime | Register-Limit | Flags |
| 6 | Thumbnails, Icon, Pass-Icons | Blender, Figma | 256×144-Test, 5 Varianten | Upload | entfällt |
| 7 | Hooks: Funnel Time-To-First-Cut, Feel je Waffe | Services | Analytics-Events | Scope | Flags |
| 8 | Perf, Phone, 3G, Exploits, 2 Spieler, rc2 | Tests, Docs | Acceptance-Doku | braucht Nutzer | |

Reihenfolge-Änderung gegenüber dem Prompt: Stufe 2 (UI) kommt **vor** Stufe 1, weil die UI-Mängel belegt sind, die Welt aber noch nicht geprüft werden konnte.

## Risiko-Matrix
| Risiko | Wahrscheinlichkeit | Wirkung | Gegenmaßnahme |
|---|---|---|---|
| Rojo-Plugin nicht verbunden, Studio testet alten Stand | eingetreten | hoch | vor jedem Live-Check Quelltext in Studio vergleichen |
| Viewport nicht gerendert | eingetreten | hoch | Studio-Fenster sichtbar lassen |
| UI-Umbau sprengt Register-Limit | mittel | hoch | Module statt Locals |
| Eigene Icons/Meshes brauchen Upload | sicher | mittel | gesammelt freigeben lassen |
| Stil kippt in Klon | mittel | mittel | Bible-Verbotsliste, eigene Motive |
| Mobile bricht durch Licht/VFX | mittel | hoch | Low-GFX-Pfad, Messung |

## Braucht den Nutzer
1. Studio-Fenster sichtbar (nicht minimiert), Rojo-Plugin "Connect".
2. Für BuiltByBit: Chrome-Erweiterung verbinden.
3. Upload-Freigaben, Product-IDs, Hör- und Gerätetests.
