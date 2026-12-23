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
	sourceName = "lava_snail_bot_v2_lava", -- Name des importierten Modells im Workspace
	enemyId = "LavaSlug",
	turn180 = true, -- Importer liefert Blick +Z, Spiel braucht -Z
	-- Farbe je Teil (aus den extras der GLB, Leuchtteile mit Hex aus EnemyService.MESH_GLOW);
	-- Teile ohne Eintrag behalten ihre Vertexfarben (Color weiss)
	partHex = {
		base_slime = "80503F",
		shell = "857668",
		shell_rim = "A09280",
		rivet_band = "4A3F38",
		gear_decal = "B08A4E",
		lava_cracks = "FF7A1A",
		lava_drips = "FF7A1A",
		smoke_pipe_L = "8A827B",
		smoke_pipe_R = "8A827B",
		pipe_hole_L = "2D211D",
		pipe_hole_R = "2D211D",
		eye_stalk_L = "8D5B46",
		eye_stalk_R = "8D5B46",
		eye_L = "FFF0A0",
		eye_R = "FFF0A0",
		eye_ring_L = "C4853A",
		eye_ring_R = "C4853A",
		eye_pupil_L = "2A140C",
		eye_pupil_R = "2A140C",
		mouth = "4E1F14",
		mouth_glow = "FF7A1A",
	} :: { [string]: string },
	-- Leuchtteile ohne Hex-Eintrag (Vertexfarben): Attribut Glow
	glowParts = {} :: { [string]: boolean },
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
	for _, child in clone:GetChildren() do
		if child:IsA("Motor6D") then
			child:Destroy() -- der Importer haengt jedes Teil per Motor6D an RootPart
		end
	end
	local base = p.Name
	if used[base] then
		base = base .. "_b"
	end
	used[base] = true
	local hex = CONFIG.partHex[p.Name]
	local isGlow = CONFIG.glowParts[p.Name] == true
	clone.Name = CONFIG.enemyId .. "__" .. base .. (if hex then "__" .. hex else "")
	clone.CFrame = toOrigin * p.CFrame
	clone.Anchored = true
	clone.Color = if hex then Color3.fromHex(hex) else Color3.new(1, 1, 1)
	clone.Material = if isGlow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if isGlow then
		clone:SetAttribute("Glow", true)
	end
	clone.Parent = template
end
template.Parent = assets

return string.format("BB_%s: %d Teile gebaut", CONFIG.enemyId, #template:GetChildren())
