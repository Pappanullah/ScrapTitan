--!strict

export type ToolTierDef = {
	tier: number,
	name: string,
	bodyColor: Color3,
	accentColor: Color3,
	beamColor: Color3,
	barrelLength: number,
	hasSideBlades: boolean,
	hasCryoRings: boolean,
}

local ToolTiers = {}

local TIERS: { ToolTierDef } = table.freeze({
	table.freeze({
		tier = 1,
		name = "Rost-Brenner",
		bodyColor = Color3.fromRGB(196, 90, 50),
		accentColor = Color3.fromRGB(212, 155, 75),
		beamColor = Color3.fromRGB(255, 140, 42),
		barrelLength = 1.4,
		hasSideBlades = false,
		hasCryoRings = false,
	}),
	table.freeze({
		tier = 2,
		name = "Plasma-Cutter",
		bodyColor = Color3.fromRGB(95, 108, 122),
		accentColor = Color3.fromRGB(0, 229, 255),
		beamColor = Color3.fromRGB(0, 229, 255),
		barrelLength = 1.7,
		hasSideBlades = false,
		hasCryoRings = false,
	}),
	table.freeze({
		tier = 3,
		name = "Laser-Lanze",
		bodyColor = Color3.fromRGB(216, 221, 228),
		accentColor = Color3.fromRGB(245, 200, 65),
		beamColor = Color3.fromRGB(255, 224, 69),
		barrelLength = 2.3,
		hasSideBlades = false,
		hasCryoRings = false,
	}),
	table.freeze({
		tier = 4,
		name = "Kryo-Säge",
		bodyColor = Color3.fromRGB(56, 75, 95),
		accentColor = Color3.fromRGB(120, 245, 255),
		beamColor = Color3.fromRGB(120, 245, 255),
		barrelLength = 2.1,
		hasSideBlades = false,
		hasCryoRings = true,
	}),
	table.freeze({
		tier = 5,
		name = "Abyssal-Reaper",
		bodyColor = Color3.fromRGB(31, 34, 41),
		accentColor = Color3.fromRGB(200, 50, 255),
		beamColor = Color3.fromRGB(200, 50, 255),
		barrelLength = 2.5,
		hasSideBlades = true,
		hasCryoRings = true,
	}),
})

function ToolTiers.getForLevel(cutterLevel: number): ToolTierDef
	local idx = math.clamp(math.floor(cutterLevel), 1, #TIERS)
	return TIERS[idx]
end

return ToolTiers
