--!strict

-- O76 D: Optionen, die im Spielstand gespeichert werden. Der Name ist zugleich das Spieler-Attribut.

local SettingsConfig = {}

SettingsConfig.DEFAULTS = {
	MuteAudio = false,
	SfxVolume = 1,
	MusicVolume = 1,
	LowGfx = false,
	DisableCameraShake = false,
	HideDamageNumbers = false,
	HideDrone = false,
	ReducedMotion = false,
} :: { [string]: boolean | number }

-- Gibt den gueltigen Wert zurueck oder nil, wenn Schluessel oder Art nicht passen.
function SettingsConfig.clean(key: unknown, value: unknown): (boolean | number)?
	if type(key) ~= "string" then
		return nil
	end
	local default = SettingsConfig.DEFAULTS[key]
	if default == nil or type(value) ~= type(default) then
		return nil
	end
	if type(value) == "number" then
		if value ~= value then
			return nil
		end
		return math.clamp(math.floor(value * 100 + 0.5) / 100, 0, 1)
	end
	return value :: boolean
end

return SettingsConfig
