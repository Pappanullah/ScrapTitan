--!strict
-- O76 P3: die Stationen rund um den Startplatz. Jede hat eine eigene Form und Farbe.
-- "OpensWindow" liest der Client und haengt selbst den Oeffnen-Knopf an.

local Kit = require(script.Parent:WaitForChild("StationKit"))

local HubBuilder = {}

-- Grundplatte mit Blick zum Startplatz; liefert das Teil, an dem Knopf und Schild haengen
local function _station(
	island: Folder,
	name: string,
	position: Vector3,
	color: Color3,
	text: string,
	window: string?
): (Folder, CFrame)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = island

	local facing = CFrame.lookAt(position, Vector3.new(0, position.Y, 100))
	Kit.disc(folder, "Base", 9, 0.4, position, position.Y + 0.4, color)

	local pad =
		Kit.part(folder, "StationPad", Vector3.new(4, 1, 4), facing * CFrame.new(0, 3, -5), color)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	if window then
		pad:SetAttribute("OpensWindow", window)
		pad:SetAttribute("StationTitle", text)
	end
	Kit.sign(pad, text, color, 8, 70)

	return folder, facing
end

local function _forge(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "Forge", at, Kit.ORANGE, "⚙ SCHMIEDE", "Shop")
	local function box(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		return Kit.part(folder, name, size, cf * offset, color)
	end
	box("AnvilFoot", Vector3.new(2.4, 2, 2), CFrame.new(0, 1.4, 0), Kit.OUTLINE)
	box("AnvilTop", Vector3.new(5.5, 1.2, 2.6), CFrame.new(0, 3, 0), Kit.METAL)
	box("Oven", Vector3.new(6, 6, 4), CFrame.new(-3.5, 3.4, 4), Kit.ORANGE)
	box("Chimney", Vector3.new(2.2, 8, 2.2), CFrame.new(-3.5, 10.4, 4), Kit.OUTLINE)
	box("HammerPost", Vector3.new(1.2, 10, 1.2), CFrame.new(4.5, 5.4, 3), Kit.WOOD)
	box("HammerHead", Vector3.new(5, 3, 3), CFrame.new(4.5, 11.4, 3), Kit.METAL)
end

local function _droneGarage(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "DroneGarage", at, Kit.BLUE, "◈ DROHNEN", "DroneFusion")
	local function box(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		return Kit.part(folder, name, size, cf * offset, color)
	end
	box("Back", Vector3.new(12, 7, 1), CFrame.new(0, 3.9, 5), Kit.BLUE)
	box("PillarLeft", Vector3.new(1, 7, 1), CFrame.new(-5.5, 3.9, -1), Kit.METAL)
	box("PillarRight", Vector3.new(1, 7, 1), CFrame.new(5.5, 3.9, -1), Kit.METAL)
	box("Roof", Vector3.new(13, 1, 8), CFrame.new(0, 7.9, 2), Kit.LIGHT)
	box("DroneBody", Vector3.new(3, 1.4, 3), CFrame.new(0, 11, 1), Kit.OUTLINE)
	for _, offset in ipairs({
		Vector3.new(-2.6, 0, -2.6),
		Vector3.new(2.6, 0, -2.6),
		Vector3.new(-2.6, 0, 2.6),
		Vector3.new(2.6, 0, 2.6),
	}) do
		local center = (cf * CFrame.new(Vector3.new(0, 11.6, 1) + offset)).Position
		Kit.disc(folder, "Rotor", 1.6, 0.3, center, center.Y, Kit.BLUE)
	end
end

local function _collection(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "Collection", at, Kit.WOOD, "★ SAMMLUNG", "Index")
	local function box(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		return Kit.part(folder, name, size, cf * offset, color)
	end
	box("Shelf", Vector3.new(13, 1, 3), CFrame.new(0, 2.4, 3), Kit.WOOD)
	box("LegLeft", Vector3.new(1, 2, 3), CFrame.new(-6, 1.4, 3), Kit.WOOD)
	box("LegRight", Vector3.new(1, 2, 3), CFrame.new(6, 1.4, 3), Kit.WOOD)
	box("Board", Vector3.new(13, 6, 0.6), CFrame.new(0, 5.9, 4.6), Kit.LIGHT)
	local turned = CFrame.Angles(math.rad(45), math.rad(45), 0)
	box("TrophyGold", Vector3.new(2, 2, 2), CFrame.new(-4, 4.6, 3) * turned, Kit.ORANGE)
	box("TrophyBlue", Vector3.new(2.6, 2.6, 2.6), CFrame.new(0, 5, 3) * turned, Kit.BLUE)
	box("TrophyGreen", Vector3.new(2, 2, 2), CFrame.new(4, 4.6, 3) * turned, Kit.MONEY)
end

local function _friends(island: Folder, at: Vector3): ()
	local folder, cf = _station(island, "Friends", at, Kit.LIGHT, "◆ FREUNDE", "Invite")
	local function box(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		return Kit.part(folder, name, size, cf * offset, color)
	end
	box("BenchBack", Vector3.new(9, 1, 2.4), CFrame.new(0, 1.9, 4), Kit.WOOD)
	box("BenchLeft", Vector3.new(2.4, 1, 7), CFrame.new(-5.5, 1.9, 0), Kit.WOOD)
	box("Pole", Vector3.new(0.8, 9, 0.8), CFrame.new(0, 4.9, 2), Kit.METAL)
	for level, radius in ipairs({ 7, 5, 2.5 }) do
		local center = (cf * CFrame.new(0, 9 + level * 0.9, 2)).Position
		local color = if level % 2 == 1 then Kit.ORANGE else Kit.LIGHT
		Kit.disc(folder, "Umbrella", radius, 0.9, center, center.Y, color)
	end
end

local function _catapult(island: Folder, at: Vector3, onTouch: (BasePart) -> ()): ()
	local folder = Instance.new("Folder")
	folder.Name = "Catapult"
	folder.Parent = island

	Kit.disc(folder, "Base", 7, 1, at, at.Y + 1, Kit.BLUE)
	local cf = CFrame.lookAt(at, Vector3.new(0, at.Y, 0))
	local arm = Kit.part(
		folder,
		"Arm",
		Vector3.new(2, 1.2, 12),
		cf * CFrame.new(0, 4, 4) * CFrame.Angles(math.rad(28), 0, 0),
		Kit.WOOD
	)
	arm.CanCollide = false
	Kit.part(folder, "Axle", Vector3.new(8, 1.4, 1.4), cf * CFrame.new(0, 3.4, 3), Kit.METAL).CanCollide =
		false
	for _, side in ipairs({ -3.6, 3.6 }) do
		Kit.part(
			folder,
			"Support",
			Vector3.new(1.2, 3, 2),
			cf * CFrame.new(side, 2.4, 3),
			Kit.METAL
		).CanCollide =
			false
	end

	local pad =
		Kit.part(folder, "LaunchPad", Vector3.new(8, 4, 8), cf * CFrame.new(0, 3, -1), Kit.BLUE)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	pad.Touched:Connect(onTouch)
	Kit.sign(pad, "⚡ KATAPULT", Kit.BLUE, 7, 90)
end

function HubBuilder.build(island: Folder, top: number, onCatapultTouch: (BasePart) -> ()): ()
	_forge(island, Vector3.new(-30, top, 68))
	_droneGarage(island, Vector3.new(40, top, 98))
	_collection(island, Vector3.new(-30, top, 120))
	_friends(island, Vector3.new(28, top, 128))
	_catapult(island, Vector3.new(-20, top, 48), onCatapultTouch)
end

return HubBuilder
