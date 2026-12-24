--!strict
-- Vault-Pruefskript (nur lesend): lune run tools/vault/pruefen.luau [--streng]
-- Zaehlt Notizen, Waisen, tote Links, fehlende Properties, fehlende TL;DR-Zeile,
-- zu wenige Links, Nicht-ASCII-Zeichen und faellige Pruefungen. Aendert nie eine Datei.
-- Ohne --streng ist der Exit-Code immer 0 (Warnung); mit --streng 1, wenn etwas gefunden wurde.
local fs = require("@lune/fs")
local process = require("@lune/process")

local VAULT = "docs/Obsidian_roblox_vault"
local NEW_FOLDER_FIRST = 10 -- Ordner 10_ bis 89_ sind die gepflegten Ordner
local NEW_FOLDER_LAST = 89
local REQUIRED = { "type", "status", "beweisstufe", "quelle", "geprueft_am", "naechste_pruefung" }
local MIN_LINKS = 5

local streng = false
for _, a in process.args do
	if a == "--streng" then
		streng = true
	end
end

type Note = { path: string, folder: string, name: string, text: string }

local notes: { Note } = {}
local fileNames: { [string]: boolean } = {}

local function folderNumber(folder: string): number?
	local n = string.match(folder, "^(%d%d)_")
	if n then
		return tonumber(n)
	end
	return nil
end

local function walk(dir: string, rel: string)
	for _, entry in fs.readDir(dir) do
		local full = dir .. "/" .. entry
		if fs.isDir(full) then
			if entry ~= ".obsidian" then
				walk(full, if rel == "" then entry else rel .. "/" .. entry)
			end
		else
			fileNames[string.lower(entry)] = true
			if string.sub(entry, -3) == ".md" then
				local base = string.sub(entry, 1, -4)
				fileNames[string.lower(base)] = true
				local top = string.match(rel, "^([^/]*)") or ""
				table.insert(
					notes,
					{ path = full, folder = top, name = base, text = fs.readFile(full) }
				)
			end
		end
	end
end
walk(VAULT, "")

local function stripCode(text: string): string
	local t = string.gsub(text, "```.-```", "")
	t = string.gsub(t, "`[^`\n]*`", "")
	return t
end

local function frontmatter(text: string): string?
	return string.match(text, "^%-%-%-\r?\n(.-)\r?\n%-%-%-")
end

local incoming: { [string]: number } = {}
local deadLinks: { string } = {}
local missingProps: { string } = {}
local noTldr: { string } = {}
local fewLinks: { string } = {}
local nonAscii: { string } = {}
local overdue: { string } = {}
local today = os.date("%Y-%m-%d")

for _, note in notes do
	local body = stripCode(note.text)
	local distinct: { [string]: boolean } = {}
	local distinctCount = 0
	for raw in string.gmatch(body, "%[%[([^%]]+)%]%]") do
		local target = string.match(raw, "^([^|#]*)") or raw
		target = string.gsub(target, "\\+$", "")
		target = string.match(target, "([^/]*)$") or target
		target = string.lower((string.gsub(target, "^%s+", "")))
		target = string.gsub(target, "%s+$", "")
		if target ~= "" then
			if fileNames[target] then
				local key = target
				if not distinct[key] then
					distinct[key] = true
					distinctCount += 1
				end
				if key ~= string.lower(note.name) then
					incoming[key] = (incoming[key] or 0) + 1
				end
			else
				table.insert(deadLinks, note.path .. " -> " .. raw)
			end
		end
	end
	local num = folderNumber(note.folder)
	local maintained = num ~= nil and num >= NEW_FOLDER_FIRST and num <= NEW_FOLDER_LAST
	-- gepflegte Ordner ausser 22_Belege-Sonderfaellen: alle Pflichtregeln
	if maintained then
		local fm = frontmatter(note.text)
		if not fm then
			table.insert(missingProps, note.path .. " (kein Frontmatter)")
		else
			for _, key in REQUIRED do
				if
					not string.find(fm, "\n" .. key .. ":", 1, true)
					and not string.find(fm, "^" .. key .. ":")
				then
					table.insert(missingProps, note.path .. " (" .. key .. ")")
				end
			end
			local due = string.match(fm, "naechste_pruefung:%s*(%d%d%d%d%-%d%d%-%d%d)")
			if due and due < today then
				table.insert(overdue, note.path .. " (" .. due .. ")")
			end
		end
		if not string.find(note.text, "\nTL;DR:", 1, true) then
			table.insert(noTldr, note.path)
		end
		if distinctCount < MIN_LINKS then
			table.insert(fewLinks, note.path .. " (" .. distinctCount .. ")")
		end
		if string.find(note.text, "[\128-\255]") then
			table.insert(nonAscii, note.path)
		end
	end
end

local orphans: { string } = {}
local expectedOrphans = 0
for _, note in notes do
	if (incoming[string.lower(note.name)] or 0) == 0 then
		if note.folder == "90_Templates" or note.folder == "99_Archiv" then
			expectedOrphans += 1
		else
			table.insert(orphans, note.path)
		end
	end
end

local problems = 0
local function report(title: string, list: { string })
	print(string.format("VAULT_%s=%d", title, #list))
	for i, item in list do
		if i > 15 then
			print("  ... und " .. (#list - 15) .. " weitere")
			break
		end
		print("  [WARN] " .. title .. ": " .. item)
	end
	problems += #list
end

print(
	string.format(
		"VAULT_NOTES=%d (erwartete Waisen in Vorlagen und Archiv: %d)",
		#notes,
		expectedOrphans
	)
)
report("ORPHANS", orphans)
report("DEAD_LINKS", deadLinks)
report("MISSING_PROPERTIES", missingProps)
report("NO_TLDR", noTldr)
report("FEW_LINKS", fewLinks)
report("NON_ASCII", nonAscii)
report("REVIEW_OVERDUE", overdue)

if problems == 0 then
	print("[VAULT OK] keine Funde")
else
	print("[VAULT WARN] " .. problems .. " Fund(e); Warnung, blockiert das Gate nicht")
end
if streng and problems > 0 then
	process.exit(1)
end
