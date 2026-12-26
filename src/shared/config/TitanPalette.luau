--!strict

-- Farben der Titan-Teile. Der Server faerbt damit den Titan, die Sammlung ihre Bilder.

local TitanConfig = require(script.Parent:WaitForChild("TitanConfig"))

local TitanPalette = {}

-- etwas dunkler als im Entwurf, weil Licht und Bloom im Spiel aufhellen
TitanPalette.CREAM = Color3.fromRGB(216, 205, 180)
local NAVY = Color3.fromRGB(74, 82, 102)
local DARK = Color3.fromRGB(44, 48, 58)
local ORANGE = Color3.fromRGB(255, 138, 31)
local GOLD = Color3.fromRGB(224, 168, 60)
local GLOW = Color3.fromRGB(255, 200, 61)

-- Schluessel = Endung der Mesh-Namen nach "__"
function TitanPalette.get(classDef: TitanConfig.TitanClassDef): { [string]: Color3 }
	if classDef.rig == "Krake" then
		return {
			rost = Color3.fromRGB(226, 104, 30),
			rostdunkel = Color3.fromRGB(176, 70, 30),
			gelb = Color3.fromRGB(240, 190, 30),
			dark = Color3.fromRGB(38, 48, 78),
			stahl = Color3.fromRGB(135, 146, 166),
			weiss = Color3.fromRGB(228, 224, 210),
			glow = GLOW,
		}
	end
	local colors = {
		cream = TitanPalette.CREAM,
		navy = NAVY,
		dark = DARK,
		orange = ORANGE,
		gold = GOLD,
		glow = GLOW,
	}
	if classDef.tier >= 2 then
		colors.cream = TitanPalette.CREAM:Lerp(classDef.accentColor, 0.28)
		colors.navy = classDef.frameColor:Lerp(NAVY, 0.3)
		colors.orange = classDef.accentColor
		colors.glow = classDef.accentColor
	end
	return colors
end

return TitanPalette
