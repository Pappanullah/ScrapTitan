--!strict
-- Erzeugt docs/ZAHLEN.md aus dem Code. Nichts davon wird von Hand gepflegt.
-- Schreiben:  lune run tools/docs_zahlen_schreiben.luau
-- Pruefen:    laeuft als Check 27 in tests/run_all.luau (meldet veraltete Zahlen)

local fs = require("@lune/fs")

local M = {}

local function collect(dir: string, out: { string })
	local entries = fs.readDir(dir)
	table.sort(entries)
	for _, entry in entries do
		local full = dir .. "/" .. entry
		if fs.isDir(full) then
			collect(full, out)
		elseif string.sub(entry, -5) == ".luau" then
			table.insert(out, full)
		end
	end
end

local function lines(text: string): number
	local n = 0
	for _ in string.gmatch(text, "\n") do
		n += 1
	end
	return n
end

local function listNames(dir: string): { string }
	local names = {}
	if fs.isDir(dir) then
		for _, entry in fs.readDir(dir) do
			if string.sub(entry, -5) == ".luau" then
				table.insert(names, string.sub(entry, 1, -6))
			end
		end
	end
	table.sort(names)
	return names
end

local function read(path: string): string
	return (string.gsub(fs.readFile(path), "\r", ""))
end

function M.build(): string
	local files: { string } = {}
	collect("src", files)
	local totalLines = 0
	local perArea: { [string]: { files: number, lines: number } } = {}
	for _, path in files do
		local n = lines(read(path))
		totalLines += n
		local area = string.match(path, "^src/(%w+/?%w*)") or "src"
		area = string.match(area, "^(%w+/%w+)") or area
		local entry = perArea[area] or { files = 0, lines = 0 }
		entry.files += 1
		entry.lines += n
		perArea[area] = entry
	end
	local areas = {}
	for area in perArea do
		table.insert(areas, area)
	end
	table.sort(areas)

	-- Zaehlt die Aufrufe von recordPass (ohne Kommentarzeilen und ohne die Definition): so viele Pruefungen meldet der Lauf
	local checks = 0
	for line in string.gmatch(read("tests/run_all.luau"), "[^\n]+") do
		local trimmed = string.match(line, "^%s*(.-)%s*$") or ""
		if
			string.sub(trimmed, 1, 2) ~= "--"
			and string.find(trimmed, "recordPass(", 1, true)
			and not string.find(trimmed, "function recordPass", 1, true)
		then
			checks += 1
		end
	end

	local remotes = 0
	local remotesSrc = read("src/shared/network/Remotes.luau")
	local listStart = string.find(remotesSrc, "local REMOTE_EVENT_NAMES", 1, true)
		or string.find(remotesSrc, "REMOTE_NAMES", 1, true)
		or 1
	for _ in string.gmatch(string.sub(remotesSrc, listStart), '\n\t"[%w_]+",') do
		remotes += 1
	end

	local models = 0
	for _ in string.gmatch(read("src/shared/config/FbxAssetIds.luau"), "\n\t[%w_]+ = %d+,") do
		models += 1
	end

	local schema = string.match(
		read("src/server/services/DataService.luau"),
		"SCHEMA_VERSION = (%d+)"
	) or "?"

	local out: { string } = {}
	local function add(s: string)
		table.insert(out, s)
	end
	add("# Zahlen (automatisch erzeugt, nicht von Hand ändern)")
	add("")
	add(
		"Neu erzeugen: `lune run tools/docs_zahlen_schreiben.luau`. Check 27 in `tests/run_all.luau` meldet,"
	)
	add("wenn diese Datei nicht mehr zum Code passt.")
	add("")
	add("| Was | Wert |")
	add("|---|---|")
	add(string.format("| Luau-Dateien in `src/` | %d |", #files))
	add(string.format("| Zeilen in `src/` | %d |", totalLines))
	add(string.format("| Lune-Checks in `tests/run_all.luau` | %d |", checks))
	add(string.format("| Remote-Namen | %d |", remotes))
	add(string.format("| 3D-Modelle (`FbxAssetIds`) | %d |", models))
	add(string.format("| `SCHEMA_VERSION` | %s |", schema))
	add("")
	add("## Dateien je Bereich")
	add("| Bereich | Dateien | Zeilen |")
	add("|---|---|---|")
	for _, area in areas do
		local e = perArea[area]
		add(string.format("| `src/%s` | %d | %d |", area, e.files, e.lines))
	end
	for _, group in
		{
			{ "Server-Services", "src/server/services" },
			{ "Client-Controller", "src/client/controllers" },
			{ "Fenster und Anzeigen (UI)", "src/client/ui" },
			{ "Fenster-Bausteine (`ui/hud`)", "src/client/ui/hud" },
		}
	do
		add("")
		add("## " .. group[1])
		add(table.concat(listNames(group[2]), ", "))
	end
	add("")
	add("## Schalter (`FeatureFlags`)")
	local flagsSrc = read("src/shared/config/FeatureFlags.luau")
	local flags: { string } = {}
	for name, value in string.gmatch(flagsSrc, "\n\t([%u_%d]+) = (%a+),") do
		table.insert(flags, string.format("%s=%s", name, value))
	end
	add(table.concat(flags, ", "))
	add("")
	return table.concat(out, "\n")
end

-- Systemkarte fuer Obsidian: eine Zeile je Dienst/Controller, Verweis nur, wo eine Notiz existiert
function M.buildVaultMap(): string
	local vault = "docs/Obsidian_roblox_vault"
	local function noteExists(folder: string, name: string): boolean
		return fs.isFile(vault .. "/" .. folder .. "/" .. name .. ".md")
	end
	local out: { string } = {}
	table.insert(out, "---")
	table.insert(out, "tags: [generiert, systemkarte]")
	table.insert(out, "---")
	table.insert(out, "# Systemkarte (automatisch erzeugt)")
	table.insert(out, "")
	table.insert(
		out,
		"Neu erzeugen: `lune run tools/docs_zahlen_schreiben.luau`. Zahlen: `docs/ZAHLEN.md`. Zurueck zum [[00_Dashboard]]."
	)
	table.insert(out, "")
	for _, group in
		{
			{ "Server-Services", "src/server/services", "01_Services" },
			{ "Client-Controller", "src/client/controllers", "02_Controllers_UI" },
			{ "Fenster und Anzeigen", "src/client/ui", "02_Controllers_UI" },
		}
	do
		table.insert(out, "## " .. group[1])
		for _, name in listNames(group[2]) do
			if noteExists(group[3], name) then
				table.insert(out, string.format("- [[%s]]", name))
			else
				table.insert(out, string.format("- %s (keine Notiz)", name))
			end
		end
		table.insert(out, "")
	end
	return table.concat(out, "\n")
end

return M
