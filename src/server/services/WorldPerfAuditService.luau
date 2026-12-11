--!strict

-- Overhaul 72 Pillar 6: Top-N Heavy-Model Deko-Audit.
-- Einmaliger Pass (nie in Heartbeat/RenderStepped). Nur Namenspraefix-Whitelist; interaktive/
-- kollisionskritische Teile (Prompts, Click, Break-Groups, Wracks, begehbare Parts) bleiben unveraendert.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))

local WorldPerfAuditService = {}

type Candidate = {
	model: Model,
	partCount: number,
}

local function _matchesDecoPrefix(name: string): boolean
	for _, prefix in ipairs(Overhaul72Config.AUDIT_DECO_PREFIXES) do
		if string.sub(name, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

local function _isInteractive(part: BasePart): boolean
	if part:GetAttribute("IsBreakGroup") == true or part:GetAttribute("IsZoneWreck") == true then
		return true
	end
	for _, child in ipairs(part:GetChildren()) do
		if child:IsA("ProximityPrompt") or child:IsA("ClickDetector") then
			return true
		end
	end
	return false
end

-- Liefert (auditierte Modelle, Parts mit CastShadow=false)
function WorldPerfAuditService.run(): (number, number)
	local candidates: { Candidate } = {}
	for _, inst in ipairs(Workspace:GetDescendants()) do
		if inst:IsA("Model") and _matchesDecoPrefix(inst.Name) then
			local count = 0
			for _, d in ipairs(inst:GetDescendants()) do
				if d:IsA("BasePart") then
					count += 1
				end
			end
			if count > 0 then
				table.insert(candidates, { model = inst, partCount = count })
			end
		end
	end
	table.sort(candidates, function(a: Candidate, b: Candidate): boolean
		return a.partCount > b.partCount
	end)

	local modelCount = 0
	local shadowOff = 0
	local limit = math.min(Overhaul72Config.AUDIT_TOP_N, #candidates)
	for i = 1, limit do
		local model = candidates[i].model
		modelCount += 1
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and not _isInteractive(d) then
				if d.CastShadow then
					d.CastShadow = false
					shadowOff += 1
				end
				-- Kollisionskosten nur dort senken, wo nichts kollidiert (kein Gameplay-/Optik-Effekt)
				if d:IsA("MeshPart") and not d.CanCollide then
					d.CollisionFidelity = Enum.CollisionFidelity.Box
				end
			end
		end
	end

	Workspace:SetAttribute("PerfAuditModels", modelCount)
	Workspace:SetAttribute("PerfAuditShadowOff", shadowOff)
	return modelCount, shadowOff
end

function WorldPerfAuditService.init(): ()
	-- Welt/FBX-Hydration abwarten, dann einmalig auditieren
	task.delay(6, function()
		WorldPerfAuditService.run()
	end)
end

return WorldPerfAuditService
