--!nocheck
-- Findet deutsche Texte im Code, die toEnglish nicht uebersetzt.
-- Aufruf: lune run tools/uebersetzung_luecken.luau
local fs = require("@lune/fs")
local T = require("../src/shared/config/Translations")

local GER_WORDS = { "und", "der", "die", "das", "nicht", "kein", "keine", "noch", "jetzt", "fehlt", "dein", "deine", "du", "dir", "hol", "kaufe", "kaufen", "zu", "mit", "für", "auf", "geschafft", "besiege", "sammle", "schneide", "bringe", "erst", "zurück", "verkauf", "brauchst", "gesperrt", "freigeschaltet", "titan" }
local function looksGerman(s: string): boolean
	s = s:gsub("×", "x"):gsub("—", "-"):gsub("·", ".")
	if s:find("\195[\164\182\188\159]") then
		return true
	end
	local lower = s:lower()
	for w in lower:gmatch("%a+") do
		for _, g in GER_WORDS do
			if w == g and g ~= "titan" and g ~= "auf" and g ~= "zu" and g ~= "du" and g ~= "die" and g ~= "das" and g ~= "der" then
				return true
			end
		end
	end
	return false
end

local function walk(dir: string, out: { string })
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			walk(path, out)
		elseif name:match("%.luau$") then
			table.insert(out, path)
		end
	end
end

local files = {}
walk("src/client", files)
walk("src/server", files)
local seen, gaps = {}, {}
for _, f in files do
	local src = fs.readFile(f)
	for lit in src:gmatch('"([^"\n]+)"') do
		if #lit >= 8 and lit:find(" ") and not seen[lit] and not lit:find("^%-%-") and not lit:find("rbxassetid") then
			seen[lit] = true
			if looksGerman(lit) then
				local probe = lit:gsub("%%%%", "\1"):gsub("%%%.%df", "1.5"):gsub("%%d", "5"):gsub("%%s", "Test"):gsub("\1", "%%")
				if T.toEnglish(probe) == probe then
					table.insert(gaps, f:gsub("^src/", "") .. " | " .. lit)
				end
			end
		end
	end
end
table.sort(gaps)
for _, g in gaps do
	print(g)
end
print("LUECKEN=" .. #gaps)
