-- Studio-Werkzeug (kein Spielcode): faehrt im Spiel feste Standpunkte ab, fuer Vergleichsbilder.
-- In der Client-DataModel waehrend Play ausfuehren, dabei Video aufnehmen; je Standpunkt 0,8 s.
-- Bilder danach aus dem Video schneiden (Reihenfolge = Liste unten).

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local points: { { any } } = {}
local function add(name: string, from: Vector3, to: Vector3)
	table.insert(points, { name, CFrame.lookAt(from, to) })
end

local function polar(angle: number, radius: number, height: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.sin(a) * radius, height, math.cos(a) * radius)
end

-- 8 Richtungen: Augenhoehe zur Mitte, mittlere Entfernung zur Mitte, am Rand nach aussen
for i = 0, 7 do
	local a = i * 45
	add("nah_" .. a, polar(a, 45, 7), Vector3.new(0, 9, 0))
	add("mittel_" .. a, polar(a, 95, 9), Vector3.new(0, 6, 0))
	add("rand_" .. a, polar(a, 120, 9), polar(a, 165, 4))
end
-- 12 Docks von vorne (Winkel wie die Dock-Kreise)
for i = 0, 11 do
	local a = i * 30 + 2
	add("dock_" .. (i + 1), polar(a, 118, 12), polar(a, 146, 3))
end
-- Stationen
local stations = {
	{ "schmiede", Vector3.new(-30, 0, 68) },
	{ "drohnen", Vector3.new(40, 0, 98) },
	{ "sammlung", Vector3.new(-30, 0, 120) },
	{ "freunde", Vector3.new(28, 0, 128) },
	{ "katapult", Vector3.new(-20, 0, 48) },
	{ "verkauf", Vector3.new(22, 0, 70) },
}
for _, s in stations do
	local at = s[2] :: Vector3
	local towardCenter = -Vector3.new(at.X, 0, at.Z).Unit
	add(s[1] :: string, at + towardCenter * 22 + Vector3.new(6, 10, 0), at + Vector3.new(0, 4, 0))
end
-- Uebersicht
add("oben_gesamt", Vector3.new(1, 330, 60), Vector3.new(0, 0, 0))
add("oben_mitte", Vector3.new(1, 120, 30), Vector3.new(0, 0, 0))
add("spawn_blick", Vector3.new(0, 9, 118), Vector3.new(0, 8, 0))
add("spawn_zurueck", Vector3.new(0, 9, 95), Vector3.new(0, 6, 165))
add("weit_nord", Vector3.new(0, 40, 200), Vector3.new(0, 0, 0))
add("weit_ost", Vector3.new(200, 40, 0), Vector3.new(0, 0, 0))
add("weit_sued", Vector3.new(0, 40, -200), Vector3.new(0, 0, 0))
add("weit_west", Vector3.new(-200, 40, 0), Vector3.new(0, 0, 0))
add("titan_front", Vector3.new(0, 14, 40), Vector3.new(0, 14, 0))
add("titan_seite", Vector3.new(40, 14, 0), Vector3.new(0, 14, 0))
add("titan_hinten", Vector3.new(0, 14, -40), Vector3.new(0, 14, 0))
add("titan_unten", Vector3.new(14, 3, 14), Vector3.new(0, 16, 0))

local player = Players.LocalPlayer
for _, gui in player.PlayerGui:GetChildren() do
	if gui:IsA("ScreenGui") then
		gui.Enabled = false
	end
end

local names = {}
for _, p in points do
	table.insert(names, p[1])
end

local index = 1
local started = os.clock()
local camera = workspace.CurrentCamera
RunService:BindToRenderStep("Standpunkte", 2000, function()
	index = math.floor((os.clock() - started) / 0.8) + 1
	local p = points[math.min(index, #points)]
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 70
	camera.CFrame = p[2]
end)
task.delay(#points * 0.8 + 1, function()
	RunService:UnbindFromRenderStep("Standpunkte")
end)

return #points, table.concat(names, ",")
