--!strict

export type PbrTextureSet = {
	ColorMap: string,
	MetalnessMap: string,
	NormalMap: string,
	RoughnessMap: string,
}

local AsphaltPbrAssets = {
	ScrapGunmetal = table.freeze({
		ColorMap = "rbxassetid://125226046547025",
		MetalnessMap = "rbxassetid://106143739861179",
		NormalMap = "rbxassetid://73846114588533",
		RoughnessMap = "rbxassetid://95779656786924",
	}) :: PbrTextureSet,

	ScrapRustedPlate = table.freeze({
		ColorMap = "rbxassetid://89475264753252",
		MetalnessMap = "rbxassetid://101283476157348",
		NormalMap = "rbxassetid://84960862591356",
		RoughnessMap = "rbxassetid://104845695587958",
	}) :: PbrTextureSet,

	ScrapHazardStripes = table.freeze({
		ColorMap = "rbxassetid://123861757133032",
		MetalnessMap = "rbxassetid://133299229247316",
		NormalMap = "rbxassetid://85954654172909",
		RoughnessMap = "rbxassetid://136264616375586",
	}) :: PbrTextureSet,

	ScrapIndustrialGrate = table.freeze({
		ColorMap = "rbxassetid://92878123438293",
		MetalnessMap = "rbxassetid://138053498620022",
		NormalMap = "rbxassetid://100999621838988",
		RoughnessMap = "rbxassetid://91372781268082",
	}) :: PbrTextureSet,
}

return table.freeze(AsphaltPbrAssets)
