--!strict
-- Allgemeine Bruecke Claude Design -> Spiel (Studio, Edit-Modus, per execute_luau). Ersetzt studio_bb_aus_import.luau (bleibt als Reserve).
-- Nimmt das importierte Modell einer `<Id>_spielnamen.glb` (Teilnamen `<Id>__<teil>__<RRGGBB>`) und baut
-- ReplicatedStorage.Assets.BB_<Id> in der Form, die EnemyService._buildMeshParts erwartet:
--   * Boden bei Y = 0, Mitte in X und Z = 0, Blick nach -Z (Importer liefert +Z, M-0637)
--   * flache Liste von MeshParts mit unveraendertem Namen (Hex im Namen; EnemyService faerbt und macht Neon nach MESH_GLOW)
--   * Color weiss (Vertexfarben bleiben, M-0639); Attribut Glow an Teilen, deren Hex in MESH_GLOW steht
--   * Groesse gegen TARGET (W x H x D in Studs) gemessen und im Ergebnis ausgegeben; Skalierung nur, wenn scaleToTarget = true
-- Benutzung: CONFIG unten setzen (sourceName = Name des importierten Modells im Workspace), ausfuehren. Speichert nichts.
-- Unbewiesen (Stufe E) bis zum ersten Import: ob der Importer die Knotennamen als MeshPart-Namen behaelt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = {
	sourceName = "LavaSlug",
	enemyId = "LavaSlug",
	target = Vector3.new(6.6, 4.8, 7.0), -- TARGET SIZE aus dem Paket
	turn180 = true,
	scaleToTarget = false,
}

local MESH_GLOW: { [string]: boolean } = {
	FFF0A0 = true,
	["3CC8FF"] = true,
	FFB3B8 = true,
	F7F0C0 = true,
	["9CFF3C"] = true,
	FF4FD8 = true,
	FF7A1A = true,
	["7FE8FF"] = true,
	FF3B4E = true,
	B26BFF = true,
	["5CFFB0"] = true,
}

local source = workspace:FindFirstChild(CONFIG.sourceName)
assert(source, "Quelle nicht gefunden: " .. CONFIG.sourceName)

local parts: { MeshPart } = {}
for _, d in source:GetDescendants() do
	if d:IsA("MeshPart") then
		table.insert(parts, d)
	end
end
assert(#parts > 0, "keine MeshParts")

local function boxOf(list: { MeshPart }): (Vector3, Vector3)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in list do
		local cf, s = p.CFrame, p.Size
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local w = (cf * CFrame.new(sx * s.X / 2, sy * s.Y / 2, sz * s.Z / 2)).Position
					lo = Vector3.new(math.min(lo.X, w.X), math.min(lo.Y, w.Y), math.min(lo.Z, w.Z))
					hi = Vector3.new(math.max(hi.X, w.X), math.max(hi.Y, w.Y), math.max(hi.Z, w.Z))
				end
			end
		end
	end
	return lo, hi
end

local lo, hi = boxOf(parts)
local anchor = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
local toOrigin = anchor:Inverse()
if CONFIG.turn180 then
	toOrigin = CFrame.Angles(0, math.pi, 0) * toOrigin
end

local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets fehlt")
local old = assets:FindFirstChild("BB_" .. CONFIG.enemyId)
if old then
	old.Name = "BB_" .. CONFIG.enemyId .. "_alt" -- nichts loeschen: alte Fassung bleibt als _alt
end
local template = Instance.new("Model")
template.Name = "BB_" .. CONFIG.enemyId

local glowCount, hexCount = 0, 0
for _, p in parts do
	local clone = p:Clone()
	for _, child in clone:GetChildren() do
		if child:IsA("Motor6D") then
			child:Destroy()
		end
	end
	local hex = string.match(p.Name, "__(%x%x%x%x%x%x)%.?%d*$")
	if hex then
		hexCount += 1
	end
	local isGlow = hex ~= nil and MESH_GLOW[string.upper(hex)] == true
	clone.CFrame = toOrigin * p.CFrame
	clone.Anchored = true
	clone.Color = Color3.new(1, 1, 1)
	clone.Material = if isGlow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if isGlow then
		clone:SetAttribute("Glow", true)
		glowCount += 1
	end
	clone.Parent = template
end
template.Parent = assets

local tlo, thi = boxOf((function(): { MeshPart }
	local l: { MeshPart } = {}
	for _, c in template:GetChildren() do
		if c:IsA("MeshPart") then
			table.insert(l, c)
		end
	end
	return l
end)())
local size = thi - tlo
return string.format(
	"BB_%s: %d Teile, %d mit Hex im Namen, %d Glow. Box %.2f x %.2f x %.2f, Ziel %.2f x %.2f x %.2f, tiefster Punkt %.3f",
	CONFIG.enemyId,
	#template:GetChildren(),
	hexCount,
	glowCount,
	size.X,
	size.Y,
	size.Z,
	CONFIG.target.X,
	CONFIG.target.Y,
	CONFIG.target.Z,
	tlo.Y
)
