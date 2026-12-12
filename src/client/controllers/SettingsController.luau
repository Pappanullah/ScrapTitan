--!strict

-- O76 D: wendet gespeicherte Optionen an, auch wenn das Fenster nie geoeffnet wird.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local SettingsConfig = require(Shared:WaitForChild("config"):WaitForChild("SettingsConfig"))

local AudioEngineController = require(script.Parent:WaitForChild("AudioEngineController"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local LightingController = require(script.Parent:WaitForChild("LightingController"))

local SettingsController = {}

local _player = Players.LocalPlayer

local function _number(key: string): number
	local value = _player:GetAttribute(key)
	return if type(value) == "number" then value else SettingsConfig.DEFAULTS[key] :: number
end

local function _hideDronePart(instance: Instance): ()
	local hidden = _player:GetAttribute("HideDrone") == true
	if instance:IsA("BasePart") then
		instance.LocalTransparencyModifier = if hidden then 1 else 0
	elseif instance:IsA("ParticleEmitter") or instance:IsA("PointLight") then
		instance.Enabled = not hidden
	end
end

local function _applyDrones(): ()
	local folder = Workspace:FindFirstChild("CompanionDrones")
	if not folder then
		return
	end
	for _, instance in ipairs(folder:GetDescendants()) do
		_hideDronePart(instance)
	end
end

local APPLY: { [string]: () -> () } = {
	SfxVolume = function()
		FeedbackController.setVolumeMultiplier(_number("SfxVolume"))
	end,
	MusicVolume = function()
		AudioEngineController.setMusicVolume(_number("MusicVolume"))
	end,
	LowGfx = function()
		LightingController.setLowGfx(_player:GetAttribute("LowGfx") == true)
	end,
	HideDrone = _applyDrones,
}

-- Sofort hier anwenden und zum Speichern an den Server schicken.
function SettingsController.set(key: string, value: boolean | number | string): ()
	_player:SetAttribute(key, value)
	Remotes.get("UpdateSetting"):FireServer(key, value)
end

function SettingsController.init(): ()
	for key, apply in pairs(APPLY) do
		_player:GetAttributeChangedSignal(key):Connect(apply)
		if _player:GetAttribute(key) ~= nil then
			apply()
		end
	end

	local function watch(folder: Instance): ()
		folder.DescendantAdded:Connect(function(instance: Instance)
			task.defer(_hideDronePart, instance)
		end)
		_applyDrones()
	end
	local folder = Workspace:FindFirstChild("CompanionDrones")
	if folder then
		watch(folder)
	else
		local waiting: RBXScriptConnection
		waiting = Workspace.ChildAdded:Connect(function(child: Instance)
			if child.Name == "CompanionDrones" then
				waiting:Disconnect()
				watch(child)
			end
		end)
	end
end

return SettingsController
