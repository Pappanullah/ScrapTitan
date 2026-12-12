--!strict

-- O76 D: zeigt die Oberflaeche auf Englisch. Bei Deutsch haengt hier nichts an den Texten.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Translations = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config"):WaitForChild("Translations")
)

local LanguageController = {}

type Watch = { source: string, shown: string, connection: RBXScriptConnection }

local _player = Players.LocalPlayer
local _watched: { [Instance]: { [string]: Watch } } = {}
local _connections: { RBXScriptConnection } = {}
local _english = false

-- "de" oder "en": erst die gespeicherte Wahl, sonst die Roblox-Sprache
function LanguageController.current(): string
	local saved = _player:GetAttribute("Language")
	if saved == "de" or saved == "en" then
		return saved
	end
	return if string.sub(LocalizationService.RobloxLocaleId, 1, 2) == "de" then "de" else "en"
end

local function _watchProperty(instance: Instance, property: string): ()
	local entries = _watched[instance]
	if not entries then
		entries = {}
		_watched[instance] = entries
		instance.Destroying:Once(function()
			local gone = _watched[instance]
			if gone then
				for _, watch in pairs(gone) do
					watch.connection:Disconnect()
				end
				_watched[instance] = nil
			end
		end)
	end
	if entries[property] then
		return
	end

	local object = instance :: any
	local watch: Watch
	local function apply(): ()
		local value: string = object[property]
		if value == watch.shown then
			return
		end
		watch.source = value
		watch.shown = Translations.toEnglish(value)
		if watch.shown ~= value then
			object[property] = watch.shown
		end
	end
	watch = {
		source = "",
		shown = "",
		connection = instance:GetPropertyChangedSignal(property):Connect(apply),
	}
	entries[property] = watch
	apply()
end

local function _watch(instance: Instance): ()
	if instance:IsA("TextLabel") or instance:IsA("TextButton") then
		_watchProperty(instance, "Text")
	elseif instance:IsA("TextBox") then
		_watchProperty(instance, "PlaceholderText")
	elseif instance:IsA("ProximityPrompt") then
		_watchProperty(instance, "ActionText")
		_watchProperty(instance, "ObjectText")
	end
end

local function _start(root: Instance): ()
	table.insert(
		_connections,
		root.DescendantAdded:Connect(function(instance: Instance)
			task.defer(_watch, instance)
		end)
	)
	for _, instance in ipairs(root:GetDescendants()) do
		_watch(instance)
	end
end

local function _stop(): ()
	for _, connection in _connections do
		connection:Disconnect()
	end
	table.clear(_connections)
	for instance, entries in pairs(_watched) do
		for property, watch in pairs(entries) do
			watch.connection:Disconnect()
			local object = instance :: any
			if object[property] == watch.shown then
				object[property] = watch.source
			end
		end
	end
	table.clear(_watched)
end

local function _refresh(): ()
	local english = LanguageController.current() == "en"
	if english == _english then
		return
	end
	_english = english
	if english then
		_start(_player:WaitForChild("PlayerGui"))
		_start(Workspace)
	else
		_stop()
	end
end

function LanguageController.init(): ()
	_player:GetAttributeChangedSignal("Language"):Connect(_refresh)
	task.spawn(_refresh)
end

return LanguageController
