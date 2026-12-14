--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local CoreAlarmService = {}

local ALARM_MAX_SECONDS = 30
local _alarmActive = false
local _alarmToken = 0
local _onAlarmChanged: ((boolean, number?) -> ())? = nil

local function _getCarrierUserIds(): { number }
	local ids: { number } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if PlayerDataService.isCarryingCore(player) then
			table.insert(ids, player.UserId)
		end
	end
	return ids
end

local function _syncCarrierHighlight(player: Player): ()
	local character = player.Character
	if not character then
		return
	end

	local existing = character:FindFirstChild("CoreCarrierHighlight")
	if PlayerDataService.isCarryingCore(player) then
		if not existing then
			local h = Instance.new("Highlight")
			h.Name = "CoreCarrierHighlight"
			-- ohne Raubzuege muss niemand den Traeger durch Waende sehen
			h.DepthMode = if FeatureFlags.DOCK_DEFENSE
				then Enum.HighlightDepthMode.AlwaysOnTop
				else Enum.HighlightDepthMode.Occluded
			h.FillColor = Color3.fromRGB(0, 235, 255)
			h.FillTransparency = if FeatureFlags.DOCK_DEFENSE then 0.55 else 0.92
			h.OutlineColor = if FeatureFlags.DOCK_DEFENSE
				then Color3.fromRGB(255, 65, 65)
				else Color3.fromRGB(255, 200, 40)
			h.OutlineTransparency = 0
			h.Parent = character
		end
	elseif existing then
		existing:Destroy()
	end
end

local function _broadcastAlarmState(): ()
	local payload: Remotes.CoreAlarmPayload = {
		active = _alarmActive,
		carrierUserIds = _getCarrierUserIds(),
	}
	Remotes.get("CoreAlarmState"):FireAllClients(payload)
end

function CoreAlarmService.setOnAlarmChanged(fn: (boolean, number?) -> ()): ()
	_onAlarmChanged = fn
end

function CoreAlarmService.isAlarmActive(): boolean
	return _alarmActive
end

function CoreAlarmService.refreshCoreCarriers(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		_syncCarrierHighlight(player)
	end
	_broadcastAlarmState()
end

function CoreAlarmService.startAlarm(anomalySpeed: number?): ()
	if _alarmActive or not FeatureFlags.CORE_ALARM then
		return
	end
	_alarmActive = true
	_alarmToken += 1
	local token = _alarmToken
	task.delay(ALARM_MAX_SECONDS, function()
		if token == _alarmToken then
			CoreAlarmService.stopAlarm()
		end
	end)
	if _onAlarmChanged then
		_onAlarmChanged(true, anomalySpeed)
	end
	CoreAlarmService.refreshCoreCarriers()
end

function CoreAlarmService.stopAlarm(): ()
	if not _alarmActive then
		return
	end
	_alarmActive = false
	if _onAlarmChanged then
		_onAlarmChanged(false, nil)
	end
	CoreAlarmService.refreshCoreCarriers()
end

function CoreAlarmService.init(): ()
	Players.PlayerAdded:Connect(function(player: Player)
		player.CharacterAdded:Connect(function()
			task.defer(function()
				_syncCarrierHighlight(player)
			end)
		end)
		task.defer(function()
			local payload: Remotes.CoreAlarmPayload = {
				active = _alarmActive,
				carrierUserIds = _getCarrierUserIds(),
			}
			Remotes.get("CoreAlarmState"):FireClient(player, payload)
		end)
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(function()
			task.defer(function()
				_syncCarrierHighlight(player)
			end)
		end)
	end
end

return CoreAlarmService
