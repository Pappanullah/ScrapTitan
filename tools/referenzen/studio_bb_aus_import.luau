--!strict
-- Brueckenskript Claude Design -> Spiel (Studio, Edit-Modus, per execute_luau oder Kommandoleiste).
-- Nimmt ein importiertes GLB-Modell aus dem Workspace und baut daraus die Vorlage
-- ReplicatedStorage.Assets.BB_<Id> in der Form, die EnemyService._buildMeshParts erwartet:
--   * Boden bei Y = 0, Mitte in X und Z = 0 (EnemyService rechnet base * d.CFrame)
--   * Blick nach -Z (der Importer liefert +Z, M-0637)
--   * flache Liste von MeshParts, Namen <Id>__<teil>
--   * Color weiss an Teilen mit Vertexfarben (sonst verdunkelt das Standardgrau, M-0639)
--   * Attribut Glow an Leuchtteilen (Neon ohne Hex, M-0640)
-- Speichert nichts. Das importierte Original bleibt stehen; Entfernen macht der Aufrufer.
-- Gemessen am Import von lava_snail_bot_lava.glb (23.12.2026): Beleg in docs/qualitaet/maengelliste.md M-0637..M-0648.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = {
	sourceName = "lava_snail_bot_lava", -- Name des importierten Modells im Workspace
	enemyId = "LavaSlug",
	turn180 = true, -- Importer liefert Blick +Z, Spiel braucht -Z
	-- Teilnamen (ohne Id), die leuchten sollen
	glowParts = {
		lava_cracks = true,
		lava_cracks2 = true,
		eye_L = true,
		eye_R = true,
		eye_L2 = true,
		eye_R2 = true,
	},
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

-- Box aus Teile-CFrames (Model:GetBoundingBox lag beim Test neben der Geometrie)
local lo = Vector3.new(math.huge, math.huge, math.huge)
local hi = Vector3.new(-math.huge, -math.huge, -math.huge)
for _, p in parts do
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
local anchor = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
local toOrigin = anchor:Inverse()
if CONFIG.turn180 then
	toOrigin = CFrame.Angles(0, math.pi, 0) * toOrigin
end

local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets fehlt")
local old = assets:FindFirstChild("BB_" .. CONFIG.enemyId)
if old then
	old:Destroy()
end
local template = Instance.new("Model")
template.Name = "BB_" .. CONFIG.enemyId

local used: { [string]: boolean } = {}
for _, p in parts do
	local clone = p:Clone()
	local base = p.Name
	if used[base] then
		base = base .. "_b"
	end
	used[base] = true
	local isGlow = CONFIG.glowParts[p.Name] == true
	clone.Name = CONFIG.enemyId .. "__" .. base
	clone.CFrame = toOrigin * p.CFrame
	clone.Anchored = true
	clone.Color = Color3.new(1, 1, 1)
	clone.Material = if isGlow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if isGlow then
		clone:SetAttribute("Glow", true)
	end
	clone.Parent = template
end
template.Parent = assets

return string.format("BB_%s: %d Teile gebaut", CONFIG.enemyId, #template:GetChildren())
