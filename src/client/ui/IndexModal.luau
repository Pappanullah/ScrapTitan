--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))
local IndexWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("IndexWindow"))

local IndexModal = {}

type IndexEntry = {
	key: string,
	name: string,
	category: string,
	color: Color3,
	kind: string,
}

local ENTRIES: { IndexEntry } = {
	{
		key = "Mut_Normal",
		name = "Normal · 1× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Normal.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Verrostet",
		name = "Rost · 1,2× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Verrostet.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Ueberladen",
		name = "Strom · 1,8× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Ueberladen.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Radioaktiv",
		name = "Gift · 2,5× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Radioaktiv.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Abyssal",
		name = "Tiefsee · 4× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Abyssal.color,
		kind = "Core",
	},
	{
		key = "TitanCore_MK1_RostKrake",
		name = "MK-I Krake Kern",
		category = "Kern",
		color = Color3.fromRGB(212, 155, 75),
		kind = "Core",
	},
	{
		key = "TitanCore_MK2_UhrwerkEngel",
		name = "MK-II Engel Kern",
		category = "Kern",
		color = Color3.fromRGB(70, 165, 255),
		kind = "Core",
	},
	{
		key = "TitanCore_MK3_AbyssalColossus",
		name = "MK-III Abyssal Kern",
		category = "Kern",
		color = Color3.fromRGB(92, 214, 64),
		kind = "Core",
	},
	{
		key = "TitanCore_MK4_AbyssalJuggernaut",
		name = "MK-IV ABYSSAL JUGGERNAUT",
		category = "◆ TIER IV",
		color = UiTheme.COLORS.ACCENT_MAGENTA,
		kind = "Core",
	},
	{
		key = "TitanCore_MK5_SolarBehemoth",
		name = "MK-V SOLAR BEHEMOTH",
		category = "★ TIER V",
		color = UiTheme.COLORS.ACCENT_GOLD,
		kind = "Core",
	},
	{
		key = "LegArmor_L",
		name = "Beinpanzerung",
		category = "Schrott",
		color = Color3.fromRGB(140, 145, 152),
		kind = "Scrap",
	},
	{
		key = "KneeCoil_L",
		name = "Knie-Spule",
		category = "Schrott",
		color = Color3.fromRGB(205, 130, 60),
		kind = "Scrap",
	},
	{
		key = "FuelTank_BL",
		name = "Treibstofftank",
		category = "Schrott",
		color = Color3.fromRGB(185, 85, 55),
		kind = "Scrap",
	},
	{
		key = "ShoulderPod_L",
		name = "Schulter-Reaktor",
		category = "Schrott",
		color = Color3.fromRGB(215, 160, 50),
		kind = "Scrap",
	},
	{
		key = "VentModule_T",
		name = "Kühler-Modul",
		category = "Schrott",
		color = Color3.fromRGB(95, 145, 175),
		kind = "Scrap",
	},
	{
		key = "GoldWing_L",
		name = "Goldene Schwinge",
		category = "MK-II",
		color = Color3.fromRGB(70, 165, 255),
		kind = "Scrap",
	},
	{
		key = "AbyssalDrum_L",
		name = "Reaktor-Trommel",
		category = "MK-III",
		color = Color3.fromRGB(100, 255, 95),
		kind = "Scrap",
	},
	{
		key = "Fused_Abyssal",
		name = "Fusions-Abyssal-Kern",
		category = "Craft",
		color = Color3.fromRGB(195, 50, 255),
		kind = "Core",
	},
}

-- Die Teile der Rost-Krake (erster Titan jedes Spielers) stehen vorn bei den Schrott-Teilen
do
	local at = #ENTRIES + 1
	for index, entry in ENTRIES do
		if entry.key == "LegArmor_L" then
			at = index
			break
		end
	end
	for offset, group in TitanConfig.TITAN_CLASSES.MK1_RostKrake.breakGroups do
		table.insert(ENTRIES, at + offset - 1, {
			key = group.id,
			name = group.name,
			category = "Schrott",
			color = group.color,
			kind = "Scrap",
		})
	end
end

function IndexModal.create(parent: Instance)
	return IndexWindow.create(parent, ENTRIES) :: any
end

return IndexModal
