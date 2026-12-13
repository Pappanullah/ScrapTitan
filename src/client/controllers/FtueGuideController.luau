--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))
local OnboardingConfig = require(Shared:WaitForChild("config"):WaitForChild("OnboardingConfig"))

local FtueGuideController = {}

local TARGET_REFRESH_INTERVAL = 0.5

local STEP_COLORS = {
	[1] = OnboardingConfig.getStepSpec(1).accentColor, -- Cyan: Titan weakpoint / ZoneWrecks
	[2] = OnboardingConfig.getStepSpec(2).accentColor, -- Amber: Free Scrap / ActiveScrap pickup
	[3] = OnboardingConfig.getStepSpec(3).accentColor, -- Green: Dock / Extraction Pod bank
}

local _localPlayer = Players.LocalPlayer
local _controllerTrove = Trove.new()
local _guideTrove = Trove.new()

local _initialized = false
local _tutorialCompletedRemote = false
local _latestState: Remotes.PlayerStatePayload? = nil

local _cachedTargetPart: BasePart? = nil
local _cachedStep: number = 1
local _refreshElapsed = TARGET_REFRESH_INTERVAL
local _animTime = 0

local _ringPart: Part? = nil
local _beam: Beam? = nil
local _att0: Attachment? = nil
local _att1: Attachment? = nil

local function _isLowVfx(): boolean
	return _localPlayer ~= nil and _localPlayer:GetAttribute("LowVfxMode") == true
end

local function _isGuideActive(): boolean
	if not _localPlayer then
		return false
	end
	if _localPlayer:GetAttribute("ForceFtueGuide") == true then
		return true
	end
	if _tutorialCompletedRemote then
		return false
	end
	local tutorialComplete = _localPlayer:GetAttribute("TutorialComplete") == true
	local tutorialSkipped = _localPlayer:GetAttribute("TutorialSkipped") == true
	return (not tutorialComplete) and not tutorialSkipped
end

local function _clearGuideVisuals(): ()
	_guideTrove:Clean()
	_ringPart = nil
	_beam = nil
	_att0 = nil
	_att1 = nil
	_cachedTargetPart = nil
end

local function _extractBasePart(inst: Instance?): BasePart?
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Model") then
		if inst.PrimaryPart then
			return inst.PrimaryPart
		end
		for _, child in ipairs(inst:GetChildren()) do
			if child:IsA("BasePart") then
				return child
			end
		end
	end
	return nil
end

local function _findTitanWeakpointPart(fromPos: Vector3): BasePart?
	local directTitan = Workspace:FindFirstChild("ActiveTitan")
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	local titanModel: Instance? = directTitan

	if not titanModel then
		for _, child in ipairs(Workspace:GetChildren()) do
			if child:IsA("Model") and string.find(child.Name, "Titan", 1, true) then
				titanModel = child
				break
			end
		end
	end

	if not titanModel and arena then
		titanModel = arena:FindFirstChild("ActiveTitan")
		if not titanModel then
			for _, child in ipairs(arena:GetChildren()) do
				if child:IsA("Model") and string.find(child.Name, "Titan", 1, true) then
					titanModel = child
					break
				end
			end
		end
	end

	if titanModel then
		local bestWeakpoint: BasePart? = nil
		local bestDist = math.huge
		for _, child in ipairs(titanModel:GetChildren()) do
			if child:IsA("BasePart") then
				local isWeakpoint = string.find(child.Name, "Weakpoint", 1, true) ~= nil
					or string.find(child.Name, "Core", 1, true) ~= nil
				if isWeakpoint then
					local dist = (child.Position - fromPos).Magnitude
					if dist < bestDist then
						bestDist = dist
						bestWeakpoint = child
					end
				end
			end
		end
		if bestWeakpoint then
			return bestWeakpoint
		end
		local fallbackPart = _extractBasePart(titanModel)
		if fallbackPart then
			return fallbackPart
		end
	end

	local zoneWrecks = Workspace:FindFirstChild("ZoneWrecks")
	if zoneWrecks then
		local bestWreck: BasePart? = nil
		local bestDist = math.huge
		for _, child in ipairs(zoneWrecks:GetChildren()) do
			local part = _extractBasePart(child)
			if part then
				local dist = (part.Position - fromPos).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestWreck = part
				end
			end
		end
		if bestWreck then
			return bestWreck
		end
	end

	return nil
end

local function _findNearestScrapPart(fromPos: Vector3): BasePart?
	local folderNames = { "ActiveScrap", "Scrap", "WorldDrops" }
	local bestPart: BasePart? = nil
	local bestDist = math.huge

	for _, folderName in ipairs(folderNames) do
		local folder = Workspace:FindFirstChild(folderName)
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				local part = _extractBasePart(child)
				if part then
					local dist = (part.Position - fromPos).Magnitude
					if dist < bestDist then
						bestDist = dist
						bestPart = part
					end
				end
			end
		end
	end

	return bestPart
end

local function _findDockTargetPart(fromPos: Vector3): BasePart?
	local dockIndex = if _latestState
			and _latestState.dockIndex
			and _latestState.dockIndex > 0
		then _latestState.dockIndex
		else 1
	local dockName = "Dock_" .. tostring(dockIndex)

	local docksFolder = Workspace:FindFirstChild("Docks")
	if docksFolder then
		local myDock = docksFolder:FindFirstChild(dockName)
		if myDock then
			local sellZone = myDock:FindFirstChild("SellZone")
			local sellPart = _extractBasePart(sellZone) or _extractBasePart(myDock)
			if sellPart then
				return sellPart
			end
		end
		local bestPart: BasePart? = nil
		local bestDist = math.huge
		for _, child in ipairs(docksFolder:GetChildren()) do
			local part = _extractBasePart(child:FindFirstChild("SellZone"))
				or _extractBasePart(child)
			if part then
				local dist = (part.Position - fromPos).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestPart = part
				end
			end
		end
		if bestPart then
			return bestPart
		end
	end

	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if arena then
		local arenaDock = arena:FindFirstChild(dockName)
		if arenaDock then
			local sellPart = _extractBasePart(arenaDock:FindFirstChild("SellZone"))
				or _extractBasePart(arenaDock)
			if sellPart then
				return sellPart
			end
		end
	end

	local pod = Workspace:FindFirstChild("TitanCoreExtractionPod_1")
		or (if arena then arena:FindFirstChild("TitanCoreExtractionPod_1") else nil)
	return _extractBasePart(pod)
end

local function _resolveGoldenPathTarget(fromPos: Vector3): (number, BasePart?)
	local carryingCore = _localPlayer:GetAttribute("CarryingCore") == true
	local currentWeight = if _latestState then (_latestState.currentWeight or 0) else 0
	local onboardingStep = if _latestState then (_latestState.onboardingStep or 0) else 0

	-- Step 3: Bank scrap/core at player's Dock or Extraction Pod
	if carryingCore or currentWeight > 0 or onboardingStep == 3 then
		-- O76: Schrott wird am gemeinsamen Trichter verkauft, Kerne weiter am Dock
		local island = Workspace:FindFirstChild("ScrapIsland")
		local funnel = if island and not carryingCore then island:FindFirstChild("SellPad") else nil
		local dockPart = if funnel and funnel:IsA("BasePart")
			then funnel
			else _findDockTargetPart(fromPos)
		if dockPart then
			return 3, dockPart
		end
	end

	-- Step 2: Collect free Scrap / ActiveScrap pickup if needed
	if onboardingStep == 2 then
		local scrapPart = _findNearestScrapPart(fromPos)
		if scrapPart then
			return 2, scrapPart
		end
	end

	-- Step 1: Active Titan weakpoint or nearest ZoneWrecks target
	local titanOrWreck = _findTitanWeakpointPart(fromPos)
	if titanOrWreck then
		return 1, titanOrWreck
	end

	-- Fallback to nearest scrap if no Titan/Wreck is spawned
	local fallbackScrap = _findNearestScrapPart(fromPos)
	if fallbackScrap then
		return 2, fallbackScrap
	end

	return 1, nil
end

local function _ensureGuideVisuals(hrp: BasePart): (Part, Beam)
	if not _ringPart or not _ringPart.Parent then
		local ring = Instance.new("Part")
		ring.Name = "FtueTargetRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Size = Vector3.new(0.28, 7.5, 7.5)
		ring.Transparency = 0.28
		ring.Color = STEP_COLORS[1]
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.CastShadow = false
		ring.Parent = Workspace
		_guideTrove:Add(ring)
		_ringPart = ring

		local a1 = Instance.new("Attachment")
		a1.Name = "FtueTargetAttachment"
		a1.Parent = ring
		_guideTrove:Add(a1)
		_att1 = a1
	end

	if not _att0 or _att0.Parent ~= hrp then
		if _att0 then
			_att0:Destroy()
		end
		local a0 = Instance.new("Attachment")
		a0.Name = "FtueOriginAttachment"
		a0.Position = Vector3.new(0, -1.5, 0)
		a0.Parent = hrp
		_guideTrove:Add(a0)
		_att0 = a0
	end

	if not _beam or not _beam.Parent then
		local beam = Instance.new("Beam")
		beam.Name = "FtueGoldenPathBeam"
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 2.0
		beam.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		beam.TextureLength = 3.5
		beam.TextureSpeed = 2.8
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.85, 0.18),
			NumberSequenceKeypoint.new(1, 0.35),
		})
		beam.Width0 = 1.15
		beam.Width1 = 1.55
		beam.Parent = Workspace
		_guideTrove:Add(beam)
		_beam = beam
	end

	local beam = _beam :: Beam
	beam.Attachment0 = _att0
	beam.Attachment1 = _att1
	return _ringPart :: Part, beam
end

local function _onGuideStateChanged(): ()
	if not _isGuideActive() then
		_clearGuideVisuals()
	else
		_refreshElapsed = TARGET_REFRESH_INTERVAL
	end
end

function FtueGuideController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_controllerTrove:Connect(
		_localPlayer:GetAttributeChangedSignal("TutorialComplete"),
		_onGuideStateChanged
	)
	_controllerTrove:Connect(
		_localPlayer:GetAttributeChangedSignal("TutorialSkipped"),
		_onGuideStateChanged
	)
	_controllerTrove:Connect(
		_localPlayer:GetAttributeChangedSignal("ForceFtueGuide"),
		_onGuideStateChanged
	)
	_controllerTrove:Connect(_localPlayer:GetAttributeChangedSignal("LowVfxMode"), function()
		if _beam then
			_beam.TextureSpeed = if _isLowVfx() then 0 else 2.8
		end
	end)

	_controllerTrove:Connect(
		Remotes.get("StateSync").OnClientEvent,
		function(payload: Remotes.PlayerStatePayload)
			_latestState = payload
		end
	)

	_controllerTrove:Connect(Remotes.get("TutorialComplete").OnClientEvent, function()
		_tutorialCompletedRemote = true
		_onGuideStateChanged()
	end)

	_controllerTrove:Connect(RunService.RenderStepped, function(dt: number)
		if not _isGuideActive() then
			if _ringPart or _beam then
				_clearGuideVisuals()
			end
			return
		end

		local character = _localPlayer.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if not hrp or not hrp:IsA("BasePart") then
			if _beam then
				_beam.Enabled = false
			end
			if _ringPart then
				_ringPart.Transparency = 1
			end
			return
		end

		_animTime += dt
		_refreshElapsed += dt
		if _refreshElapsed >= TARGET_REFRESH_INTERVAL then
			_refreshElapsed = 0
			local step, targetPart = _resolveGoldenPathTarget(hrp.Position)
			_cachedStep = step
			-- weit entfernte Ziele (Schmelze, Abholstation) zogen eine Linie quer ueber die Insel
			if targetPart and (targetPart.Position - hrp.Position).Magnitude > 150 then
				targetPart = nil
			end
			_cachedTargetPart = targetPart
		end

		local targetPart = _cachedTargetPart
		if not targetPart or not targetPart.Parent then
			if _beam then
				_beam.Enabled = false
			end
			if _ringPart then
				_ringPart.Transparency = 1
			end
			return
		end

		local ring, beam = _ensureGuideVisuals(hrp)
		local color = STEP_COLORS[_cachedStep] or STEP_COLORS[1]
		local lowVfx = _isLowVfx()

		ring.Color = color
		ring.CFrame = CFrame.new(targetPart.Position + Vector3.new(0, 0.2, 0))
			* CFrame.Angles(0, 0, math.rad(90))

		beam.Enabled = true
		beam.Color = ColorSequence.new(color)
		beam.TextureSpeed = if lowVfx then 0 else 2.8

		if lowVfx then
			ring.Size = Vector3.new(0.24, 7.0, 7.0)
			ring.Transparency = 0.35
			beam.Width0 = 1.0
			beam.Width1 = 1.35
		else
			local pulse = 1.0 + math.sin(_animTime * 4.5) * 0.22
			local diameter = 7.2 * pulse
			ring.Size = Vector3.new(0.28, diameter, diameter)
			ring.Transparency = 0.24 + (math.sin(_animTime * 4.5) * 0.5 + 0.5) * 0.28
			beam.Width0 = 1.15 * pulse
			beam.Width1 = 1.55 * pulse
		end
	end)

	_controllerTrove:Connect(Players.PlayerRemoving, function(player: Player)
		if player == _localPlayer then
			_clearGuideVisuals()
			_controllerTrove:Clean()
		end
	end)
end

return FtueGuideController
