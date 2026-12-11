--!strict

-- Overhaul 72 Pillar 6: Top-N Heavy-Model Deko-Audit.
-- Einmaliger Pass (nie in Heartbeat/RenderStepped). Nur Namenspraefix-Whitelist; interaktive/
-- kollisionskritische Teile (Prompts, Click, Break-Groups, Wracks, begehbare Parts) bleiben unveraendert.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))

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

-- O73: reiner Messpass (keine Mutation). Zaehlt Parts je Top-Level-Kind von Workspace und
-- schreibt Gesamtzahl, Top-5-Gruppen und Budget-Ueberschreitungen als Workspace-Attribute.
function WorldPerfAuditService.measure(): (number, { { name: string, parts: number } })
	local groups: { { name: string, parts: number } } = {}
	local total = 0
	for _, child in ipairs(Workspace:GetChildren()) do
		local count = if child:IsA("BasePart") then 1 else 0
		for _, d in ipairs(child:GetDescendants()) do
			if d:IsA("BasePart") then
				count += 1
			end
		end
		if count > 0 then
			total += count
			table.insert(groups, { name = child.Name, parts = count })
		end
	end
	table.sort(groups, function(a, b)
		return a.parts > b.parts
	end)

	local top: { string } = {}
	local overBudget = 0
	for i, g in ipairs(groups) do
		if i <= 5 then
			table.insert(top, string.format("%s=%d", g.name, g.parts))
		end
		if g.parts > Overhaul73Config.PERF_PART_BUDGET_PER_MODEL * 10 then
			overBudget += 1
		end
	end
	Workspace:SetAttribute("PerfAuditTotalParts", total)
	Workspace:SetAttribute("PerfAuditTopGroups", table.concat(top, ", "))
	Workspace:SetAttribute("PerfAuditOverBudget", overBudget)
	Workspace:SetAttribute("PerfAuditTotalWarn", total > Overhaul73Config.PERF_TOTAL_PART_WARN)
	return total, groups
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
				-- Live-Fund O73: CollisionFidelity ist zur Laufzeit nicht schreibbar
				-- (Capability PluginOrOpenCloud). Nicht-kollidierende Deko wird per CanTouch entlastet.
				if not d.CanCollide then
					d.CanTouch = false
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
		WorldPerfAuditService.measure()
	end)
end

return WorldPerfAuditService
