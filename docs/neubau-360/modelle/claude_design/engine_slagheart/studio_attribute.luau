--!strict
-- Nach bb_bauen (sourceName = Importmodell, enemyId = "Boss_SlagHeart", target 9.83 x 14 x 5.45) im Edit-Modus ausfuehren.
-- Setzt Groesse, Ursprung, Trefferflaeche und die Teile, die erst ab Phase 2 erscheinen. Speichert nichts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets fehlt")
local template = assets:FindFirstChild("BB_Boss_SlagHeart")
assert(template, "BB_Boss_SlagHeart fehlt")

template:SetAttribute("MeshScale", 1.6) -- 14 Studs x 1.6 = 22.4 wie die anderen Bosse
template:SetAttribute("FootOrigin", true)
template:SetAttribute("MeshHitbox", true)

local lava = 0
for _, part in template:GetChildren() do
	if
		string.find(part.Name, "__puddle_", 1, true)
		or string.find(part.Name, "__lava_drips__", 1, true)
	then
		part:SetAttribute("FromPhase", 2)
		if string.find(part.Name, "__puddle_", 1, true) then
			part:SetAttribute("Grounded", true)
		end
		lava += 1
	end
end
assert(lava == 3, "erwartet 3 Lava-Teile, gefunden " .. lava)
return "BB_Boss_SlagHeart: Attribute gesetzt, 3 Lava-Teile ab Phase 2"
