--!strict

local fs = require("@lune/fs")
local process = require("@lune/process")
local stdio = require("@lune/stdio")

local passed = 0
local failed = 0

local function recordPass(name: string, detail: string)
	passed += 1
	stdio.write(string.format("[PASS] %s: %s\n", name, detail))
end

local function recordFail(name: string, detail: string)
	failed += 1
	stdio.ewrite(string.format("[FAIL] %s: %s\n", name, detail))
end

local function collectLuauFiles(dir: string, out: { string })
	local entries = fs.readDir(dir)
	table.sort(entries)
	for _, entry in entries do
		local fullPath = dir .. "/" .. entry
		if fs.isDir(fullPath) then
			collectLuauFiles(fullPath, out)
		elseif fs.isFile(fullPath) and string.sub(entry, -5) == ".luau" then
			table.insert(out, fullPath)
		end
	end
end

local function basename(path: string): string
	local name = string.match(path, "([^/\\]+)$")
	return name or path
end

local luauFiles: { string } = {}
collectLuauFiles("src", luauFiles)

-- 1. AssetRegistry.luau 1:1 parity against assets/blender/exports/*.fbx (fbxCount >= 99)
do
	local checkName = "1. AssetRegistry <-> FBX parity"
	local fbxDir = "assets/blender/exports"
	local registryPath = "src/shared/config/AssetRegistry.luau"

	if not fs.isDir(fbxDir) then
		recordFail(checkName, "Missing directory " .. fbxDir)
	elseif not fs.isFile(registryPath) then
		recordFail(checkName, "Missing file " .. registryPath)
	else
		local fbxSet: { [string]: boolean } = {}
		local fbxCount = 0
		for _, entry in fs.readDir(fbxDir) do
			if string.sub(entry, -4) == ".fbx" and fs.isFile(fbxDir .. "/" .. entry) then
				local stem = string.sub(entry, 1, -5)
				if not fbxSet[stem] then
					fbxSet[stem] = true
					fbxCount += 1
				end
			end
		end

		local registrySrc = fs.readFile(registryPath)
		local namesBlock = string.match(registrySrc, "AssetRegistry%.NAMES%s*=%s*table%.freeze%({(.-)}%)")
		if not namesBlock then
			recordFail(checkName, "Could not parse AssetRegistry.NAMES block")
		else
			local regSet: { [string]: boolean } = {}
			local regCount = 0
			for val in string.gmatch(namesBlock, '=%s*"([^"]+)"') do
				if not regSet[val] then
					regSet[val] = true
					regCount += 1
				end
			end

			local missingInReg: { string } = {}
			for stem in fbxSet do
				if not regSet[stem] then
					table.insert(missingInReg, stem)
				end
			end
			table.sort(missingInReg)

			local orphansInReg: { string } = {}
			for key in regSet do
				if not fbxSet[key] then
					table.insert(orphansInReg, key)
				end
			end
			table.sort(orphansInReg)

			if fbxCount < 99 then
				recordFail(checkName, string.format("fbxCount=%d (expected >= 99)", fbxCount))
			elseif #missingInReg > 0 or #orphansInReg > 0 then
				recordFail(
					checkName,
					string.format(
						"fbxCount=%d regCount=%d missing=[%s] orphans=[%s]",
						fbxCount,
						regCount,
						table.concat(missingInReg, ", "),
						table.concat(orphansInReg, ", ")
					)
				)
			else
				recordPass(checkName, string.format("fbxCount=%d, regCount=%d, 0 missing, 0 orphans", fbxCount, regCount))
			end
		end
	end
end

-- 2. Every .luau file under src/ starts on line 1 with --!strict
do
	local checkName = "2. --!strict header"
	local missingStrict: { string } = {}
	for _, path in luauFiles do
		local content = fs.readFile(path)
		local firstLine = string.match(content, "^([^\r\n]*)") or ""
		if firstLine ~= "--!strict" then
			table.insert(missingStrict, path)
		end
	end
	if #missingStrict > 0 then
		recordFail(checkName, string.format("%d file(s) missing '--!strict' on line 1: %s", #missingStrict, table.concat(missingStrict, ", ")))
	else
		recordPass(checkName, string.format("All %d .luau files under src/ start with --!strict", #luauFiles))
	end
end

-- 3. 0 rbxassetid:// hits under src/ outside Asphalt whitelist
do
	local checkName = "3. rbxassetid:// whitelist"
	local whitelist: { [string]: boolean } = {
		["AsphaltPbrAssets.luau"] = true,
		["AsphaltAudioAssets.luau"] = true,
	}
	local hits: { string } = {}
	for _, path in luauFiles do
		local name = basename(path)
		if not whitelist[name] then
			local content = fs.readFile(path)
			if string.find(content, "rbxassetid://", 1, true) ~= nil then
				table.insert(hits, path)
			end
		end
	end
	if #hits > 0 then
		recordFail(checkName, string.format("%d file(s) contain rbxassetid:// outside whitelist: %s", #hits, table.concat(hits, ", ")))
	else
		recordPass(checkName, "0 rbxassetid:// hits outside Asphalt whitelist")
	end
end

-- 4. 0 gameplay service require()s in WorldBuilderService.luau & NO SalvageService require() in DockTrophyService.luau
do
	local checkName = "4. Service require boundaries"
	local worldBuilderPath = "src/server/services/WorldBuilderService.luau"
	local dockTrophyPath = "src/server/services/DockTrophyService.luau"
	local violations: { string } = {}

	local allowedWorldBuilderPeers: { [string]: boolean } = {
		AnalyticsService = true,
		CarryService = true,
		PlayerDataService = true,
		SecurityAudit = true,
		ToolVisualService = true,
	}

	if not fs.isFile(worldBuilderPath) then
		table.insert(violations, "Missing " .. worldBuilderPath)
	else
		local src = fs.readFile(worldBuilderPath)
		for line in string.gmatch(src, "[^\r\n]+") do
			if string.find(line, "require(", 1, true) and string.find(line, "script.Parent", 1, true) then
				local mod = string.match(line, 'WaitForChild%("([^"]+)"%)') or string.match(line, "script%.Parent%.([%w_]+)")
				if mod and not allowedWorldBuilderPeers[mod] then
					table.insert(violations, string.format("WorldBuilderService requires disallowed service '%s'", mod))
				end
			end
		end
	end

	if not fs.isFile(dockTrophyPath) then
		table.insert(violations, "Missing " .. dockTrophyPath)
	else
		local src = fs.readFile(dockTrophyPath)
		for line in string.gmatch(src, "[^\r\n]+") do
			if string.find(line, "require(", 1, true) and string.find(line, "SalvageService", 1, true) then
				table.insert(violations, "DockTrophyService requires SalvageService")
			end
		end
	end

	if #violations > 0 then
		recordFail(checkName, table.concat(violations, "; "))
	else
		recordPass(checkName, "WorldBuilderService & DockTrophyService require boundaries clean")
	end
end

-- 5. SCHEMA_VERSION = 6 in src/server/services/DataService.luau
do
	local checkName = "5. DataService SCHEMA_VERSION = 6"
	local dataServicePath = "src/server/services/DataService.luau"
	if not fs.isFile(dataServicePath) then
		recordFail(checkName, "Missing " .. dataServicePath)
	else
		local src = fs.readFile(dataServicePath)
		if string.match(src, "local%s+SCHEMA_VERSION%s*=%s*6%f[%D]") then
			recordPass(checkName, "SCHEMA_VERSION = 6 verified")
		else
			recordFail(checkName, "SCHEMA_VERSION = 6 not found in " .. dataServicePath)
		end
	end
end

-- 6. 0 unescaped literal % inside string.format(...) calls under src/
do
	local checkName = "6. string.format % escaping"
	local badFormats: { string } = {}

	local function countLineNumber(src: string, pos: number): number
		local line = 1
		local idx = 1
		while true do
			local nl = string.find(src, "\n", idx, true)
			if not nl or nl >= pos then
				break
			end
			line += 1
			idx = nl + 1
		end
		return line
	end

	local function checkFormatString(fmt: string): string?
		local i = 1
		local len = #fmt
		while i <= len do
			local ch = string.sub(fmt, i, i)
			if ch == "%" then
				local nextCh = string.sub(fmt, i + 1, i + 1)
				if nextCh == "%" then
					i += 2
				else
					local specStart, specEnd = string.find(fmt, "^[-+ #0-9.*]*[cdiouxXeEfgGqs%%]", i + 1)
					if not specStart or not specEnd then
						return string.sub(fmt, i, math.min(len, i + 12))
					end
					i = specEnd + 1
				end
			else
				i += 1
			end
		end
		return nil
	end

	for _, path in luauFiles do
		local src = fs.readFile(path)
		local searchPos = 1
		while true do
			local callStart, callEnd = string.find(src, "string%.format%s*%(", searchPos)
			if not callStart or not callEnd then
				break
			end
			local argPos = callEnd + 1
			while argPos <= #src and string.match(string.sub(src, argPos, argPos), "%s") do
				argPos += 1
			end
			local quote = string.sub(src, argPos, argPos)
			if quote == '"' or quote == "'" then
				local j = argPos + 1
				local chars: { string } = {}
				local closed = false
				while j <= #src do
					local c = string.sub(src, j, j)
					if c == "\\" then
						table.insert(chars, string.sub(src, j, j + 1))
						j += 2
					elseif c == quote then
						closed = true
						break
					else
						table.insert(chars, c)
						j += 1
					end
				end
				if closed then
					local fmt = table.concat(chars)
					local bad = checkFormatString(fmt)
					if bad then
						local lineNum = countLineNumber(src, callStart)
						table.insert(badFormats, string.format("%s:%d ('%s')", path, lineNum, bad))
					end
				end
				searchPos = j + 1
			else
				searchPos = argPos + 1
			end
		end
	end

	if #badFormats > 0 then
		recordFail(checkName, string.format("%d unescaped %% in string.format: %s", #badFormats, table.concat(badFormats, ", ")))
	else
		recordPass(checkName, string.format("0 unescaped %% in string.format across %d files", #luauFiles))
	end
end

stdio.write(string.format("\nSummary: %d passed, %d failed\n", passed, failed))
if failed > 0 then
	process.exit(1)
end
process.exit(0)
