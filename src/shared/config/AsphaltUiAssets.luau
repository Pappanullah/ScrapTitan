--!strict

-- Asphalt Open Cloud UI Asset Registry (Studs UI Pack — 100% eigene SCRAP TITAN Grafiken).
-- Einzige UI-Datei auf der rbxassetid:// Whitelist neben AsphaltPbrAssets & AsphaltAudioAssets.

local AsphaltUiAssets = {}

AsphaltUiAssets.IDS = table.freeze({
	icon_auto_bolt = "rbxassetid://108474051926601",
	icon_backpack = "rbxassetid://98842338722800",
	icon_boost_cash = "rbxassetid://110263891375988",
	icon_boost_luck = "rbxassetid://132268271241665",
	icon_boost_speed = "rbxassetid://108507358442959",
	icon_boss_kraken = "rbxassetid://139391011529683",
	icon_cash = "rbxassetid://96938541412676",
	icon_codes = "rbxassetid://134012912816704",
	icon_combo_flame = "rbxassetid://79059654686992",
	icon_crate_common = "rbxassetid://75598731762753",
	icon_crate_epic = "rbxassetid://102575721906673",
	icon_crate_legendary = "rbxassetid://117410417683098",
	icon_crate_mythical = "rbxassetid://114226648932622",
	icon_crate_rare = "rbxassetid://90315993923482",
	icon_cutter_t1 = "rbxassetid://73285995738236",
	icon_cutter_t2 = "rbxassetid://135862520146028",
	icon_cutter_t3 = "rbxassetid://134686997009711",
	icon_cutter_t4 = "rbxassetid://73024625506075",
	icon_daily = "rbxassetid://114257317292782",
	icon_gear = "rbxassetid://129971812458482",
	icon_gift_box = "rbxassetid://73874573909024",
	icon_gold_screw = "rbxassetid://97615168478521",
	icon_index = "rbxassetid://99454767144539",
	icon_leaderboard = "rbxassetid://72385033586407",
	icon_magnet = "rbxassetid://95457356151895",
	icon_map = "rbxassetid://72158582874450",
	icon_pass = "rbxassetid://83084243522698",
	icon_pets = "rbxassetid://76967056751212",
	icon_playtime = "rbxassetid://123019841039471",
	icon_quests = "rbxassetid://126532710566651",
	icon_rebirth = "rbxassetid://108824933309396",
	icon_settings = "rbxassetid://101393760638233",
	icon_shield = "rbxassetid://124218973687518",
	icon_shop = "rbxassetid://70500499360865",
	icon_status_lock = "rbxassetid://132442441146686",
	icon_titan_core = "rbxassetid://80038034687304",
	icon_trade = "rbxassetid://124926133066832",
	icon_vip_crown = "rbxassetid://90625424823800",
	tex_button_gloss = "rbxassetid://104722717825566",
	tex_comic_frame_9slice = "rbxassetid://76874327776075",
	tex_header_rivets = "rbxassetid://83413605693732",
	tex_radial_ring = "rbxassetid://77200399391088",
	tex_stud_tile_gray = "rbxassetid://77071706790573",
	tex_sunburst_white = "rbxassetid://89198333406972",
	-- Paket 6 & 7: 8 Begleiter-Icons, 4 Material-Icons, 6 UI-Texturen (62/62)
	icon_pet_zahni = "rbxassetid://112794774246612",
	icon_pet_packo = "rbxassetid://73244973406189",
	icon_pet_flitz = "rbxassetid://119837446525407",
	icon_pet_schnippi = "rbxassetid://121196588093281",
	icon_pet_herzi = "rbxassetid://120989511799083",
	icon_pet_jaeger = "rbxassetid://109128806692544",
	icon_pet_schildi = "rbxassetid://125501949815381",
	icon_pet_goldi = "rbxassetid://77914972742443",
	icon_mat_gear = "rbxassetid://87151778418251",
	icon_mat_sand = "rbxassetid://91956665667014",
	icon_mat_bog = "rbxassetid://136248454415247",
	icon_mat_boss_shard = "rbxassetid://88092195664497",
	tex_badge_ribbon_hot = "rbxassetid://125384514392408",
	tex_bar_stripes = "rbxassetid://86970504194563",
	tex_card_shimmer = "rbxassetid://85337704954967",
	tex_checkmark_stamp = "rbxassetid://107384616745708",
	tex_danger_vignette = "rbxassetid://135663839654550",
	tex_ui_sparkle = "rbxassetid://71029240960962",
}) :: { [string]: string }

function AsphaltUiAssets.get(key: string): string
	return AsphaltUiAssets.IDS[key] or ""
end

return AsphaltUiAssets
