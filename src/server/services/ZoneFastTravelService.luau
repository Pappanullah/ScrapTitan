--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local ZoneFastTravelService = {}

type DestinationDef = {
	id: string,
	title: string,
	subtitle: string,
	multiplier: number,
	requiredCutterLevel: number,
	padPosition: Vector3,
	lookTarget: Vector3,
	accentColor: Color3,
}

local DESTINATIONS: { DestinationDef } = {
	{
		id = "SalvageCitadel",
		title = "SALVAGE CITADEL",
		subtitle = "Hub",
		multiplier = 1.0,
		requiredCutterLevel = 0,
		padPosition = Vector3.new(0, 19, -220),
		lookTarget = Vector3.new(0, 19, -252),
		accentColor = Color3.fromRGB(0, 235, 255),
	},
	{
		id = "DeepPit",
		title = "DEEP PIT ARENA",
		subtitle = "Arena",
		multiplier = 1.0,
		requiredCutterLevel = 0,
		padPosition = Vector3.new(0, 1.8, -64),
		lookTarget = Vector3.new(0, 1.8, 0),
		accentColor = Color3.fromRGB(255, 165, 48),
	},
	{
		id = "RustCanyon",
		title = "RUST CANYON",
		subtitle = "1.2x",
		multiplier = 1.2,
		requiredCutterLevel = 0,
		padPosition = Vector3.new(-210, 18, 0),
		lookTarget = Vector3.new(-272, 18, 0),
		accentColor = Color3.fromRGB(255, 165, 48),
	},
	{
		id = "MoltenFoundry",
		title = "MOLTEN FOUNDRY",
		subtitle = "1.8x",
		multiplier = 1.8,
		requiredCutterLevel = 3,
		padPosition = Vector3.new(212, 18, 0),
		lookTarget = Vector3.new(285, 18, 0),
		accentColor = Color3.fromRGB(255, 92, 28),
	},
	{
		id = "ReactorCore",
		title = "REACTOR CORE",
		subtitle = "2.5x",
		multiplier = 2.5,
		requiredCutterLevel = 5,
		padPosition = Vector3.new(-180, 18.9, 208),
		lookTarget = Vector3.new(-180, 18.9, 272),
		accentColor = Color3.fromRGB(0, 235, 255),
	},
	{
		id = "AbyssalGraveyard",
		title = "ABYSSAL GRAVEYARD",
		subtitle = "3.5x",
		multiplier = 3.5,
		requiredCutterLevel = 8,
		padPosition = Vector3.new(205, 17, 230),
		lookTarget = Vector3.new(205, 17, 282),
		accentColor = Color3.fromRGB(205, 75, 255),
	},
}

local DEST_BY_ID: { [string]: DestinationDef } = {}
for _, def in ipairs(DESTINATIONS) do
	DEST_BY_ID[def.id] = def
end

local _limiter = SecurityAudit.createLimiter("FastTravel", 1, 1 / 2.5)
local _trove: any = nil

local function _buildArrivalPads(trove: any): ()
	local existing = Workspace:FindFirstChild("ZoneFastTravelPads")
	if existing then
		existing:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "ZoneFastTravelPads"
	folder.Parent = Workspace
	trove:Add(folder)

	for _, def in ipairs(DESTINATIONS) do
		local model = Instance.new("Model")
		model.Name = "ArrivalPad_" .. def.id
		model.Parent = folder

		local base = Instance.new("Part")
		base.Name = "PadBase"
		base.Size = Vector3.new(10, 0.8, 10)
		base.CFrame = CFrame.new(def.padPosition + Vector3.new(0, 0.2, 0))
		base.Anchored = true
		base.CanCollide = true
		base.Material = Enum.Material.Metal
		base.Color = Color3.fromRGB(30, 34, 42)
		base.TopSurface = Enum.SurfaceType.Smooth
		base.BottomSurface = Enum.SurfaceType.Smooth
		base.Parent = model

		local ring = Instance.new("Part")
		ring.Name = "PadBeaconRing"
		ring.Size = Vector3.new(8.2, 0.25, 8.2)
		ring.CFrame = CFrame.new(def.padPosition + Vector3.new(0, 0.55, 0))
		ring.Anchored = true
		ring.CanCollide = false
		ring.Material = Enum.Material.Neon
		ring.Color = def.accentColor
		ring.TopSurface = Enum.SurfaceType.Smooth
		ring.BottomSurface = Enum.SurfaceType.Smooth
		ring.Parent = model
	end
end

local function _isZoneUnlocked(player: Player, def: DestinationDef): boolean
	if Workspace:GetAttribute("UnlockAllZonesForTest") == true then
		return true
	end
	if def.requiredCutterLevel <= 0 then
		return true
	end
	local cutterLevel = PlayerDataService.getUpgradeLevel(player, "CutterPower")
	return cutterLevel >= def.requiredCutterLevel
end

local function _executeTeleport(player: Player, destId: string, bypassCooldown: boolean): boolean
	local def = DEST_BY_ID[destId]
	if not def then
		SecurityAudit.logViolation(player, "FastTravel", "UnknownDestination")
		return false
	end

	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return false
	end

	if player:GetAttribute("CarryingCore") == true then
		PlayerDataService.sendToast(
			player,
			"Kern-Transport aktiv — Fast Travel blockiert!",
			Color3.fromRGB(255, 95, 70)
		)
		return false
	end

	if not _isZoneUnlocked(player, def) then
		PlayerDataService.sendToast(
			player,
			string.format(
				"%s gesperrt — benötigt Schneider Lvl %d",
				def.title,
				def.requiredCutterLevel
			),
			def.accentColor
		)
		return false
	end

	if not bypassCooldown then
		if not _limiter.consume(player, 1) then
			return false
		end
	end

	local origin = hrp.Position
	local arrivalPos = def.padPosition + Vector3.new(0, 4.0, 0)
	local lookPos = def.lookTarget + Vector3.new(0, 4.0, 0)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(arrivalPos, lookPos)

	local fxPayload: Remotes.FastTravelFxPayload = {
		playerName = player.DisplayName,
		destId = def.id,
		destTitle = def.title,
		origin = origin,
		destination = arrivalPos,
		accentColor = def.accentColor,
	}
	Remotes.get("FastTravelFx"):FireAllClients(fxPayload)
	return true
end

function ZoneFastTravelService.teleportForTest(player: Player, destId: string): boolean
	return _executeTeleport(player, destId, true)
end

function ZoneFastTravelService.getDestinationCount(): number
	if #DESTINATIONS > 0 then
		return #DESTINATIONS
	end
	local attr = Workspace:GetAttribute("FastTravelDestCount")
	if type(attr) == "number" then
		return attr
	end
	return 6
end

function ZoneFastTravelService.init(): ()
	if _trove then
		_trove:Destroy()
		_trove = nil
	end

	local trove = Trove.new()
	_trove = trove

	_buildArrivalPads(trove)
	Workspace:SetAttribute("FastTravelDestCount", #DESTINATIONS)

	trove:Connect(Players.PlayerRemoving, function(player: Player)
		_limiter.clear(player)
	end)

	local requestRemote = Remotes.get("RequestFastTravel")
	trove:Connect(requestRemote.OnServerEvent, function(player: Player, payload: unknown)
		local destId: string? = nil
		if type(payload) == "string" then
			destId = payload
		elseif type(payload) == "table" then
			local tbl = payload :: { [string]: unknown }
			if type(tbl.destId) == "string" then
				destId = tbl.destId
			end
		end

		if not SecurityAudit.isValidString(destId, 48) then
			SecurityAudit.logViolation(player, "FastTravel", "InvalidDestPayload")
			return
		end

		-- O76: auf der Insel gibt es die alten Zonen nicht, eine Reise endete im Leeren
		if FeatureFlags.NEW_ISLAND then
			if not _limiter.consume(player, 1) then
				return
			end
			PlayerDataService.sendToast(
				player,
				"Neue Inseln kommen bald!",
				Color3.fromRGB(100, 235, 255)
			)
			return
		end

		_executeTeleport(player, destId :: string, false)
	end)
end

return ZoneFastTravelService
