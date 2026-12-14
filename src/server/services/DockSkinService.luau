--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DockSkinConfig = require(Shared:WaitForChild("config"):WaitForChild("DockSkinConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local DockSkinService = {}

local _limiter = SecurityAudit.createLimiter("BuyOrEquipDockSkin", 4, 1)

local function _recolorPart(parent: Instance, name: string, color: Color3): ()
	local part = parent:FindFirstChild(name)
	if part and part:IsA("BasePart") then
		part.Color = color
	end
end

function DockSkinService.applySkin(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session or session.dockIndex <= 0 then
		return
	end

	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if not arena then
		return
	end

	local dockModel = arena:FindFirstChild("Dock_" .. tostring(session.dockIndex))
	if not dockModel then
		return
	end

	local def = DockSkinConfig.get(session.profile.equippedDockSkin) or DockSkinConfig.LIST[1]
	if not def then
		return
	end

	_recolorPart(dockModel, "Platform", def.platformColor)
	_recolorPart(dockModel, "CraneMast", def.craneColor)
	_recolorPart(dockModel, "CraneBoom", def.craneColor)
	_recolorPart(dockModel, "SpawnPad", def.accentColor)
end

function DockSkinService.init(): ()
	Remotes.get("BuyOrEquipDockSkin").OnServerEvent
		:Connect(function(player: Player, skinId: unknown)
			if not _limiter.consume(player) then
				return
			end

			if not SecurityAudit.isValidString(skinId, 64) then
				SecurityAudit.logViolation(player, "BuyOrEquipDockSkin", "InvalidSkinId")
				return
			end

			local id = skinId :: string
			local def = DockSkinConfig.get(id)
			if not def then
				SecurityAudit.logViolation(player, "BuyOrEquipDockSkin", "UnknownSkinId")
				return
			end

			local session = PlayerDataService.get(player)
			if not session then
				return
			end

			local isOwned = session.profile.ownedDockSkins[id] == true or def.cost <= 0
			if not isOwned then
				if not PlayerDataService.spendCash(player, def.cost) then
					PlayerDataService.sendToast(
						player,
						string.format("Du brauchst $%d. Verkauf mehr Schrott!", def.cost),
						Color3.fromRGB(255, 100, 100)
					)
					return
				end
				AnalyticsService.logEconomySink(player, def.cost, "DockSkin", id)
				session.profile.ownedDockSkins[id] = true
			end

			session.profile.equippedDockSkin = id
			DockSkinService.applySkin(player)
			PlayerDataService.sync(player)
			DataService.savePlayer(player)
			PlayerDataService.sendToast(
				player,
				string.format("Dock-Farbe an: %s!", def.name),
				def.accentColor
			)
		end)

	Players.PlayerAdded:Connect(function(player: Player)
		task.delay(2, function()
			if player.Parent then
				DockSkinService.applySkin(player)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return DockSkinService
