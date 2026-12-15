--!strict
local fs = require("@lune/fs")
local zahlen = require("./docs_zahlen")
fs.writeFile("docs/ZAHLEN.md", zahlen.build())
local vaultDir = "docs/Obsidian_roblox_vault/08_Generiert"
if not fs.isDir(vaultDir) then
	fs.writeDir(vaultDir)
end
fs.writeFile(vaultDir .. "/Systemkarte.md", zahlen.buildVaultMap())
print("docs/ZAHLEN.md und Systemkarte geschrieben")
