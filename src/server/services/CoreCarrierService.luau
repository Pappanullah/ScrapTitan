--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local CoreCarrierService = {}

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

function CoreCarrierService.refreshCoreCarriers(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		_syncCarrierHighlight(player)
	end
end

local function _watch(player: Player): ()
	player.CharacterAdded:Connect(function()
		task.defer(function()
			_syncCarrierHighlight(player)
		end)
	end)
end

function CoreCarrierService.init(): ()
	Players.PlayerAdded:Connect(_watch)
	for _, player in ipairs(Players:GetPlayers()) do
		_watch(player)
	end
end

return CoreCarrierService
