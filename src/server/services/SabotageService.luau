--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local BountyService = require(script.Parent:WaitForChild("BountyService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local QuestService = require(script.Parent:WaitForChild("QuestService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local SabotageService = {}
local _snatchLimiter = SecurityAudit.createLimiter("MagnetSnatch", 3, 1)

function SabotageService.init(): ()
	Remotes.get("MagnetSnatch").OnServerEvent
		:Connect(function(attacker: Player, targetUserId: unknown)
			if not FeatureFlags.SABOTAGE then
				return
			end
			if not _snatchLimiter.consume(attacker) then
				return
			end

			local attackerSession = PlayerDataService.get(attacker)
			if not attackerSession then
				return
			end

			local now = os.clock()
			if now < attackerSession.snatchCooldownUntil then
				local rem = math.ceil(attackerSession.snatchCooldownUntil - now)
				PlayerDataService.sendToast(
					attacker,
					string.format("Magnet-Haken: noch %ds warten", rem),
					Color3.fromRGB(255, 195, 85)
				)
				return
			end

			if not SecurityAudit.isValidFiniteNumber(targetUserId, 1, nil) then
				SecurityAudit.logViolation(attacker, "MagnetSnatch", "InvalidTargetUserId")
				return
			end

			local victim = Players:GetPlayerByUserId(math.floor(targetUserId))
			if not victim or victim == attacker then
				return
			end

			if not PlayerDataService.isCarryingCore(victim) then
				PlayerDataService.sendToast(
					attacker,
					"Ziel trägt keinen Kern!",
					Color3.fromRGB(255, 195, 85)
				)
				return
			end

			local attackerChar = attacker.Character
			local victimChar = victim.Character
			local attackerHrp = if attackerChar
				then attackerChar:FindFirstChild("HumanoidRootPart")
				else nil
			local victimHrp = if victimChar
				then victimChar:FindFirstChild("HumanoidRootPart")
				else nil
			local attackerHum = if attackerChar
				then attackerChar:FindFirstChildOfClass("Humanoid")
				else nil
			local victimHum = if victimChar
				then victimChar:FindFirstChildOfClass("Humanoid")
				else nil

			if
				not attackerHrp
				or not attackerHrp:IsA("BasePart")
				or not victimHrp
				or not victimHrp:IsA("BasePart")
				or not attackerHum
				or attackerHum.Health <= 0
				or not victimHum
				or victimHum.Health <= 0
			then
				return
			end

			local delta = victimHrp.Position - attackerHrp.Position
			if delta.Magnitude > TitanConfig.MAGNET_SNATCH_REACH + 4 then
				PlayerDataService.sendToast(
					attacker,
					"Zu weit weg für Magnet-Haken!",
					Color3.fromRGB(255, 120, 100)
				)
				return
			end

			-- Rauchwolken-Schutz: Wenn Opfer in aktivem Rauch steht, verliert Angreifer Zielerfassung
			local gadgetsFolder = Workspace:FindFirstChild("ActiveGadgets")
			if gadgetsFolder then
				for _, obj in ipairs(gadgetsFolder:GetChildren()) do
					if obj:IsA("BasePart") and obj:GetAttribute("IsSmokeCloud") == true then
						local r = (obj:GetAttribute("SmokeRadius") :: number?) or 18
						if (victimHrp.Position - obj.Position).Magnitude <= r then
							PlayerDataService.sendToast(
								attacker,
								"Ziel im Rauch verborgen!",
								Color3.fromRGB(185, 195, 210)
							)
							return
						end
					end
				end
			end

			-- Sichtlinien-Check
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { attackerChar :: Instance, victimChar :: Instance }
			local rayHit = Workspace:Raycast(attackerHrp.Position, delta, params)
			if rayHit then
				PlayerDataService.sendToast(
					attacker,
					"Keine freie Sichtlinie!",
					Color3.fromRGB(255, 120, 100)
				)
				return
			end

			local victimSession = PlayerDataService.get(victim)
			if not victimSession then
				return
			end

			if now < victimSession.snatchImmuneUntil then
				PlayerDataService.sendToast(
					attacker,
					"Ziel hat noch Rück-Klau-Immunität (2s)!",
					Color3.fromRGB(255, 200, 90)
				)
				return
			end

			local okLock, stolen = SecurityAudit.withTransferLock(victim, function()
				return CarryService.transferCoreAtomic(victim, attacker)
			end)
			if not okLock or not stolen then
				return
			end

			BountyService.claimBounty(attacker, victim)

			local snatchCd = TitanConfig.MAGNET_SNATCH_COOLDOWN
			if PlayerDataService.hasSkill(attacker, "Phan_Cooldown") then
				snatchCd *= 0.75
			end
			attackerSession.snatchCooldownUntil = now + snatchCd
			attackerSession.snatchImmuneUntil = now + TitanConfig.SNATCH_IMMUNITY_DURATION

			-- Kleiner EMP-Schubser für das Opfer
			if delta.Magnitude > 0.1 then
				victimHrp.AssemblyLinearVelocity = delta.Unit * 28 + Vector3.new(0, 14, 0)
			end

			QuestService.recordProgress(attacker, "StealCore1", 1)
			PlayerDataService.sync(attacker)
			Remotes.get("MagnetBeamVfx"):FireAllClients({
				attacker = attacker,
				victim = victim,
			})
			Remotes.get("SabotageFeedback"):FireClient(attacker, {
				cooldownUntil = attackerSession.snatchCooldownUntil,
			})
			PlayerDataService.sendToast(
				attacker,
				string.format("MAGNET-KLAU! Du hast %s den Kern entrissen!", victim.DisplayName),
				Color3.fromRGB(0, 240, 255)
			)
			PlayerDataService.sendToast(
				victim,
				string.format("%s hat dir den Kern per Magnet-Haken geklaut!", attacker.DisplayName),
				Color3.fromRGB(255, 65, 65)
			)
		end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_snatchLimiter.clear(player)
	end)
end

return SabotageService
