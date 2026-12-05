--!strict

local MaterialService = game:GetService("MaterialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AsphaltPbrAssets = require(Shared:WaitForChild("config"):WaitForChild("AsphaltPbrAssets"))

local PbrMaterialService = {}

type VariantSpec = {
	name: string,
	baseMaterial: Enum.Material,
	studsPerTile: number,
	textures: AsphaltPbrAssets.PbrTextureSet,
}

local VARIANT_SPECS: { VariantSpec } = {
	{
		name = "ScrapGunmetal",
		baseMaterial = Enum.Material.Metal,
		studsPerTile = 8,
		textures = AsphaltPbrAssets.ScrapGunmetal,
	},
	{
		name = "ScrapRustedPlate",
		baseMaterial = Enum.Material.CorrodedMetal,
		studsPerTile = 8,
		textures = AsphaltPbrAssets.ScrapRustedPlate,
	},
	{
		name = "ScrapHazardStripes",
		baseMaterial = Enum.Material.DiamondPlate,
		studsPerTile = 6,
		textures = AsphaltPbrAssets.ScrapHazardStripes,
	},
	{
		name = "ScrapIndustrialGrate",
		baseMaterial = Enum.Material.Metal,
		studsPerTile = 6,
		textures = AsphaltPbrAssets.ScrapIndustrialGrate,
	},
	{
		name = "ScrapCarbonAlloy",
		baseMaterial = Enum.Material.Metal,
		studsPerTile = 6,
		textures = AsphaltPbrAssets.ScrapCarbonAlloy,
	},
	{
		name = "ScrapMoltenSlag",
		baseMaterial = Enum.Material.Basalt,
		studsPerTile = 8,
		textures = AsphaltPbrAssets.ScrapMoltenSlag,
	},
}

local BASE_MATERIAL_OVERRIDES: { { material: Enum.Material, variantName: string } } = {
	{ material = Enum.Material.Metal, variantName = "ScrapGunmetal" },
	{ material = Enum.Material.CorrodedMetal, variantName = "ScrapRustedPlate" },
	{ material = Enum.Material.DiamondPlate, variantName = "ScrapHazardStripes" },
	{ material = Enum.Material.Basalt, variantName = "ScrapMoltenSlag" },
}

local _active = false

local function _upsertVariant(spec: VariantSpec): MaterialVariant?
	local existing = MaterialService:FindFirstChild(spec.name)
	if existing and existing:IsA("MaterialVariant") then
		pcall(function()
			existing.BaseMaterial = spec.baseMaterial
			existing.StudsPerTile = spec.studsPerTile
			existing.ColorMap = spec.textures.ColorMap
			existing.MetalnessMap = spec.textures.MetalnessMap
			existing.NormalMap = spec.textures.NormalMap
			existing.RoughnessMap = spec.textures.RoughnessMap
		end)
		return existing
	end

	local ok, result = pcall(function(): MaterialVariant
		if existing then
			existing:Destroy()
		end
		local variant = Instance.new("MaterialVariant")
		variant.Name = spec.name
		variant.BaseMaterial = spec.baseMaterial
		variant.StudsPerTile = spec.studsPerTile
		variant.ColorMap = spec.textures.ColorMap
		variant.MetalnessMap = spec.textures.MetalnessMap
		variant.NormalMap = spec.textures.NormalMap
		variant.RoughnessMap = spec.textures.RoughnessMap
		variant.Parent = MaterialService
		return variant
	end)

	if ok then
		return result
	end
	return nil
end

local function _allVariantsPresent(): boolean
	for _, spec in ipairs(VARIANT_SPECS) do
		local found = MaterialService:FindFirstChild(spec.name)
		if not (found and found:IsA("MaterialVariant")) then
			return false
		end
	end
	return true
end

function PbrMaterialService.init(): ()
	for _, spec in ipairs(VARIANT_SPECS) do
		_upsertVariant(spec)
	end

	local allOverridesOk = true
	for _, overrideSpec in ipairs(BASE_MATERIAL_OVERRIDES) do
		local ok, err = pcall(function()
			MaterialService:SetBaseMaterialOverride(overrideSpec.material, overrideSpec.variantName)
		end)
		if not ok then
			allOverridesOk = false
			warn(
				string.format(
					"[PbrMaterialService] SetBaseMaterialOverride(%s, %s) failed: %s",
					overrideSpec.material.Name,
					overrideSpec.variantName,
					tostring(err)
				)
			)
		end
	end

	_active = allOverridesOk and _allVariantsPresent()
end

function PbrMaterialService.getVariantNames(): { string }
	local names: { string } = {}
	for _, spec in ipairs(VARIANT_SPECS) do
		table.insert(names, spec.name)
	end
	return names
end

function PbrMaterialService.isActive(): boolean
	if not _active or not _allVariantsPresent() then
		return false
	end
	for _, overrideSpec in ipairs(BASE_MATERIAL_OVERRIDES) do
		local ok, current = pcall(function(): string
			return MaterialService:GetBaseMaterialOverride(overrideSpec.material)
		end)
		if not ok or current ~= overrideSpec.variantName then
			return false
		end
	end
	return true
end

return PbrMaterialService
