--!strict
-- O77 Gebiet 1 "Schrotthafen": Massstab fuer alle weiteren Gebiete.
-- Mitte (0, 0.75, -520), Radius 150, Pier von der Heimatinsel (z = -165) dorthin.
-- Nur Optik und Markierungen; die Spiellogik kommt spaeter.

local HafenGrund = require(script.Parent:WaitForChild("HafenGrund"))
local HafenPier = require(script.Parent:WaitForChild("HafenPier"))
local HafenKraene = require(script.Parent:WaitForChild("HafenKraene"))
local HafenBauten = require(script.Parent:WaitForChild("HafenBauten"))
local HafenSee = require(script.Parent:WaitForChild("HafenSee"))
local HafenKram = require(script.Parent:WaitForChild("HafenKram"))
local HafenSpiel = require(script.Parent:WaitForChild("HafenSpiel"))

local Schrotthafen = {}

function Schrotthafen.build(parent: Instance): Folder
	local area = Instance.new("Folder")
	area.Name = "Schrotthafen"
	HafenGrund.build(area)
	HafenPier.build(area)
	HafenKraene.build(area)
	HafenBauten.build(area)
	HafenSee.build(area)
	HafenKram.build(area)
	HafenSpiel.build(area)
	-- kleine Deko braucht keinen Schatten (schwache Handys)
	for _, instance in area:GetDescendants() do
		if instance:IsA("BasePart") then
			local size = instance.Size
			if math.max(size.X, size.Y, size.Z) < 3 then
				instance.CastShadow = false
			end
		end
	end
	area.Parent = parent
	return area
end

return Schrotthafen
