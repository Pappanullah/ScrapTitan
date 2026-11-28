--!strict

export type DockSkinDef = {
	id: string,
	name: string,
	cost: number,
	platformColor: Color3,
	craneColor: Color3,
	accentColor: Color3,
}

local DockSkinConfig = {}

DockSkinConfig.LIST = table.freeze({
	table.freeze({
		id = "IndustrialDefault",
		name = "Industrial Standard",
		cost = 0,
		platformColor = Color3.fromRGB(78, 84, 94),
		craneColor = Color3.fromRGB(212, 155, 75),
		accentColor = Color3.fromRGB(90, 160, 255),
	}),
	table.freeze({
		id = "CyberCyan",
		name = "Cyber Cyan",
		cost = 1500,
		platformColor = Color3.fromRGB(24, 42, 58),
		craneColor = Color3.fromRGB(0, 210, 255),
		accentColor = Color3.fromRGB(0, 240, 255),
	}),
	table.freeze({
		id = "MoltenGold",
		name = "Molten Gold",
		cost = 4000,
		platformColor = Color3.fromRGB(48, 38, 22),
		craneColor = Color3.fromRGB(255, 195, 50),
		accentColor = Color3.fromRGB(255, 215, 70),
	}),
	table.freeze({
		id = "RadioactiveToxic",
		name = "Radioactive Toxic",
		cost = 7500,
		platformColor = Color3.fromRGB(26, 46, 30),
		craneColor = Color3.fromRGB(85, 255, 110),
		accentColor = Color3.fromRGB(110, 255, 130),
	}),
	table.freeze({
		id = "AbyssalVoid",
		name = "Abyssal Void",
		cost = 15000,
		platformColor = Color3.fromRGB(28, 20, 44),
		craneColor = Color3.fromRGB(185, 70, 255),
		accentColor = Color3.fromRGB(205, 85, 255),
	}),
}) :: { DockSkinDef }

local _byId: { [string]: DockSkinDef } = {}
for _, def in ipairs(DockSkinConfig.LIST) do
	_byId[def.id] = def
end

function DockSkinConfig.get(id: string): DockSkinDef?
	return _byId[id]
end

return DockSkinConfig
