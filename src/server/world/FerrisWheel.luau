--!strict
-- Riesenrad auf der Schrottinsel: von weitem sichtbar, zum Mitfahren.
-- Der Server baut nur; Drehen (SceneryController) und Mitfahren (FerrisRide) macht jedes Geraet selbst.

local CollectionService = game:GetService("CollectionService")

local Scenery = require(script.Parent:WaitForChild("SceneryKit"))

local FerrisWheel = {}

-- Standort (auch IslandDecor haelt ihn frei)
FerrisWheel.X = -97
FerrisWheel.Z = -56

local RADIUS = 28
local HUB_HEIGHT = 34.4
local HANG = 2.6 -- Gondelmitte haengt so weit unter dem Radkranz
local DEGREES_PER_SECOND = 9 -- eine Runde in 40 Sekunden
local GONDOLAS = 8
local SEGMENTS = 24

local RED = Color3.fromRGB(235, 66, 74)
local WHITE = Color3.fromRGB(255, 255, 255)
local YELLOW = Color3.fromRGB(255, 208, 56)
local BLUE = Color3.fromRGB(56, 140, 255)
local DARK = Color3.fromRGB(44, 52, 82)
local COLORS = { RED, YELLOW, BLUE, Color3.fromRGB(70, 206, 110) }

local function _part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Scenery.deco(parent, name, size, cf, color)
	part.CanCollide = false
	return part
end

-- Balken von a nach b
local function _beam(
	parent: Instance,
	name: string,
	a: Vector3,
	b: Vector3,
	thick: number,
	color: Color3
): Part
	return _part(
		parent,
		name,
		Vector3.new(thick, thick, (b - a).Magnitude),
		CFrame.lookAt((a + b) / 2, b),
		color
	)
end

local function _model(parent: Instance, name: string, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = pivot
	-- Wahrzeichen: darf beim Streaming nie fehlen
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = parent
	return model
end

local function _gondola(parent: Instance, at: CFrame, color: Color3): Model
	local model = _model(parent, "Gondel", at)
	local function add(name: string, size: Vector3, offset: Vector3, tone: Color3)
		_part(model, name, size, at * CFrame.new(offset), tone)
	end
	add("Boden", Vector3.new(6, 0.6, 4.6), Vector3.new(0, -2.2, 0), color)
	add("Rueckwand", Vector3.new(6, 2.4, 0.4), Vector3.new(0, -0.8, 2.3), color)
	for _, side in { -1, 1 } do
		add("Seite", Vector3.new(0.4, 2.4, 4.6), Vector3.new(side * 3, -0.8, 0), color)
		add("Stange", Vector3.new(0.3, 3, 0.3), Vector3.new(side * 2.8, 1.8, 2.1), WHITE)
	end
	add("Dach", Vector3.new(6.8, 0.6, 5.2), Vector3.new(0, 3.5, 0), WHITE)
	add("Aufhaengung", Vector3.new(0.5, 1.6, 0.5), Vector3.new(0, 4.4, 0), DARK)
	return model
end

local function _sign(anchor: BasePart): ()
	local gui = Instance.new("BillboardGui")
	gui.Name = "FerrisSign"
	gui.Size = UDim2.fromScale(16, 4)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.8, 0)
	gui.MaxDistance = 220
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = YELLOW
	label.TextStrokeColor3 = DARK
	label.TextStrokeTransparency = 0
	label.Text = "RIESENRAD"
	label.Parent = gui
	gui.Parent = anchor
end

function FerrisWheel.build(folder: Instance, top: number): ()
	local ground = Vector3.new(FerrisWheel.X, top, FerrisWheel.Z)
	local hubAt = ground + Vector3.new(0, HUB_HEIGHT, 0)
	-- Radflaeche zeigt zur Inselmitte
	local hub = CFrame.lookAt(hubAt, Vector3.new(0, hubAt.Y, 0))
	local right, up, back = hub.RightVector, Vector3.yAxis, -hub.LookVector

	local root = Instance.new("Folder")
	root.Name = "Riesenrad"
	root.Parent = folder

	-- Gestell: zwei A-Boecke vor und hinter dem Rad
	for _, depth in { -5.5, 5.5 } do
		local apex = hubAt + back * depth
		for _, side in { -1, 1 } do
			local foot = ground + right * (side * 17) + back * depth
			_beam(root, "Bein", foot, apex, 1.8, BLUE)
			local shoe = _part(root, "Fuss", Vector3.new(4, 1.4, 4), CFrame.new(foot), DARK)
			shoe.CanCollide = true
		end
	end
	_beam(root, "Achse", hubAt - back * 6.5, hubAt + back * 6.5, 2.4, DARK)

	-- Rad: dreht sich als Ganzes um die Achse
	local wheel = _model(root, "Rad", hub)
	for _, depth in { -3, 3 } do
		for i = 0, SEGMENTS - 1 do
			local a = i / SEGMENTS * math.pi * 2
			_part(
				wheel,
				"Kranz",
				Vector3.new(2 * math.pi * RADIUS / SEGMENTS + 0.3, 1.2, 0.8),
				hub
					* CFrame.new(math.sin(a) * RADIUS, math.cos(a) * RADIUS, depth)
					* CFrame.Angles(0, 0, -a),
				if i % 2 == 0 then RED else WHITE
			)
		end
		for i = 0, GONDOLAS - 1 do
			local a = i / GONDOLAS * math.pi * 2
			local tip = hub * Vector3.new(math.sin(a) * RADIUS, math.cos(a) * RADIUS, depth)
			_beam(wheel, "Speiche", hub * Vector3.new(0, 0, depth), tip, 0.7, YELLOW)
		end
	end
	for _, depth in { -7, 7 } do
		local cap = _part(wheel, "Nabe", Vector3.one * 5, hub * CFrame.new(0, 0, depth), RED)
		cap.Shape = Enum.PartType.Ball
	end
	wheel:SetAttribute("AlwaysMove", true)
	Scenery.spin(wheel, Vector3.new(0, 0, DEGREES_PER_SECOND))

	for i = 0, GONDOLAS - 1 do
		local a = i / GONDOLAS * math.pi * 2
		local at = hubAt + right * (math.sin(a) * RADIUS) + up * (math.cos(a) * RADIUS - HANG)
		local gondola = _gondola(root, hub.Rotation + at, COLORS[i % #COLORS + 1])
		gondola:SetAttribute("AlwaysMove", true)
		gondola:SetAttribute("OrbitHub", hubAt - Vector3.new(0, HANG, 0))
		gondola:SetAttribute("OrbitRight", right)
		gondola:SetAttribute("OrbitRadius", RADIUS)
		-- gegenlaeufig zur Winkelzaehlung: so faehrt die Gondel mit dem Kranz mit
		gondola:SetAttribute("OrbitSpeed", -DEGREES_PER_SECOND)
		gondola:SetAttribute("OrbitPhase", math.deg(a))
		CollectionService:AddTag(gondola, "SceneryOrbit")
		CollectionService:AddTag(gondola, "FerrisGondola")
	end

	-- Goldmuenze auf der Hoehe der obersten Gondel (FerrisRewardService)
	local coin = Scenery.disc(
		root,
		"Muenze",
		1.8,
		0.6,
		hubAt + up * (RADIUS - HANG + 0.5),
		hubAt.Y + RADIUS - HANG + 0.8,
		YELLOW
	)
	coin.CFrame = CFrame.lookAt(coin.Position, coin.Position + back)
		* CFrame.Angles(0, math.rad(90), 0)
	coin.Material = Enum.Material.Neon
	coin.CanCollide = false
	Scenery.spin(coin, Vector3.new(0, 90, 0))
	CollectionService:AddTag(coin, "FerrisCoin")

	-- Einstieg: flacher Steg unter dem Rad
	local station = Scenery.disc(root, "Einstieg", 5.5, 0.8, ground, top + 0.7, YELLOW)
	station:SetAttribute("Forward", hub.LookVector)
	CollectionService:AddTag(station, "FerrisStation")
	-- Tor vor dem Steg: dort verdeckt keine Gondel das Schild
	local gate = ground + hub.LookVector * 8
	for _, side in { -1, 1 } do
		local foot = gate + right * (side * 6.5)
		_beam(root, "Torpfosten", foot, foot + up * 10, 1, RED)
		local knob = _part(root, "Torkugel", Vector3.one * 2, CFrame.new(foot + up * 11), YELLOW)
		knob.Shape = Enum.PartType.Ball
	end
	_sign(
		_beam(root, "Torbalken", gate + up * 10 - right * 7, gate + up * 10 + right * 7, 1, WHITE)
	)
end

return FerrisWheel
