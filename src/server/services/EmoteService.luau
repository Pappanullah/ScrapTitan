--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local EmoteService = {}
local _emoteLimiter = SecurityAudit.createLimiter("PlayEmote", 4, 1)

local function _findBestCore(player: Player): (string, Color3)
	local session = PlayerDataService.get(player)
	local bestName = "[TITAN] Flex-Kern"
	local bestColor = Color3.fromRGB(0, 240, 255)
	local bestPassive = -1

	if session then
		for _, core in pairs(session.socketCores) do
			if core and core.passiveCashPerSec > bestPassive then
				bestPassive = core.passiveCashPerSec
				bestName = core.name
				bestColor = core.mutationColor or Color3.fromRGB(0, 240, 255)
			end
		end
		for _, item in ipairs(session.carriedItems) do
			if item.isCore and item.passiveCashPerSec > bestPassive then
				bestPassive = item.passiveCashPerSec
				bestName = item.name
				bestColor = item.mutationColor or Color3.fromRGB(0, 240, 255)
			end
		end
	end

	return bestName, bestColor
end

function EmoteService.init(): ()
	Remotes.get("PlayEmote").OnServerEvent:Connect(function(player: Player, emoteId: unknown)
		if not _emoteLimiter.consume(player) then
			return
		end
		if
			type(emoteId) ~= "string"
			or (emoteId ~= "Stop" and not DailyRewardConfig.isValidEmoteId(emoteId))
		then
			SecurityAudit.logViolation(player, "PlayEmote", "Ungueltige Emote-ID")
			return
		end

		local bestName: string? = nil
		local bestColor: Color3? = nil
		if emoteId == "CoreFlex" then
			local n, c = _findBestCore(player)
			bestName = n
			bestColor = c
		end

		local payload: Remotes.EmotePlayPayload = {
			player = player,
			emoteId = emoteId,
			bestCoreName = bestName,
			bestCoreColor = bestColor,
		}
		Remotes.get("PlayEmote"):FireAllClients(payload)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_emoteLimiter.clear(player)
	end)
end

return EmoteService
