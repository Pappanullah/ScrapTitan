--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type DockDefenseRig = {
	owner: Player,
	dockIndex: number,
	dockCF: CFrame,
	turretBarrel: BasePart?,
	tripLaser: BasePart?,
	vaultRings: { BasePart },
	empDisabledUntil: number,
}

local DockDefenseService = {}
local _rigs: { [Player]: DockDefenseRig } = {}
local _buyLimiter = SecurityAudit.createLimiter("BuyDockDefense", 4, 2)
local _tripCooldown: { [Player]: number } = {}

local function _getDockCFrame(dockIndex: number): CFrame
	local angle = TitanConfig.dockAngle(dockIndex)
	local pos = Vector3.new(
		math.cos(angle) * TitanConfig.DOCK_RADIUS,
		TitanConfig.DOCK_HEIGHT - 0.5,
		math.sin(angle) * TitanConfig.DOCK_RADIUS
	)
	return CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
end

local function _clearRigVisuals(player: Player): ()
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if arena then
		local old = arena:FindFirstChild("DefenseRig_" .. tostring(player.UserId))
		if old then
			old:Destroy()
		end
	end
	_rigs[player] = nil
end

function DockDefenseService.refreshDockDefenses(player: Player): ()
	_clearRigVisuals(player)
	local session = PlayerDataService.get(player)
	if not session or session.dockIndex <= 0 then
		return
	end

	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if not arena then
		return
	end

	local dockCF = _getDockCFrame(session.dockIndex)
	local folder = Instance.new("Folder")
	folder.Name = "DefenseRig_" .. tostring(player.UserId)
	folder.Parent = arena

	local rig: DockDefenseRig = {
		owner = player,
		dockIndex = session.dockIndex,
		dockCF = dockCF,
		turretBarrel = nil,
		tripLaser = nil,
		vaultRings = {},
		empDisabledUntil = 0,
	}

	if PlayerDataService.ownsDefense(player, "StunTurret") then
		local base = Instance.new("Part")
		base.Name = "TurretBase"
		base.Size = Vector3.new(2.2, 2.4, 2.2)
		base.CFrame = dockCF * CFrame.new(-8.5, 1.8, 7.5)
		base.Anchored = true
		base.Material = Enum.Material.Metal
		base.Color = Color3.fromRGB(56, 61, 71)
		base.Parent = folder
		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.Turret_StunLaser, base.CFrame, folder) then
			base.Transparency = 1
			base.CanCollide = false
		end

		local barrel = Instance.new("Part")
		barrel.Name = "TurretBarrel"
		barrel.Size = Vector3.new(0.8, 0.8, 2.6)
		barrel.CFrame = dockCF * CFrame.new(-8.5, 3.2, 6.8)
		barrel.Anchored = true
		barrel.Material = Enum.Material.Neon
		barrel.Color = Color3.fromRGB(0, 225, 255)
		barrel.Parent = folder
		rig.turretBarrel = barrel
	end

	if PlayerDataService.ownsDefense(player, "TripLaser") then
		local laser = Instance.new("Part")
		laser.Name = "TripLaserBeam"
		laser.Size = Vector3.new(18, 0.28, 0.28)
		laser.CFrame = dockCF * CFrame.new(0, 2.2, 9.5)
		laser.Anchored = true
		laser.CanCollide = false
		laser.Material = Enum.Material.Neon
		laser.Color = Color3.fromRGB(255, 45, 55)
		laser.Transparency = 0.25
		laser.Parent = folder
		rig.tripLaser = laser
		if AssetRegistry.has(AssetRegistry.NAMES.Turret_TripLaserPylon) then
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.Turret_TripLaserPylon,
				dockCF * CFrame.new(-9, 1.8, 9.5),
				folder
			)
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.Turret_TripLaserPylon,
				dockCF * CFrame.new(9, 1.8, 9.5),
				folder
			)
		end

		laser.Touched:Connect(function(hit: BasePart)
			if os.clock() < rig.empDisabledUntil then
				return
			end
			local char = hit.Parent
			if not char or not char:IsA("Model") then
				return
			end
			local intruder = Players:GetPlayerFromCharacter(char)
			if not intruder or intruder == rig.owner then
				return
			end
			local now = os.clock()
			if _tripCooldown[intruder] and now - _tripCooldown[intruder] < 2.0 then
				return
			end
			_tripCooldown[intruder] = now

			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") then
				local pushDir = (hrp.Position - rig.dockCF.Position)
				local flat = if pushDir.Magnitude > 0.1
					then Vector3.new(pushDir.X, 0, pushDir.Z).Unit
					else Vector3.new(0, 0, 1)
				hrp.AssemblyLinearVelocity = flat * 42 + Vector3.new(0, 20, 0)
			end
			PlayerDataService.sendToast(
				intruder,
				"STOLPER-LASER AUSGELÖST!",
				Color3.fromRGB(255, 65, 65)
			)
			PlayerDataService.sendToast(
				rig.owner,
				string.format("STOLPER-ALARM! %s ist auf deinem Dock!", intruder.DisplayName),
				Color3.fromRGB(255, 85, 85)
			)
		end)
	end

	if PlayerDataService.ownsDefense(player, "VaultSocket") then
		for s = 1, TitanConfig.SOCKET_COUNT do
			local xOffset = 1.5 + (s - 1) * 3.8
			local ring = Instance.new("Part")
			ring.Name = "VaultRing_" .. tostring(s)
			ring.Size = Vector3.new(3.3, 0.4, 3.3)
			ring.CFrame = dockCF * CFrame.new(xOffset, 2.4, -5.5)
			ring.Anchored = true
			ring.CanCollide = false
			ring.Material = Enum.Material.Neon
			ring.Color = Color3.fromRGB(245, 200, 65)
			ring.Parent = folder
			table.insert(rig.vaultRings, ring)
		end
	end

	_rigs[player] = rig
end

function DockDefenseService.empDisableInRadius(
	center: Vector3,
	radius: number,
	duration: number
): number
	local count = 0
	local untilTime = os.clock() + duration
	for _, rig in pairs(_rigs) do
		if (rig.dockCF.Position - center).Magnitude <= radius then
			rig.empDisabledUntil = math.max(rig.empDisabledUntil, untilTime)
			if rig.turretBarrel then
				rig.turretBarrel.Color = Color3.fromRGB(55, 60, 70)
			end
			if rig.tripLaser then
				rig.tripLaser.Transparency = 0.88
			end
			count += 1
			PlayerDataService.sendToast(
				rig.owner,
				string.format("EMP! Deine Dock-Abwehr ist %ds deaktiviert!", duration),
				Color3.fromRGB(70, 215, 255)
			)
			task.delay(duration + 0.1, function()
				if rig.owner.Parent == Players and os.clock() >= rig.empDisabledUntil then
					if rig.turretBarrel and rig.turretBarrel.Parent then
						rig.turretBarrel.Color = Color3.fromRGB(0, 225, 255)
					end
					if rig.tripLaser and rig.tripLaser.Parent then
						rig.tripLaser.Transparency = 0.25
					end
				end
			end)
		end
	end
	return count
end

function DockDefenseService.init(): ()
	Remotes.get("BuyDockDefense").OnServerEvent:Connect(function(player: Player, defenseId: unknown)
		if not FeatureFlags.DOCK_DEFENSE then
			return
		end
		if not _buyLimiter.consume(player) then
			return
		end
		if typeof(defenseId) ~= "string" or not GadgetConfig.isValidDefenseId(defenseId) then
			SecurityAudit.logViolation(player, "BuyDockDefense", "InvalidDefenseId")
			return
		end

		local typedId = defenseId :: GadgetConfig.DefenseId
		if PlayerDataService.ownsDefense(player, typedId) then
			PlayerDataService.sendToast(
				player,
				"Bereits auf deinem Dock installiert!",
				Color3.fromRGB(255, 210, 90)
			)
			return
		end

		local def = GadgetConfig.DEFENSES[typedId]
		if not PlayerDataService.spendCash(player, def.cost) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", def.cost),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end

		PlayerDataService.grantDefense(player, typedId)
		AnalyticsService.logEconomySink(player, def.cost, "DockDefense", typedId)
		DockDefenseService.refreshDockDefenses(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("%s auf Dock installiert!", def.displayName),
			Color3.fromRGB(110, 255, 145)
		)
	end)

	Players.PlayerAdded:Connect(function(player: Player)
		task.delay(1.2, function()
			if player.Parent == Players then
				DockDefenseService.refreshDockDefenses(player)
			end
		end)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		task.defer(function()
			DockDefenseService.refreshDockDefenses(player)
		end)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_clearRigVisuals(player)
		_buyLimiter.clear(player)
		_tripCooldown[player] = nil
	end)

	-- Stun-Turret Scan-Loop (alle 0.6s)
	task.spawn(function()
		while true do
			SafeLoop.step("DockDefenseService", function()
				task.wait(0.6)
				local now = os.clock()
				for owner, rig in pairs(_rigs) do
					if
						rig.turretBarrel
						and rig.turretBarrel.Parent
						and now >= rig.empDisabledUntil
					then
						local dockPos = rig.dockCF.Position
						local hasPower = PlayerDataService.hasSkill(owner, "Tyc_TurretPower")
						local turretRange = if hasPower then 28 else 22
						local slowDur = if hasPower then 3.5 else 2.0
						for _, candidate in ipairs(Players:GetPlayers()) do
							if candidate ~= owner then
								local alive, hrp = SecurityAudit.isAlive(candidate)
								if
									alive
									and hrp
									and (hrp.Position - dockPos).Magnitude <= turretRange
								then
									local hum = candidate.Character
										and candidate.Character:FindFirstChildOfClass("Humanoid")
									if hum then
										hum.WalkSpeed = 9
										task.delay(slowDur, function()
											if candidate.Parent == Players then
												CarryService.recalculateWalkSpeed(candidate)
											end
										end)
									end
									Remotes.get("GadgetVfx"):FireAllClients({
										kind = "TurretLaser",
										origin = rig.turretBarrel.Position,
										target = hrp.Position,
										color = Color3.fromRGB(0, 225, 255),
									})
									break
								end
							end
						end
					end
				end
			end)
		end
	end)
end

return DockDefenseService
