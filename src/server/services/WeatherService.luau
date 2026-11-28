--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local WeatherService = {}

type WeatherId = "IndustrialSunset" | "NeonSmogNight" | "IonStorm"

type WeatherDef = {
	weatherId: WeatherId,
	displayName: string,
	feedColor: Color3,
}

local CYCLE_INTERVAL_SECONDS = 300

local WEATHER_CYCLE: { WeatherDef } = {
	{
		weatherId = "IndustrialSunset",
		displayName = "Industrie-Abendrot",
		feedColor = Color3.fromRGB(255, 165, 90),
	},
	{
		weatherId = "NeonSmogNight",
		displayName = "Neon-Smog Nacht",
		feedColor = Color3.fromRGB(110, 225, 255),
	},
	{
		weatherId = "IonStorm",
		displayName = "Ionen-Sturm",
		feedColor = Color3.fromRGB(165, 130, 255),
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

local function _broadcastWeather(announceFeed: boolean): ()
	local def = _getCurrentWeather()
	Remotes.get("WeatherState"):FireAllClients(_buildWeatherPayload(def))

	if announceFeed then
		local feedPayload: Remotes.ActionFeedPayload = {
			text = "WETTERWECHSEL: " .. def.displayName,
			color = def.feedColor,
		}
		Remotes.get("ActionFeed"):FireAllClients(feedPayload)
	end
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
			task.wait(CYCLE_INTERVAL_SECONDS)
			_currentIndex = (_currentIndex % #WEATHER_CYCLE) + 1
			_broadcastWeather(true)
		end
	end)
end

return WeatherService
