--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local WeatherService = {}

type WeatherId = "IndustrialSunset" | "NeonSmogNight" | "IonStorm"
export type WeatherSynergyMode = "None" | "IonStorm" | "AcidRain" | "SolarEclipse"

type WeatherDef = {
	weatherId: WeatherId,
	displayName: string,
	feedColor: Color3,
	synergyMode: WeatherSynergyMode,
}

type SynergyDef = {
	damageMult: number,
	cashMult: number,
	bonusText: string,
}

local CYCLE_INTERVAL_SECONDS = 300

local WEATHER_SYNERGY_DEFS: { [WeatherSynergyMode]: SynergyDef } = {
	None = {
		damageMult = 1.0,
		cashMult = 1.0,
		bonusText = "STANDARDBETRIEB (1.0×)",
	},
	IonStorm = {
		damageMult = 1.15,
		cashMult = 1.0,
		bonusText = string.format("⚡ +%d%% TITAN-SCHADEN", 15),
	},
	AcidRain = {
		damageMult = 1.0,
		cashMult = 1.15,
		bonusText = string.format("◆ +%d%% SALVAGE-CASH", 15),
	},
	SolarEclipse = {
		damageMult = 1.20,
		cashMult = 1.0,
		bonusText = string.format("★ +%d%% TITAN-SCHADEN", 20),
	},
}

local WEATHER_CYCLE: { WeatherDef } = {
	{
		weatherId = "IndustrialSunset",
		displayName = "Industrie-Abendrot",
		feedColor = Color3.fromRGB(255, 165, 90),
		synergyMode = "None",
	},
	{
		weatherId = "NeonSmogNight",
		displayName = "Neon-Smog Nacht",
		feedColor = Color3.fromRGB(110, 225, 255),
		synergyMode = "AcidRain",
	},
	{
		weatherId = "IonStorm",
		displayName = "Ionen-Sturm",
		feedColor = Color3.fromRGB(165, 130, 255),
		synergyMode = "IonStorm",
	},
}

local _initialized = false
local _currentIndex = 1

local function _getCurrentWeather(): WeatherDef
	return WEATHER_CYCLE[_currentIndex]
end

local function _buildWeatherPayload(def: WeatherDef): Remotes.WeatherStatePayload
	return {
		weatherId = def.weatherId,
		displayName = def.displayName,
	}
end

local function _resolveSynergyMode(mode: string): WeatherSynergyMode
	if mode == "IonStorm" or mode == "AcidRain" or mode == "SolarEclipse" or mode == "None" then
		return mode
	end
	return "None"
end

local function _applySynergyMode(mode: string): ()
	local resolved = _resolveSynergyMode(mode)
	local def = WEATHER_SYNERGY_DEFS[resolved]
	Workspace:SetAttribute("WeatherSynergyMode", resolved)
	Workspace:SetAttribute("WeatherDamageMult", def.damageMult)
	Workspace:SetAttribute("WeatherCashMult", def.cashMult)

	local setSensor = (WorldBuilderService :: any).setWeatherSensorState
	if type(setSensor) == "function" then
		setSensor(resolved, def.bonusText)
	end
end

local function _broadcastWeather(announceFeed: boolean): ()
	local def = _getCurrentWeather()
	_applySynergyMode(def.synergyMode)
	Remotes.get("WeatherState"):FireAllClients(_buildWeatherPayload(def))

	if announceFeed then
		local feedPayload: Remotes.ActionFeedPayload = {
			text = "WETTERWECHSEL: " .. def.displayName,
			color = def.feedColor,
		}
		Remotes.get("ActionFeed"):FireAllClients(feedPayload)
	end
end

function WeatherService.setWeatherSynergyForTest(mode: string): ()
	_applySynergyMode(mode)
end

function WeatherService.resetWeatherSynergyState(): ()
	_applySynergyMode("None")
end

function WeatherService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	Players.PlayerAdded:Connect(function(player: Player)
		local def = _getCurrentWeather()
		Remotes.get("WeatherState"):FireClient(player, _buildWeatherPayload(def))
	end)

	_broadcastWeather(false)

	task.spawn(function()
		while true do
			SafeLoop.step("WeatherService", function()
				task.wait(CYCLE_INTERVAL_SECONDS)
				_currentIndex = (_currentIndex % #WEATHER_CYCLE) + 1
				_broadcastWeather(true)
			end)
		end
	end)
end

return WeatherService
