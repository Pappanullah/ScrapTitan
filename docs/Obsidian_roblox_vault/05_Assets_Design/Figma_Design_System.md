---
tags: [asset, figma, design]
layer: design
status: active
figma_file: JuubDfACDqANXvU8ZThQgF
---

# Figma Design System

> **Figma File Key:** `JuubDfACDqANXvU8ZThQgF` | **Code Theme:** [[UiTheme]] | **Dashboard:** [[00_Dashboard]]

## Design Tokens (`UiTheme.COLORS`)

| Token | RGB | Role |
| :--- | :--- | :--- |
| `BG_DARK` | `rgb(16, 19, 25)` | Deep industrial obsidian backdrop |
| `BG_PANEL` | `rgb(24, 29, 38)` | Primary modal and HUD panel surface |
| `BG_CARD` | `rgb(34, 40, 52)` | Interactive item cards & stat tiles |
| `OCHRE` | `rgb(235, 170, 58)` | Industrial gold accent (Cash, Forge, Warnings) |
| `CYAN` | `rgb(0, 228, 255)` | Plasma cutter, holograms & active states |
| `RED` | `rgb(245, 68, 78)` | Core alarm, overload danger & sabotage |
| `GREEN` | `rgb(85, 235, 130)` | Ready states, shields & completed contracts |
| `PURPLE` | `rgb(195, 75, 255)` | Mythic/Abyssal cores, relics & mutators |
| `TEXT_MAIN` | `rgb(242, 245, 250)` | High-contrast primary typography |
| `TEXT_DIM` | `rgb(168, 178, 195)` | Secondary labels & metadata |

## Figma Frames (`01` .. `10`) -> Luau UI Mapping

| Frame | Name | Primary Luau Module(s) | Key Remotes |
| :--- | :--- | :--- | :--- |
| **01** | Core HUD & Topbar | [[MainHud]], [[ActionFeedHud]], [[ComboBannerHud]] | [[StateSync]], [[TitanStateSync]], [[ActionFeed]] |
| **02** | Tactical Radar & Minimap | [[MinimapHud]] | [[CoreAlarmState]], [[WorldEventState]] |
| **03** | Upgrade Forge & Shop | [[ShopModal]] | [[BuyUpgrade]], [[BuyGadget]], [[BuyDockDefense]] |
| **04** | Crate Roulette & Pity | [[CrateRouletteModal]] | [[RequestSpin]], [[SpinResult]] |
| **05** | 3-Path Skill Tree & Rebirth | [[SkillTreeModal]] | [[UnlockSkill]], [[RespecSkills]], [[RequestRebirth]] |
| **06** | Quests, Codes & Weekly Contracts | [[QuestAndCodesModal]] | [[ClaimQuest]], [[RedeemCode]], [[ContractSync]], [[ClaimContract]] |
| **07** | Scrap Pass (30 Tiers) | [[SeasonPassModal]] | [[ClaimPassTier]] |
| **08** | Relics, Titles & Dock Skins | [[CustomizationModal]] | [[CraftRelic]], [[EquipRelic]], [[EquipTitle]], [[BuyOrEquipDockSkin]] |
| **09** | Trading, Index & Daily Streak | [[TradeModal]], [[IndexModal]], [[DailyRewardModal]] | [[TradeAction]], [[TradeUpdate]], [[ClaimDailyReward]] |
| **10** | Settings, Audio & Graphics | [[SettingsModal]], [[UiTheme]] | [[PlayEmote]], [[WeatherState]] |

## Related Design Notes

- [[Blender_Assets_Overview]] — 3D PBR Blender pipeline
- [[06_Overhaul_Log]] — Visual & UI evolution across Overhauls 18–25

