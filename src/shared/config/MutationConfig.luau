--!strict

export type MutationId = "Normal" | "Verrostet" | "Ueberladen" | "Radioaktiv" | "Abyssal"

export type MutationDef = {
	id: MutationId,
	displayName: string,
	prefix: string,
	multiplier: number,
	weight: number,
	color: Color3,
}

local MutationConfig = {}

local _rng = Random.new()

MutationConfig.ORDER = table.freeze({
	"Normal",
	"Verrostet",
	"Ueberladen",
	"Radioaktiv",
	"Abyssal",
}) :: { MutationId }

MutationConfig.DEFINITIONS = table.freeze({
	Normal = table.freeze({
		id = "Normal",
		displayName = "Normal",
		prefix = "",
		multiplier = 1.0,
		weight = 52,
		color = Color3.fromRGB(165, 170, 178),
	}),
	Verrostet = table.freeze({
		id = "Verrostet",
		displayName = "Verrostet",
		prefix = "[VERROSTET] ",
		multiplier = 1.2,
		weight = 25,
		color = Color3.fromRGB(185, 102, 54),
	}),
	Ueberladen = table.freeze({
		id = "Ueberladen",
		displayName = "Überladen",
		prefix = "[ÜBERLADEN] ",
		multiplier = 1.8,
		weight = 13,
		color = Color3.fromRGB(45, 225, 255),
	}),
	Radioaktiv = table.freeze({
		id = "Radioaktiv",
		displayName = "Radioaktiv",
		prefix = "[RADIOAKTIV] ",
		multiplier = 2.5,
		weight = 7,
		color = Color3.fromRGB(100, 255, 70),
	}),
	Abyssal = table.freeze({
		id = "Abyssal",
		displayName = "Abyssal",
		prefix = "[ABYSSAL] ",
		multiplier = 4.0,
		weight = 3,
		color = Color3.fromRGB(195, 50, 255),
	}),
}) :: { [MutationId]: MutationDef }

local TIER_RANK: { [MutationId]: number } = {
	Normal = 1,
	Verrostet = 2,
	Ueberladen = 3,
	Radioaktiv = 4,
	Abyssal = 5,
}

function MutationConfig.get(id: string?): MutationDef
	if id and MutationConfig.DEFINITIONS[id :: MutationId] then
		return MutationConfig.DEFINITIONS[id :: MutationId]
	end
	return MutationConfig.DEFINITIONS.Normal
end

function MutationConfig.roll(luckMultiplier: number, minTier: MutationId?): MutationDef
	local minRank = if minTier then TIER_RANK[minTier] else 1
	local weighted: { { def: MutationDef, w: number } } = {}
	local total = 0

	for _, id in ipairs(MutationConfig.ORDER) do
		local def = MutationConfig.DEFINITIONS[id]
		if TIER_RANK[id] >= minRank then
			local w = if TIER_RANK[id] >= 3 then def.weight * math.max(1, luckMultiplier) else def.weight
			total += w
			table.insert(weighted, { def = def, w = w })
		end
	end

	local r = _rng:NextNumber(0, math.max(0.01, total))
	local acc = 0
	for _, entry in ipairs(weighted) do
		acc += entry.w
		if r <= acc then
			return entry.def
		end
	end

	return MutationConfig.DEFINITIONS.Normal
end

function MutationConfig.applyVisuals(part: BasePart, mutation: MutationDef): ()
	for _, child in ipairs(part:GetChildren()) do
		if child.Name == "MutationFX" then
			child:Destroy()
		end
	end

	if mutation.id == "Normal" then
		return
	end

	part.Color = mutation.color

	if mutation.id == "Verrostet" then
		local dust = Instance.new("ParticleEmitter")
		dust.Name = "MutationFX"
		dust.Color = ColorSequence.new(Color3.fromRGB(185, 95, 45))
		dust.Size = NumberSequence.new(0.3, 0.05)
		dust.Lifetime = NumberRange.new(0.6, 1.1)
		dust.Rate = 8
		dust.Speed = NumberRange.new(0.5, 1.5)
		dust.Parent = part
		return
	end

	if mutation.id == "Ueberladen" then
		part.Material = Enum.Material.Neon
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "MutationFX"
		sparks.Color = ColorSequence.new(Color3.fromRGB(80, 240, 255), Color3.fromRGB(255, 255, 255))
		sparks.LightEmission = 1
		sparks.Size = NumberSequence.new(0.35, 0.05)
		sparks.Lifetime = NumberRange.new(0.25, 0.5)
		sparks.Rate = 22
		sparks.Speed = NumberRange.new(3, 7)
		sparks.Parent = part
	elseif mutation.id == "Radioaktiv" then
		part.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Name = "MutationFX"
		light.Color = Color3.fromRGB(100, 255, 70)
		light.Range = 14
		light.Brightness = 1.8
		light.Parent = part

		local bubbles = Instance.new("ParticleEmitter")
		bubbles.Name = "MutationFX"
		bubbles.Color = ColorSequence.new(Color3.fromRGB(115, 255, 75))
		bubbles.LightEmission = 0.9
		bubbles.Size = NumberSequence.new(0.45, 0.1)
		bubbles.Lifetime = NumberRange.new(0.8, 1.4)
		bubbles.Rate = 18
		bubbles.Speed = NumberRange.new(1.5, 4)
		bubbles.Parent = part
	elseif mutation.id == "Abyssal" then
		part.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Name = "MutationFX"
		light.Color = Color3.fromRGB(195, 50, 255)
		light.Range = 18
		light.Brightness = 2.4
		light.Parent = part

		local aura = Instance.new("ParticleEmitter")
		aura.Name = "MutationFX"
		aura.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(195, 50, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 10, 30)),
		})
		aura.LightEmission = 0.85
		aura.Size = NumberSequence.new(0.7, 0.1)
		aura.Lifetime = NumberRange.new(0.9, 1.6)
		aura.Rate = 28
		aura.Speed = NumberRange.new(1, 3.5)
		aura.Parent = part

		local hl = Instance.new("Highlight")
		hl.Name = "MutationFX"
		hl.FillColor = Color3.fromRGB(170, 35, 255)
		hl.FillTransparency = 0.7
		hl.OutlineColor = Color3.fromRGB(255, 140, 255)
		hl.Parent = part

		-- Subtiler räumlicher Flüster-/Brumm-Effekt
		local hum = Instance.new("Sound")
		hum.Name = "MutationFX"
		hum.SoundId = "rbxasset://sounds/bass.wav"
		hum.Volume = 0.25
		hum.PlaybackSpeed = 0.45
		hum.Looped = true
		hum.RollOffMaxDistance = 32
		hum.Parent = part
		pcall(function()
			hum:Play()
		end)
	end
end

return MutationConfig
