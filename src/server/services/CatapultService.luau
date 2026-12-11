--!strict

-- Overhaul 72 Pillar 1: Hub-to-Pit Launch Catapult.
-- Keine Gameplay-Service-Requires (Zyklus-Gesetz); nur Shared + PlayerDataService + SecurityAudit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local CatapultService = {}

local ACCENT = Color3.fromRGB(255, 165, 48)

local _cooldowns: { [Player]: number } = {}
local _promptLimiter = SecurityAudit.createLimiter("CatapultLaunch", 2, 0.5)
local _dwelling: { [Player]: boolean } = {}
local _root: Model? = nil

local function _makePart(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	parent: Instance,
	canCollide: boolean
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = canCollide
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function _tryLaunch(player: Player): boolean
	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return false
	end
	local padPos = Overhaul72Config.CATAPULT_PAD_POS
	if
		not SecurityAudit.isWithinDistance(
			player,
			padPos,
			Overhaul72Config.CATAPULT_MAX_DISTANCE,
			"CatapultLaunch"
		)
	then
		return false
	end
	local now = os.clock()
	local last = _cooldowns[player]
	if last and (now - last) < Overhaul72Config.CATAPULT_COOLDOWN_SEC then
		return false
	end
	if PlayerDataService.isCarryingCore(player) then
		PlayerDataService.sendToast(
			player,
			"■ Kern-Träger können nicht katapultiert werden!",
			Color3.fromRGB(255, 120, 90)
		)
		return false
	end
	if not _promptLimiter.consume(player, 1) then
		return false
	end
	_cooldowns[player] = now

	local flight = Overhaul72Config.CATAPULT_FLIGHT_TIME_SEC
	local target = Overhaul72Config.CATAPULT_TARGET_POS
	hrp.AssemblyLinearVelocity =
		Overhaul72Config.computeLaunchVelocity(hrp.Position, target, flight, Workspace.Gravity)
	player:SetAttribute(
		"CatapultLaunchUntil",
		os.clock() + Overhaul72Config.CATAPULT_LAUNCH_ATTR_SEC
	)
	task.delay(Overhaul72Config.CATAPULT_LAUNCH_ATTR_SEC, function()
		if player.Parent and (player:GetAttribute("CatapultLaunchUntil") :: number?) ~= nil then
			local untilT = player:GetAttribute("CatapultLaunchUntil") :: number
			if os.clock() >= untilT then
				player:SetAttribute("CatapultLaunchUntil", nil)
			end
		end
	end)

	local payload: Remotes.CatapultLaunchFxPayload = {
		origin = hrp.Position,
		target = target,
		flightTime = flight,
	}
	Remotes.get("CatapultLaunchFx"):FireClient(player, payload)

	-- O73: Landing-Feedback nach Flugzeit (Position = tatsaechliche HRP-Position)
	task.delay(flight + Overhaul73Config.CATAPULT_LAND_FX_DELAY_SEC, function()
		local stillAlive, landHrp = SecurityAudit.isAlive(player)
		if player.Parent and stillAlive and landHrp then
			local landPayload: Remotes.CatapultLaunchFxPayload = {
				origin = landHrp.Position,
				target = landHrp.Position,
				flightTime = 0,
			}
			Remotes.get("CatapultLandFx"):FireClient(player, landPayload)
		end
	end)
	return true
end

local function _buildCatapult(): ()
	local existing = Workspace:FindFirstChild("HubCatapult")
	if existing then
		existing:Destroy()
	end

	local model = Instance.new("Model")
	model.Name = "HubCatapult"
	model.Parent = Workspace
	_root = model

	local pos = Overhaul72Config.CATAPULT_PAD_POS
	local target = Overhaul72Config.CATAPULT_TARGET_POS
	local dir = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z).Unit
	local baseCF = CFrame.lookAt(pos, pos + dir)

	_makePart(
		"CatapultBase",
		Vector3.new(14, 1.4, 14),
		baseCF * CFrame.new(0, -0.3, 0),
		Color3.fromRGB(62, 70, 84),
		Enum.Material.DiamondPlate,
		model,
		true
	)

	local pad = _makePart(
		"CatapultPad",
		Vector3.new(9, 0.5, 9),
		baseCF * CFrame.new(0, 0.65, 0),
		ACCENT,
		Enum.Material.Neon,
		model,
		true
	)
	pad.Transparency = 0.15

	-- Arm: erhoeht, zeigt zum Pit; Gegengewicht dahinter (selbsterklaerende Silhouette)
	_makePart(
		"CatapultArm",
		Vector3.new(2.4, 1.6, 16),
		baseCF * CFrame.new(0, 3.2, -1) * CFrame.Angles(math.rad(-28), 0, 0),
		Color3.fromRGB(215, 135, 40),
		Enum.Material.Metal,
		model,
		false
	)
	_makePart(
		"CatapultCounterweight",
		Vector3.new(4.6, 3.8, 4.6),
		baseCF * CFrame.new(0, 1.8, 6.4),
		Color3.fromRGB(80, 86, 96),
		Enum.Material.Metal,
		model,
		true
	)
	for i = 1, 3 do
		local chevron = _makePart(
			"CatapultChevron_" .. tostring(i),
			Vector3.new(5.4, 0.2, 1.1),
			baseCF * CFrame.new(0, 0.95, -4.2 - (i - 1) * 3.4),
			ACCENT,
			Enum.Material.Neon,
			model,
			false
		)
		chevron.CanQuery = false
		chevron.CanTouch = false
	end

	local light = Instance.new("PointLight")
	light.Color = ACCENT
	light.Brightness = 2
	light.Range = 26
	light.Shadows = false
	light.Parent = pad

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CatapultLaunchPrompt"
	prompt.ActionText = "LAUNCH"
	prompt.ObjectText = "Hub-Katapult"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = pad
	prompt.Triggered:Connect(function(player: Player)
		_tryLaunch(player)
	end)

	-- Touch-Pad: nur nach kurzer Stehzeit (O73: kein Auto-Launch beim Vorbeilaufen)
	pad.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player or _dwelling[player] then
			return
		end
		_dwelling[player] = true
		task.delay(Overhaul73Config.CATAPULT_DWELL_SEC, function()
			_dwelling[player] = nil
			if not player.Parent then
				return
			end
			local alive, hrp = SecurityAudit.isAlive(player)
			if not alive or not hrp then
				return
			end
			local planar = Vector3.new(
				hrp.Position.X - Overhaul72Config.CATAPULT_PAD_POS.X,
				0,
				hrp.Position.Z - Overhaul72Config.CATAPULT_PAD_POS.Z
			).Magnitude
			if planar <= Overhaul73Config.CATAPULT_DWELL_RADIUS then
				_tryLaunch(player)
			end
		end)
	end)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "CatapultBillboard"
	billboard.Size = UDim2.fromOffset(190, 44)
	billboard.StudsOffset = Vector3.new(0, 8, 0)
	billboard.AlwaysOnTop = false
	billboard.LightInfluence = 0
	billboard.MaxDistance = 90
	billboard.Adornee = pad
	billboard.Parent = pad

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 20
	label.TextColor3 = ACCENT
	label.TextStrokeTransparency = 0.4
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = "⚡ [E] LAUNCH TO PIT"
	label.Parent = billboard
end

-- Fuer AdminTestService: berechnet Startgeschwindigkeit/Landepunkt ohne Spieler zu bewegen.
function CatapultService.simulateLaunchForTest(): (Vector3, Vector3)
	local flight = Overhaul72Config.CATAPULT_FLIGHT_TIME_SEC
	local origin = Overhaul72Config.CATAPULT_PAD_POS
	local velocity = Overhaul72Config.computeLaunchVelocity(
		origin,
		Overhaul72Config.CATAPULT_TARGET_POS,
		flight,
		Workspace.Gravity
	)
	local landing = origin
		+ velocity * flight
		- Vector3.new(0, 0.5 * Workspace.Gravity * flight * flight, 0)
	return velocity, landing
end

function CatapultService.isBuilt(): boolean
	local model = Workspace:FindFirstChild("HubCatapult")
	if not model then
		return false
	end
	local pad = model:FindFirstChild("CatapultPad")
	return pad ~= nil and pad:FindFirstChildOfClass("ProximityPrompt") ~= nil
end

function CatapultService.init(): ()
	_buildCatapult()
	Players.PlayerRemoving:Connect(function(player: Player)
		_cooldowns[player] = nil
		_dwelling[player] = nil
		_promptLimiter.clear(player)
	end)
end

return CatapultService
