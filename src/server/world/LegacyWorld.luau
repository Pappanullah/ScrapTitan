--!strict
-- O77 Paket 1: Auf der Insel liegt die alte Welt nicht mehr unsichtbar im Workspace, sondern
-- geparkt in ServerStorage. Nichts wird geloescht; Ordnerhuellen, Docks und Katapulte bleiben.

local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local LegacyWorld = {}

local STORE_NAME = "LegacyWorld"

local FOLDERS = {
	"ScrapTitanArena",
	"ScrapTitanZones",
	"ZoneWrecks",
	"ZonePortals",
	"ZoneJumpPads",
	"ZoneFastTravelPads",
	"ZoneExtractionPods",
	"PitRailguns",
	"HubLeaderboardStatues",
	"ServerOverdriveBeaconStation",
	"ServerBountyBoardStation",
	"DroneFusionForgeStation",
}

-- Wird noch gebraucht: die Docks der Spieler und ihre Abwehr-Aufbauten
local function _keep(child: Instance): boolean
	return string.match(child.Name, "^Dock_%d+$") ~= nil
		or string.match(child.Name, "^DefenseRig_%d+$") ~= nil
end

local function _store(): Folder
	local existing = ServerStorage:FindFirstChild(STORE_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local store = Instance.new("Folder")
	store.Name = STORE_NAME
	store.Parent = ServerStorage
	return store
end

function LegacyWorld.park(): ()
	local store = _store()
	for _, folderName in FOLDERS do
		local folder = Workspace:FindFirstChild(folderName)
		if not folder then
			continue
		end
		local target = store:FindFirstChild(folderName)
		if not target then
			local created = Instance.new("Folder")
			created.Name = folderName
			created.Parent = store
			target = created
		end
		for _, child in folder:GetChildren() do
			if not _keep(child) then
				child.Parent = target
			end
		end
	end
end

-- Fuer die Kampftests: zuerst im Spiel suchen, dann im Lager
function LegacyWorld.find(name: string): Instance?
	local live = Workspace:FindFirstChild(name, true)
	if live then
		return live
	end
	local store = ServerStorage:FindFirstChild(STORE_NAME)
	return store and store:FindFirstChild(name, true)
end

function LegacyWorld.childCount(folderName: string): number
	local count = 0
	local live = Workspace:FindFirstChild(folderName)
	if live then
		count += #live:GetChildren()
	end
	local store = ServerStorage:FindFirstChild(STORE_NAME)
	local parked = store and store:FindFirstChild(folderName)
	if parked then
		count += #parked:GetChildren()
	end
	return count
end

return LegacyWorld
