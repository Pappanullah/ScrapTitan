--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DockDefenseService = require(script.Parent:WaitForChild("DockDefenseService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local GadgetService = {}

local _buyLimiter = SecurityAudit.createLimiter("BuyGadget", 4, 2)
local _useLimiter = SecurityAudit.createLimiter("UseGadget", 5, 2)
local _cooldowns: { [Player]: { [string]: number } } = {}

local function _getGadgetsFolder(): Folder
	local existing = Workspace:FindFirstChild("ActiveGadgets")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "ActiveGadgets"
	f.Parent = Workspace
	return f
end

local function _isValidVector3(v: unknown): boolean
	if typeof(v) ~= "Vector3" then
		return false
	end
	local vec = v :: Vector3
	return vec.X == vec.X
		and vec.Y == vec.Y
		and vec.Z == vec.Z
		and math.abs(vec.X) < 10000
		and math.abs(vec.Y) < 10000
		and math.abs(vec.Z) < 10000
end

local function _useGrapple(player: Player, hrp: BasePart, aimPos: Vector3): boolean
	local def = GadgetConfig.GADGETS.GrappleHook
	local dir = aimPos - hrp.Position
	if dir.Magnitude < 1 then
		dir = hrp.CFrame.LookVector * def.range
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: Instance }

	local result = Workspace:Raycast(hrp.Position, dir.Unit * def.range, params)
	local targetPos = if result
		then result.Position
		else hrp.Position + dir.Unit * math.min(def.range, 48)
	local pullDir = targetPos - hrp.Position
	if pullDir.Magnitude < 2 then
		return false
	end

	Remotes.get("GadgetVfx"):FireAllClients({
		kind = "Grapple",
		origin = hrp.Position,
		target = targetPos,
		color = def.color,
	})

	hrp.AssemblyLinearVelocity = pullDir.Unit * 78 + Vector3.new(0, 34, 0)
	return true
end

local function _useEmp(player: Player, hrp: BasePart, aimPos: Vector3): boolean
	local def = GadgetConfig.GADGETS.EmpGrenade
	local delta = aimPos - hrp.Position
	local impactPos = if delta.Magnitude <= def.range
		then aimPos
		else hrp.Position + delta.Unit * def.range

	Remotes.get("GadgetVfx"):FireAllClients({
		kind = "Emp",
		origin = hrp.Position,
		target = impactPos,
		color = def.color,
	})

	local disabledTurrets = DockDefenseService.empDisableInRadius(impactPos, 28, def.duration)
	local slowedEnemies = 0

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			local alive, otherHrp = SecurityAudit.isAlive(other)
			if alive and otherHrp and (otherHrp.Position - impactPos).Magnitude <= 26 then
				local hum = other.Character and other.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.WalkSpeed = 8
					slowedEnemies += 1
					PlayerDataService.sendToast(
						other,
						"EMP-TREFFER! 6s verlangsamt!",
						Color3.fromRGB(70, 215, 255)
					)
					task.delay(def.duration, function()
						if other.Parent == Players then
							CarryService.recalculateWalkSpeed(other)
						end
					end)
				end
			end
		end
	end

	PlayerDataService.sendToast(
		player,
		string.format("EMP! %d Docks & %d Gegner getroffen!", disabledTurrets, slowedEnemies),
		Color3.fromRGB(70, 215, 255)
	)
	return true
end

local function _useSmoke(player: Player, hrp: BasePart): boolean
	local def = GadgetConfig.GADGETS.SmokeLauncher
	local duration = def.duration
		+ (if PlayerDataService.hasSkill(player, "Phan_StealthDur") then 3 else 0)
	local cloud = Instance.new("Part")
	cloud.Name = "SmokeCloud"
	cloud.Shape = Enum.PartType.Ball
	cloud.Size = Vector3.new(def.range * 1.4, def.range * 1.1, def.range * 1.4)
	cloud.Position = hrp.Position
	cloud.Anchored = true
	cloud.CanCollide = false
	cloud.CanQuery = false
	cloud.Material = Enum.Material.SmoothPlastic
	cloud.Color = Color3.fromRGB(45, 50, 58)
	cloud.Transparency = 0.62
	cloud:SetAttribute("IsSmokeCloud", true)
	cloud:SetAttribute("SmokeRadius", def.range)
	cloud.Parent = _getGadgetsFolder()

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromRGB(85, 92, 102))
	emitter.Size = NumberSequence.new(5, 10)
	emitter.Transparency = NumberSequence.new(0.2, 1)
	emitter.Lifetime = NumberRange.new(1.2, 2.0)
	emitter.Rate = 45
	emitter.Speed = NumberRange.new(2, 5)
	emitter.Parent = cloud

	task.delay(duration, function()
		if cloud.Parent then
			cloud:Destroy()
		end
	end)
	return true
end

local function _useHoloDecoy(player: Player, hrp: BasePart): boolean
	local def = GadgetConfig.GADGETS.HoloDecoy
	local duration = def.duration
		+ (if PlayerDataService.hasSkill(player, "Phan_StealthDur") then 3 else 0)
	local decoy = Instance.new("Part")
	decoy.Name = "HoloDecoy"
	decoy.Size = Vector3.new(2.5, 5.2, 2.5)
	decoy.Position = hrp.Position + hrp.CFrame.LookVector * 5
	decoy.Anchored = true
	decoy.CanCollide = false
	decoy.Material = Enum.Material.Neon
	decoy.Color = Color3.fromRGB(0, 240, 255)
	decoy.Transparency = 0.25
	decoy:SetAttribute("IsHoloDecoy", true)
	decoy.Parent = _getGadgetsFolder()

	local hl = Instance.new("Highlight")
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.FillColor = Color3.fromRGB(0, 240, 255)
	hl.OutlineColor = Color3.fromRGB(255, 65, 65)
	hl.Parent = decoy

	local dir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	if dir.Magnitude < 0.1 then
		dir = Vector3.new(1, 0, 0)
	else
		dir = dir.Unit
	end

	local startAt = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function(dt: number)
		if not decoy.Parent or os.clock() - startAt >= duration then
			conn:Disconnect()
			if decoy.Parent then
				decoy:Destroy()
			end
			return
		end
		decoy.Position += dir * 16 * dt
	end)
	return true
end

local function _useMagnetDrone(player: Player, hrp: BasePart): boolean
	local def = GadgetConfig.GADGETS.MagnetDrone
	local drone = Instance.new("Part")
	drone.Name = "MagnetDrone_" .. tostring(player.UserId)
	drone.Shape = Enum.PartType.Ball
	drone.Size = Vector3.new(1.8, 1.8, 1.8)
	drone.Position = hrp.Position + Vector3.new(2.5, 3.5, 0)
	drone.Anchored = true
	drone.CanCollide = false
	drone.CanQuery = false
	drone.Material = Enum.Material.Neon
	drone.Color = def.color
	drone.Parent = _getGadgetsFolder()

	local startAt = os.clock()
	local lastScan = 0
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local alive, curHrp = SecurityAudit.isAlive(player)
		if not drone.Parent or not alive or not curHrp or now - startAt >= def.duration then
			conn:Disconnect()
			if drone.Parent then
				drone:Destroy()
			end
			return
		end

		local angle = now * 3.5
		drone.Position = curHrp.Position
			+ Vector3.new(math.cos(angle) * 3, 3.6 + math.sin(now * 5) * 0.4, math.sin(angle) * 3)

		if now - lastScan >= 0.45 then
			lastScan = now
			local dropsFolder = Workspace:FindFirstChild("WorldDrops")
			if dropsFolder then
				for _, child in ipairs(dropsFolder:GetChildren()) do
					if child:IsA("BasePart") then
						local dropId = child:GetAttribute("DropId")
						if
							typeof(dropId) == "string"
							and (child.Position - curHrp.Position).Magnitude <= def.range
						then
							CarryService.tryPickup(player, dropId)
							break
						end
					end
				end
			end
		end
	end)
	return true
end

function GadgetService.init(): ()
	_getGadgetsFolder()

	Remotes.get("BuyGadget").OnServerEvent:Connect(function(player: Player, gadgetId: unknown)
		if not FeatureFlags.GADGETS then
			return
		end
		if not _buyLimiter.consume(player) then
			return
		end
		if typeof(gadgetId) ~= "string" or not GadgetConfig.isValidGadgetId(gadgetId) then
			SecurityAudit.logViolation(player, "BuyGadget", "InvalidGadgetId")
			return
		end

		local typedId = gadgetId :: GadgetConfig.GadgetId
		if PlayerDataService.ownsGadget(player, typedId) then
			PlayerDataService.sendToast(
				player,
				"Gadget bereits freigeschaltet!",
				Color3.fromRGB(255, 210, 90)
			)
			return
		end

		local def = GadgetConfig.GADGETS[typedId]
		if not PlayerDataService.spendCash(player, def.cost) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", def.cost),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end

		PlayerDataService.grantGadget(player, typedId)
		AnalyticsService.logEconomySink(player, def.cost, "GadgetBuy", typedId)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("Gadget [%s] freigeschaltet!", def.displayName),
			Color3.fromRGB(110, 255, 145)
		)
	end)

	Remotes.get("UseGadget").OnServerEvent
		:Connect(function(player: Player, gadgetId: unknown, aimPos: unknown)
			if not FeatureFlags.GADGETS then
				return
			end
			if not _useLimiter.consume(player) then
				return
			end
			if typeof(gadgetId) ~= "string" or not GadgetConfig.isValidGadgetId(gadgetId) then
				SecurityAudit.logViolation(player, "UseGadget", "InvalidGadgetId")
				return
			end
			if not _isValidVector3(aimPos) then
				SecurityAudit.logViolation(player, "UseGadget", "InvalidAimPos")
				return
			end

			local typedId = gadgetId :: GadgetConfig.GadgetId
			if not PlayerDataService.ownsGadget(player, typedId) then
				return
			end

			local alive, hrp = SecurityAudit.isAlive(player)
			if not alive or not hrp then
				return
			end

			local playerCooldowns = _cooldowns[player]
			if not playerCooldowns then
				playerCooldowns = {}
				_cooldowns[player] = playerCooldowns
			end

			local now = os.clock()
			local readyAt = playerCooldowns[typedId] or 0
			if now < readyAt then
				PlayerDataService.sendToast(
					player,
					string.format(
						"%s: noch %ds warten",
						GadgetConfig.GADGETS[typedId].displayName,
						math.ceil(readyAt - now)
					),
					Color3.fromRGB(255, 195, 85)
				)
				return
			end

			local ok = false
			if typedId == "GrappleHook" then
				ok = _useGrapple(player, hrp, aimPos :: Vector3)
			elseif typedId == "EmpGrenade" then
				ok = _useEmp(player, hrp, aimPos :: Vector3)
			elseif typedId == "SmokeLauncher" then
				ok = _useSmoke(player, hrp)
			elseif typedId == "HoloDecoy" then
				ok = _useHoloDecoy(player, hrp)
			elseif typedId == "MagnetDrone" then
				ok = _useMagnetDrone(player, hrp)
			end

			if ok then
				local cd = GadgetConfig.GADGETS[typedId].cooldown
				if
					typedId == "GrappleHook"
					and PlayerDataService.hasSkill(player, "Phan_Cooldown")
				then
					cd *= 0.75
				end
				playerCooldowns[typedId] = now + cd
			end
		end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_cooldowns[player] = nil
		_buyLimiter.clear(player)
		_useLimiter.clear(player)
	end)
end

return GadgetService
