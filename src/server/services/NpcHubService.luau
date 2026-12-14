--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type NpcRole = "Forge" | "Gadgets" | "Fusion"

type NpcSpec = {
	name: string,
	role: NpcRole,
	stationId: NpcRole,
	pos: Vector3,
	bodyColor: Color3,
	trimColor: Color3,
	visorColor: Color3,
	actionText: string,
	objectText: string,
	lines: { string },
}

type NpcUnit = {
	name: string,
	speechLabel: TextLabel,
	lines: { string },
	lineIndex: number,
}

local NpcHubService = {}

local _npcs: { NpcUnit } = {}
local _promptLimiter = SecurityAudit.createLimiter("HubNpcPrompt", 4, 2)

local function _weldPart(part0: BasePart, part1: BasePart): ()
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = part0
	weld.Part1 = part1
	weld.Parent = part1
end

local function _makeAnchoredLimb(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	parent: Instance,
	canCollide: boolean
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.CanCollide = canCollide
	part.Material = material
	part.Color = color
	part.Parent = parent
	return part
end

local function _makeWeldedAccessory(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	hostPart: BasePart,
	parent: Instance,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.Massless = true
	part.Material = material
	part.Color = color
	if shape then
		part.Shape = shape
	end
	part.Parent = parent
	_weldPart(hostPart, part)
	return part
end

local function _attachStationTool(
	role: NpcRole,
	rightArm: BasePart,
	model: Model,
	visorColor: Color3
): ()
	if role == "Forge" then
		local hammer = _makeWeldedAccessory(
			"ForgeHammer",
			Vector3.new(0.24, 2.2, 0.24),
			rightArm.CFrame * CFrame.new(0, -0.82, -0.78) * CFrame.Angles(math.rad(68), 0, 0),
			Color3.fromRGB(58, 44, 34),
			Enum.Material.Metal,
			rightArm,
			model,
			nil
		)
		local headBlock = _makeWeldedAccessory(
			"ForgeHammerHead",
			Vector3.new(0.72, 0.72, 1.38),
			hammer.CFrame * CFrame.new(0, 0.96, 0),
			Color3.fromRGB(48, 52, 60),
			Enum.Material.DiamondPlate,
			hammer,
			hammer,
			nil
		)
		_makeWeldedAccessory(
			"ForgeHammerGlow",
			Vector3.new(0.76, 0.24, 1.42),
			headBlock.CFrame,
			Color3.fromRGB(255, 132, 32),
			Enum.Material.Neon,
			headBlock,
			hammer,
			nil
		)
	elseif role == "Gadgets" then
		local pad = _makeWeldedAccessory(
			"HoloScannerPad",
			Vector3.new(1.18, 0.16, 0.88),
			rightArm.CFrame * CFrame.new(0, -0.78, -0.72) * CFrame.Angles(math.rad(28), 0, 0),
			Color3.fromRGB(38, 44, 54),
			Enum.Material.Metal,
			rightArm,
			model,
			nil
		)
		local screen = _makeWeldedAccessory(
			"HoloScannerScreen",
			Vector3.new(0.96, 0.08, 0.66),
			pad.CFrame * CFrame.new(0, 0.09, 0),
			visorColor,
			Enum.Material.Neon,
			pad,
			pad,
			nil
		)
		local light = Instance.new("PointLight")
		light.Color = visorColor
		light.Brightness = 1.4
		light.Range = 9
		light.Parent = screen
	else
		local probe = _makeWeldedAccessory(
			"ReactorProbe",
			Vector3.new(0.22, 2.05, 0.22),
			rightArm.CFrame * CFrame.new(0, -0.78, -0.74) * CFrame.Angles(math.rad(56), 0, 0),
			Color3.fromRGB(46, 40, 66),
			Enum.Material.Metal,
			rightArm,
			model,
			nil
		)
		local orb = _makeWeldedAccessory(
			"ReactorProbeCore",
			Vector3.new(0.64, 0.64, 0.64),
			probe.CFrame * CFrame.new(0, 1.05, 0),
			visorColor,
			Enum.Material.Neon,
			probe,
			probe,
			Enum.PartType.Ball
		)
		_makeWeldedAccessory(
			"ReactorProbeRing",
			Vector3.new(0.86, 0.14, 0.86),
			orb.CFrame,
			Color3.fromRGB(0, 235, 255),
			Enum.Material.Neon,
			orb,
			probe,
			nil
		)
		local light = Instance.new("PointLight")
		light.Color = visorColor
		light.Brightness = 1.6
		light.Range = 10
		light.Parent = orb
	end
end

local function _createNpc(parent: Instance, spec: NpcSpec): NpcUnit
	local model = Instance.new("Model")
	model.Name = "HubNpc_" .. spec.name
	model:SetAttribute("NpcRole", spec.role)
	model:SetAttribute("NpcStationId", spec.stationId)
	model:SetAttribute("NpcName", spec.name)
	model.Parent = parent

	-- Face +Z (toward players walking up the Black Market Hub promenade)
	local baseCF = CFrame.lookAt(spec.pos, spec.pos + Vector3.new(0, 0, 1))
	local darkSteel = Color3.fromRGB(36, 40, 48)
	local headSteel = Color3.fromRGB(48, 52, 62)

	local leftLeg = _makeAnchoredLimb(
		"LeftLeg",
		Vector3.new(0.76, 2.0, 0.86),
		baseCF * CFrame.new(-0.54, 1.0, 0),
		darkSteel,
		Enum.Material.Metal,
		model,
		false
	)
	local rightLeg = _makeAnchoredLimb(
		"RightLeg",
		Vector3.new(0.76, 2.0, 0.86),
		baseCF * CFrame.new(0.54, 1.0, 0),
		darkSteel,
		Enum.Material.Metal,
		model,
		false
	)
	_makeWeldedAccessory(
		"LeftBoot",
		Vector3.new(0.84, 0.42, 1.05),
		leftLeg.CFrame * CFrame.new(0, -0.82, -0.1),
		spec.trimColor,
		Enum.Material.DiamondPlate,
		leftLeg,
		leftLeg,
		nil
	)
	_makeWeldedAccessory(
		"RightBoot",
		Vector3.new(0.84, 0.42, 1.05),
		rightLeg.CFrame * CFrame.new(0, -0.82, -0.1),
		spec.trimColor,
		Enum.Material.DiamondPlate,
		rightLeg,
		rightLeg,
		nil
	)

	local torso = _makeAnchoredLimb(
		"Torso",
		Vector3.new(2.05, 2.25, 1.18),
		baseCF * CFrame.new(0, 3.12, 0),
		spec.bodyColor,
		Enum.Material.Metal,
		model,
		true
	)
	model.PrimaryPart = torso

	_makeWeldedAccessory(
		"ChestPlate",
		Vector3.new(1.78, 1.38, 0.34),
		torso.CFrame * CFrame.new(0, 0.16, -0.58),
		spec.trimColor,
		Enum.Material.DiamondPlate,
		torso,
		torso,
		nil
	)
	_makeWeldedAccessory(
		"ChestCoreGlow",
		Vector3.new(0.46, 0.46, 0.18),
		torso.CFrame * CFrame.new(0, 0.2, -0.72),
		spec.visorColor,
		Enum.Material.Neon,
		torso,
		torso,
		nil
	)
	_makeWeldedAccessory(
		"PowerPack",
		Vector3.new(1.48, 1.52, 0.62),
		torso.CFrame * CFrame.new(0, 0.1, 0.78),
		darkSteel,
		Enum.Material.Metal,
		torso,
		torso,
		nil
	)

	local leftArm = _makeAnchoredLimb(
		"LeftArm",
		Vector3.new(0.68, 2.0, 0.72),
		baseCF * CFrame.new(-1.42, 3.05, 0),
		spec.bodyColor,
		Enum.Material.Metal,
		model,
		false
	)
	local rightArm = _makeAnchoredLimb(
		"RightArm",
		Vector3.new(0.68, 2.0, 0.72),
		baseCF * CFrame.new(1.42, 3.05, -0.15),
		spec.bodyColor,
		Enum.Material.Metal,
		model,
		false
	)
	_makeWeldedAccessory(
		"ShoulderPad_L",
		Vector3.new(0.86, 0.48, 0.92),
		leftArm.CFrame * CFrame.new(-0.05, 0.85, 0),
		spec.trimColor,
		Enum.Material.DiamondPlate,
		leftArm,
		leftArm,
		nil
	)
	_makeWeldedAccessory(
		"ShoulderPad_R",
		Vector3.new(0.86, 0.48, 0.92),
		rightArm.CFrame * CFrame.new(0.05, 0.85, 0),
		spec.trimColor,
		Enum.Material.DiamondPlate,
		rightArm,
		rightArm,
		nil
	)

	local head = _makeAnchoredLimb(
		"Head",
		Vector3.new(1.48, 1.38, 1.42),
		baseCF * CFrame.new(0, 4.96, 0),
		headSteel,
		Enum.Material.SmoothPlastic,
		model,
		false
	)
	_makeWeldedAccessory(
		"Visor",
		Vector3.new(1.22, 0.42, 0.24),
		head.CFrame * CFrame.new(0, 0.08, -0.68),
		spec.visorColor,
		Enum.Material.Neon,
		head,
		model,
		nil
	)
	_makeWeldedAccessory(
		"HeadCrest",
		Vector3.new(0.42, 0.34, 1.15),
		head.CFrame * CFrame.new(0, 0.78, 0.05),
		spec.trimColor,
		Enum.Material.Metal,
		head,
		head,
		nil
	)

	_attachStationTool(spec.role, rightArm, model, spec.visorColor)

	-- Direct Bazaar Station Quick-Open ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "StationPrompt"
	prompt.ActionText = spec.actionText
	prompt.ObjectText = spec.objectText
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = torso

	prompt.Triggered:Connect(function(player: Player)
		if not _promptLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isWithinDistance(player, torso.Position, 18, "HubNpcPrompt") then
			return
		end
		local payload: Remotes.OpenHubStationPayload = {
			stationId = spec.stationId,
			npcName = spec.name,
		}
		Remotes.get("OpenHubStation"):FireClient(player, payload)
	end)

	-- Compact Speech BillboardGui (6s rotation on server; 60-FPS animation handled client-side by BazaarHubAnimator)
	local bb = Instance.new("BillboardGui")
	bb.Name = "NpcSpeechBillboard"
	bb.Size = UDim2.fromOffset(185, 38)
	bb.StudsOffset = Vector3.new(0, 2.0, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 28
	bb.LightInfluence = 0
	bb.Parent = head

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
	lbl.BackgroundTransparency = 0.2
	lbl.Text = string.format('%s: "%s"', spec.name, spec.lines[1])
	lbl.TextColor3 = spec.visorColor
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = lbl

	return {
		name = spec.name,
		speechLabel = lbl,
		lines = spec.lines,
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

	local specs: { NpcSpec } = {
		{
			name = "Klang",
			role = "Forge",
			stationId = "Forge",
			pos = Vector3.new(-24, hubY, zPos),
			bodyColor = Color3.fromRGB(196, 90, 50),
			trimColor = Color3.fromRGB(92, 54, 34),
			visorColor = Color3.fromRGB(255, 175, 60),
			actionText = "Schmiede öffnen",
			objectText = "Klang — Tool-Schmiede",
			lines = {
				"Hau alle 4 Beine weg, dann sackt der Koloss ein!",
				"Das 3× Overload-Hitzevent schmilzt unter 40% Integrität!",
				"Mit Plasma-Tier 5 schneidest du wie durch Butter.",
			},
		},
		{
			name = "Spark",
			role = "Gadgets",
			stationId = "Gadgets",
			pos = Vector3.new(-8, hubY, zPos),
			bodyColor = Color3.fromRGB(65, 130, 175),
			trimColor = Color3.fromRGB(42, 74, 104),
			visorColor = Color3.fromRGB(0, 235, 255),
			actionText = "Gadget-Shop öffnen",
			objectText = "Spark — Gadget-Händler",
			lines = {
				"Nutze die Dampfgeysire in der Overload-Phase für High-Ground-Cuts!",
				"EMP [2] schaltet gegnerische Dock-Turrets 6s aus!",
				"Rauchwolke [3] versteckt dich vor dem Wächter!",
			},
		},
		{
			name = "Vex",
			role = "Fusion",
			stationId = "Fusion",
			pos = Vector3.new(10, hubY, zPos),
			bodyColor = Color3.fromRGB(48, 38, 72),
			trimColor = Color3.fromRGB(82, 52, 118),
			visorColor = Color3.fromRGB(195, 50, 255),
			actionText = "Kern-Fusion öffnen",
			objectText = "Vex — Fusions-Techniker",
			lines = {
				"3 gleiche Kerne? Ab in den Reaktor zur Fusion!",
				"Overcharge bringt 2× Cash — aber pass auf Diebe auf.",
				"MK-III Abyssal Colossus weckt sofort den Wächter...",
			},
		},
	}

	for _, spec in ipairs(specs) do
		table.insert(_npcs, _createNpc(npcFolder, spec))
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_promptLimiter.clear(player)
	end)

	-- Sprechblasen alle 6s rotieren (60-FPS NPC-Bewegung läuft flüssig auf dem Client in BazaarHubAnimator)
	task.spawn(function()
		while true do
			SafeLoop.step("NpcHubService", function()
				task.wait(6)
				for _, npc in ipairs(_npcs) do
					if npc.speechLabel.Parent then
						npc.lineIndex = (npc.lineIndex % #npc.lines) + 1
						npc.speechLabel.Text =
							string.format('%s: "%s"', npc.name, npc.lines[npc.lineIndex])
					end
				end
			end)
		end
	end)
end

return NpcHubService
