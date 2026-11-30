--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

type NpcUnit = {
	name: string,
	basePos: Vector3,
	head: BasePart,
	torso: BasePart,
	speechLabel: TextLabel,
	lines: { string },
	lineIndex: number,
}

local NpcHubService = {}
local _npcs: { NpcUnit } = {}

local function _createNpc(
	parent: Instance,
	name: string,
	pos: Vector3,
	bodyColor: Color3,
	visorColor: Color3,
	lines: { string }
): NpcUnit
	local model = Instance.new("Model")
	model.Name = "HubNpc_" .. name
	model.Parent = parent

	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(2.2, 2.8, 1.4)
	torso.CFrame = CFrame.new(pos + Vector3.new(0, 2.2, 0))
	torso.Anchored = true
	torso.Material = Enum.Material.Metal
	torso.Color = bodyColor
	torso.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.7, 1.5, 1.6)
	head.CFrame = CFrame.new(pos + Vector3.new(0, 4.5, 0))
	head.Anchored = true
	head.Material = Enum.Material.SmoothPlastic
	head.Color = Color3.fromRGB(48, 52, 60)
	head.Parent = model

	local visor = Instance.new("Part")
	visor.Name = "Visor"
	visor.Size = Vector3.new(1.3, 0.45, 0.25)
	visor.CFrame = head.CFrame * CFrame.new(0, 0.1, 0.78)
	visor.Anchored = false
	visor.CanCollide = false
	visor.Massless = true
	visor.Material = Enum.Material.Neon
	visor.Color = visorColor
	visor.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = visor
	weld.Parent = visor

	local npcVis = AssetRegistry.cloneVisual(AssetRegistry.NAMES.MarketNpcBot, torso.CFrame, model)
	if npcVis then
		torso.Transparency = 1
		head.Transparency = 1
		visor.Transparency = 1
	end

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(210, 48)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 36
	bb.Parent = head

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
	lbl.BackgroundTransparency = 0.2
	lbl.Text = string.format("%s: \"%s\"", name, lines[1])
	lbl.TextColor3 = visorColor
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb
	Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)

	return {
		name = name,
		basePos = pos,
		head = head,
		torso = torso,
		speechLabel = lbl,
		lines = lines,
		lineIndex = 1,
	}
end

function NpcHubService.init(): ()
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if not arena then
		return
	end

	local npcFolder = Instance.new("Folder")
	npcFolder.Name = "BlackMarketNpcs"
	npcFolder.Parent = arena

	table.clear(_npcs)
	local hubY = TitanConfig.HUB_HEIGHT + 1.0
	local zPos = TitanConfig.HUB_Z - 11

	table.insert(
		_npcs,
		_createNpc(npcFolder, "Klang", Vector3.new(-24, hubY, zPos), Color3.fromRGB(196, 90, 50), Color3.fromRGB(255, 175, 60), {
			"Hau alle 4 Beine weg, dann sackt der Koloss ein!",
			"Goldene Weakpoints geben 2.5× Schnitt-Schaden!",
			"Mit Plasma-Tier 5 schneidest du wie durch Butter.",
		})
	)

	table.insert(
		_npcs,
		_createNpc(npcFolder, "Spark", Vector3.new(-8, hubY, zPos), Color3.fromRGB(65, 130, 175), Color3.fromRGB(0, 235, 255), {
			"Rauchwolke [3] versteckt dich vor dem Wächter!",
			"EMP [2] schaltet gegnerische Dock-Turrets 6s aus!",
			"Nutze Ziplines unten, wenn die Säure steigt!",
		})
	)

	table.insert(
		_npcs,
		_createNpc(npcFolder, "Vex", Vector3.new(10, hubY, zPos), Color3.fromRGB(38, 32, 54), Color3.fromRGB(195, 50, 255), {
			"3 gleiche Kerne? Ab in den Reaktor zur Fusion!",
			"Overcharge bringt 2× Cash — aber pass auf Diebe auf.",
			"MK-III Abyssal Colossus weckt sofort den Wächter...",
		})
	)

	-- Sanfte Idle- & Kopf-Dreh-Animation (0.12s Tick)
	task.spawn(function()
		local t = 0
		while true do
			task.wait(0.12)
			t += 0.12
			for _, npc in ipairs(_npcs) do
				if npc.head.Parent and npc.torso.Parent then
					local bob = math.sin(t * 2.5 + npc.basePos.X) * 0.18
					npc.torso.CFrame = CFrame.new(npc.basePos + Vector3.new(0, 2.2 + bob, 0))

					local nearestPos: Vector3? = nil
					local bestDist = 26
					for _, p in ipairs(Players:GetPlayers()) do
						local char = p.Character
						local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
						if hrp and hrp:IsA("BasePart") then
							local d = (hrp.Position - npc.basePos).Magnitude
							if d < bestDist then
								bestDist = d
								nearestPos = hrp.Position
							end
						end
					end

					local headPos = npc.basePos + Vector3.new(0, 4.5 + bob * 1.2, 0)
					if nearestPos then
						local lookTarget = Vector3.new(nearestPos.X, headPos.Y, nearestPos.Z)
						npc.head.CFrame = CFrame.lookAt(headPos, lookTarget)
					else
						npc.head.CFrame = CFrame.new(headPos)
					end
				end
			end
		end
	end)

	-- Sprechblasen alle 6s rotieren
	task.spawn(function()
		while true do
			task.wait(6)
			for _, npc in ipairs(_npcs) do
				if npc.speechLabel.Parent then
					npc.lineIndex = (npc.lineIndex % #npc.lines) + 1
					npc.speechLabel.Text = string.format("%s: \"%s\"", npc.name, npc.lines[npc.lineIndex])
				end
			end
		end
	end)
end

return NpcHubService
