--!strict

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local FbxAssetIds = require(Shared:WaitForChild("config"):WaitForChild("FbxAssetIds"))

local AssetHydratorService = {}

local function _normalizeModel(inst: Instance, targetName: string): Instance
	inst.Name = targetName
	if inst:IsA("BasePart") then
		inst.Anchored = true
		inst.CanCollide = false
	else
		for _, desc in ipairs(inst:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
			end
		end
	end
	return inst
end

function AssetHydratorService.hydrateAll(): (number, number)
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	if not assetsFolder then
		local folder = Instance.new("Folder")
		folder.Name = "Assets"
		folder.Parent = ReplicatedStorage
		assetsFolder = folder
	end
	local folder = assetsFolder :: Folder

	local alreadyPresent = 0
	local newlyHydrated = 0

	for assetName, assetId in pairs(FbxAssetIds.IDS) do
		local existing = folder:FindFirstChild(assetName)
		if existing then
			AssetRegistry.applyIndustrialPbrMaterials(existing, assetName)
			alreadyPresent += 1
			continue
		end

		local ok, loaded = pcall(function()
			return InsertService:LoadAsset(assetId)
		end)
		if ok and loaded then
			local child = loaded:GetChildren()[1]
			if child then
				local normalized = _normalizeModel(child, assetName)
				AssetRegistry.applyIndustrialPbrMaterials(normalized, assetName)
				normalized.Parent = folder
				newlyHydrated += 1
			end
			loaded:Destroy()
		end
	end

	local total = alreadyPresent + newlyHydrated
	Workspace:SetAttribute("HydratedAssetCount", total)
	return total, newlyHydrated
end

function AssetHydratorService.init(): ()
	local total, newlyHydrated = AssetHydratorService.hydrateAll()
	print(
		string.format(
			"[AssetHydratorService] ReplicatedStorage.Assets bereit (%d gesamt, %d neu geladen).",
			total,
			newlyHydrated
		)
	)
end

return AssetHydratorService
