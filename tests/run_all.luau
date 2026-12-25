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

local function getIndentWidth(line: string): number
	local ws = string.match(line, "^([ \t]*)") or ""
	local width = 0
	for i = 1, #ws do
		local ch = string.sub(ws, i, i)
		width += if ch == "\t" then 4 else 1
	end
	return width
end

local function isBlankOrComment(line: string): boolean
	local trimmed = string.match(line, "^[ \t]*(.-)[ \t]*$") or ""
	return trimmed == "" or string.sub(trimmed, 1, 2) == "--"
end

local luauFiles: { string } = {}
collectLuauFiles("src", luauFiles)

-- 1. AssetRegistry.luau 1:1 parity against assets/blender/exports/*.fbx (fbxCount >= 107)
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
		local namesBlock =
			string.match(registrySrc, "AssetRegistry%.NAMES%s*=%s*table%.freeze%({(.-)}%)")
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

			if fbxCount < 107 then
				recordFail(checkName, string.format("fbxCount=%d (expected >= 107)", fbxCount))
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
				recordPass(
					checkName,
					string.format(
						"fbxCount=%d, regCount=%d, 0 missing, 0 orphans",
						fbxCount,
						regCount
					)
				)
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
		recordFail(
			checkName,
			string.format(
				"%d file(s) missing '--!strict' on line 1: %s",
				#missingStrict,
				table.concat(missingStrict, ", ")
			)
		)
	else
		recordPass(
			checkName,
			string.format("All %d .luau files under src/ start with --!strict", #luauFiles)
		)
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
		recordFail(
			checkName,
			string.format(
				"%d file(s) contain rbxassetid:// outside whitelist: %s",
				#hits,
				table.concat(hits, ", ")
			)
		)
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
			if
				string.find(line, "require(", 1, true)
				and string.find(line, "script.Parent", 1, true)
			then
				local mod = string.match(line, 'WaitForChild%("([^"]+)"%)')
					or string.match(line, "script%.Parent%.([%w_]+)")
				if mod and not allowedWorldBuilderPeers[mod] then
					table.insert(
						violations,
						string.format("WorldBuilderService requires disallowed service '%s'", mod)
					)
				end
			end
		end
	end

	if not fs.isFile(dockTrophyPath) then
		table.insert(violations, "Missing " .. dockTrophyPath)
	else
		local src = fs.readFile(dockTrophyPath)
		for line in string.gmatch(src, "[^\r\n]+") do
			if
				string.find(line, "require(", 1, true)
				and string.find(line, "SalvageService", 1, true)
			then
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
					local specStart, specEnd =
						string.find(fmt, "^[-+ #0-9.*]*[cdiouxXeEfgGqs%%]", i + 1)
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
		recordFail(
			checkName,
			string.format(
				"%d unescaped %% in string.format: %s",
				#badFormats,
				table.concat(badFormats, ", ")
			)
		)
	else
		recordPass(
			checkName,
			string.format("0 unescaped %% in string.format across %d files", #luauFiles)
		)
	end
end

-- 7. 0 GetDescendants() calls inside RenderStepped or Heartbeat blocks across hot-path scripts
do
	local checkName = "7. 0 GetDescendants() in RenderStepped/Heartbeat"
	local targetFiles = {
		"src/client/ui/MainHud.luau",
		"src/client/controllers/CombatVfxController.luau",
		"src/server/services/WorldBuilderService.luau",
		"src/client/controllers/AudioEngineController.luau",
	}

	local violations: { string } = {}
	local checkedBlocks = 0

	for _, path in targetFiles do
		if not fs.isFile(path) then
			table.insert(violations, "Missing " .. path)
		else
			local src = fs.readFile(path)
			local inLoopBlock = false
			local blockIndent = 0
			local lineNum = 0

			for rawLine in string.gmatch(src .. "\n", "([^\r\n]*)\r?\n") do
				lineNum += 1
				local codePart = string.match(rawLine, "^(.-)%-%-.*$") or rawLine

				if not inLoopBlock then
					if
						(
							string.find(codePart, "RenderStepped", 1, true)
							or string.find(codePart, "Heartbeat", 1, true)
						)
						and string.find(codePart, ":Connect(", 1, true)
						and string.find(codePart, "function", 1, true)
					then
						checkedBlocks += 1
						local indent = getIndentWidth(rawLine)
						if string.find(codePart, "GetDescendants", 1, true) then
							table.insert(violations, string.format("%s:%d", path, lineNum))
						end
						-- Handle single-line callbacks like `:Connect(function() ... end)`
						if not string.match(codePart, "end%)%s*$") then
							inLoopBlock = true
							blockIndent = indent
						end
					end
				else
					if string.find(codePart, "GetDescendants", 1, true) then
						table.insert(violations, string.format("%s:%d", path, lineNum))
					end
					if not isBlankOrComment(rawLine) then
						local indent = getIndentWidth(rawLine)
						local trimmed = string.match(codePart, "^[ \t]*(.-)[ \t]*$") or ""
						if
							indent <= blockIndent
							and (
								string.match(trimmed, "^end%b()")
								or trimmed == "end"
								or string.match(trimmed, "^end[,;)]")
							)
						then
							inLoopBlock = false
						end
					end
				end
			end
		end
	end

	if #violations > 0 then
		recordFail(
			checkName,
			string.format("%d violation(s): %s", #violations, table.concat(violations, ", "))
		)
	elseif checkedBlocks == 0 then
		recordFail(checkName, "0 RenderStepped/Heartbeat blocks found")
	else
		recordPass(
			checkName,
			string.format(
				"0 GetDescendants() hits across %d RenderStepped/Heartbeat blocks in %d files",
				checkedBlocks,
				#targetFiles
			)
		)
	end
end

-- 8. Every MAX_* VFX pool constant in CombatVfxController.luau is strictly <= 24
do
	local checkName = "8. CombatVfxController MAX_* pool constants <= 24"
	local vfxPath = "src/client/controllers/CombatVfxController.luau"
	if not fs.isFile(vfxPath) then
		recordFail(checkName, "Missing " .. vfxPath)
	else
		local src = fs.readFile(vfxPath)
		local violations: { string } = {}
		local poolCount = 0
		local lineNum = 0

		for rawLine in string.gmatch(src .. "\n", "([^\r\n]*)\r?\n") do
			lineNum += 1
			local codePart = string.match(rawLine, "^(.-)%-%-.*$") or rawLine
			local constName, valStr = string.match(codePart, "local%s+(MAX_[%w_]+)%s*=%s*(%d+)")
			if constName and valStr then
				poolCount += 1
				local val = tonumber(valStr)
				if not val or val > 24 then
					table.insert(
						violations,
						string.format("%s=%s (line %d)", constName, valStr, lineNum)
					)
				end
			end
		end

		if #violations > 0 then
			recordFail(
				checkName,
				string.format(
					"%d constant(s) > 24: %s",
					#violations,
					table.concat(violations, ", ")
				)
			)
		elseif poolCount == 0 then
			recordFail(checkName, "No MAX_* constants found in " .. vfxPath)
		else
			recordPass(checkName, string.format("All %d MAX_* pool constants <= 24", poolCount))
		end
	end
end

-- 9. Every SurfaceGui created in WorldBuilderService.luau sets LightInfluence = 0
do
	local checkName = "9. WorldBuilderService SurfaceGui LightInfluence = 0"
	local worldBuilderPath = "src/server/services/WorldBuilderService.luau"
	if not fs.isFile(worldBuilderPath) then
		recordFail(checkName, "Missing " .. worldBuilderPath)
	else
		local src = fs.readFile(worldBuilderPath)
		local lines: { string } = {}
		for rawLine in string.gmatch(src .. "\n", "([^\r\n]*)\r?\n") do
			table.insert(lines, rawLine)
		end

		local violations: { string } = {}
		local guiCount = 0

		for i, rawLine in lines do
			local codePart = string.match(rawLine, "^(.-)%-%-.*$") or rawLine
			if string.match(codePart, "Instance%.new%s*%(%s*[\"']SurfaceGui[\"']%s*%)") then
				guiCount += 1
				local varName = string.match(codePart, "([%w_]+)%s*=%s*Instance%.new%s*%(")
				if not varName then
					table.insert(violations, string.format("line %d (unassigned SurfaceGui)", i))
				else
					local foundLightInfluence = false
					local maxLookahead = math.min(#lines, i + 25)
					for j = i + 1, maxLookahead do
						local nextCode = string.match(lines[j], "^(.-)%-%-.*$") or lines[j]
						if
							string.match(
								nextCode,
								"%f[%w_]" .. varName .. "%.LightInfluence%s*=%s*0%f[%D]"
							)
						then
							foundLightInfluence = true
							break
						end
						if string.match(nextCode, "local%s+" .. varName .. "%f[^%w_]") then
							break
						end
					end
					if not foundLightInfluence then
						table.insert(
							violations,
							string.format("line %d (%s missing LightInfluence = 0)", i, varName)
						)
					end
				end
			end
		end

		if #violations > 0 then
			recordFail(
				checkName,
				string.format(
					"%d SurfaceGui(s) missing LightInfluence = 0: %s",
					#violations,
					table.concat(violations, ", ")
				)
			)
		elseif guiCount == 0 then
			recordFail(checkName, "No SurfaceGui instances found in " .. worldBuilderPath)
		else
			recordPass(
				checkName,
				string.format("All %d SurfaceGui instances set LightInfluence = 0", guiCount)
			)
		end
	end
end

-- 10. Every rbxassetid:// in AsphaltPbrAssets.luau & AsphaltAudioAssets.luau exists in assets/asphalt_generated/asphalt.luau
do
	local checkName = "10. Asphalt asset IDs exist in asphalt.luau"
	local asphaltPath = "assets/asphalt_generated/asphalt.luau"
	local configPaths = {
		"src/shared/config/AsphaltPbrAssets.luau",
		"src/shared/config/AsphaltAudioAssets.luau",
	}

	if not fs.isFile(asphaltPath) then
		recordFail(checkName, "Missing " .. asphaltPath)
	else
		local asphaltSrc = fs.readFile(asphaltPath)
		local validIds: { [string]: boolean } = {}
		local validCount = 0
		for id in string.gmatch(asphaltSrc, "rbxassetid://[%w_]+") do
			if not validIds[id] then
				validIds[id] = true
				validCount += 1
			end
		end

		local missingFile = false
		local staleHits: { string } = {}
		local checkedCount = 0

		-- O76: Audio aus dem Creator Store (nicht selbst hochgeladen). Jede Nummer wurde
		-- in Studio geladen (TimeLength > 0). Nur fuer AsphaltAudioAssets.
		local creatorStoreAudio: { [string]: boolean } = {
			["rbxassetid://1839578771"] = true, -- APM: Charming View Ukulele
			["rbxassetid://1845999518"] = true, -- APM: Action Pulse C
			["rbxassetid://1840125308"] = true, -- APM: Holiday Islands (185 s geladen)
			["rbxassetid://1836473422"] = true, -- APM: Victory Fanfare Sting
			["rbxassetid://9119992532"] = true, -- Pro Sound Effects: Tesla Coil 3
			["rbxassetid://9120256647"] = true, -- Pro Sound Effects: Trash Can Kick 9
			["rbxassetid://9117243937"] = true, -- Pro Sound Effects: Pay Phone Dimes 7
		}

		-- Studs-Stil (25.12.2026, Nutzer-Ja "Weg B"): Bilder, die per Studio-Werkzeug statt per
		-- Asphalt hochgeladen wurden. Nur fuer AsphaltPbrAssets; jede Nummer muss in
		-- docs/ui-neubau/studs/ASSETS.md (Abschnitt Upload) mit Datei genannt sein.
		local studsDoc = ""
		if fs.isFile("docs/ui-neubau/studs/ASSETS.md") then
			studsDoc = fs.readFile("docs/ui-neubau/studs/ASSETS.md")
		end

		for _, cfgPath in configPaths do
			if not fs.isFile(cfgPath) then
				recordFail(checkName, "Missing " .. cfgPath)
				missingFile = true
				break
			end
			local cfgSrc = fs.readFile(cfgPath)
			for id in string.gmatch(cfgSrc, "rbxassetid://[%w_]+") do
				checkedCount += 1
				local fromStore = creatorStoreAudio[id]
					and basename(cfgPath) == "AsphaltAudioAssets.luau"
				local fromStuds = basename(cfgPath) == "AsphaltPbrAssets.luau"
					and string.find(studsDoc, string.sub(id, 14), 1, true) ~= nil
				if not validIds[id] and not fromStore and not fromStuds then
					table.insert(staleHits, string.format("%s (%s)", id, basename(cfgPath)))
				end
			end
		end

		if not missingFile then
			if validCount == 0 then
				recordFail(checkName, "No rbxassetid:// entries found in " .. asphaltPath)
			elseif checkedCount == 0 then
				recordFail(checkName, "No rbxassetid:// entries found in Asphalt config files")
			elseif #staleHits > 0 then
				recordFail(
					checkName,
					string.format(
						"%d hallucinated/stale ID(s): %s",
						#staleHits,
						table.concat(staleHits, ", ")
					)
				)
			else
				recordPass(
					checkName,
					string.format(
						"All %d referenced IDs verified against %d Asphalt entries",
						checkedCount,
						validCount
					)
				)
			end
		end
	end
end

-- 11. Every ProximityPrompt .Triggered:Connect handler in WorldBuilderService.luau checks SecurityAudit.isAlive and SecurityAudit.isWithinDistance
do
	local checkName = "11. WorldBuilderService ProximityPrompt SecurityAudit guards"
	local worldBuilderPath = "src/server/services/WorldBuilderService.luau"
	if not fs.isFile(worldBuilderPath) then
		recordFail(checkName, "Missing " .. worldBuilderPath)
	else
		local src = fs.readFile(worldBuilderPath)
		local violations: { string } = {}
		local promptCount = 0
		local inHandler = false
		local handlerIndent = 0
		local handlerStartLine = 0
		local hasIsAlive = false
		local hasIsWithinDistance = false
		local lineNum = 0

		for rawLine in string.gmatch(src .. "\n", "([^\r\n]*)\r?\n") do
			lineNum += 1
			local codePart = string.match(rawLine, "^(.-)%-%-.*$") or rawLine

			if not inHandler then
				if
					string.find(codePart, ".Triggered:Connect(", 1, true)
					and string.find(codePart, "function", 1, true)
				then
					promptCount += 1
					handlerStartLine = lineNum
					handlerIndent = getIndentWidth(rawLine)
					hasIsAlive = string.find(codePart, "SecurityAudit.isAlive", 1, true) ~= nil
					hasIsWithinDistance = string.find(
						codePart,
						"SecurityAudit.isWithinDistance",
						1,
						true
					) ~= nil
					if string.match(codePart, "end%)%s*$") then
						if not hasIsAlive or not hasIsWithinDistance then
							local missing: { string } = {}
							if not hasIsAlive then
								table.insert(missing, "isAlive")
							end
							if not hasIsWithinDistance then
								table.insert(missing, "isWithinDistance")
							end
							table.insert(
								violations,
								string.format(
									"line %d (missing %s)",
									handlerStartLine,
									table.concat(missing, "+")
								)
							)
						end
					else
						inHandler = true
					end
				end
			else
				if string.find(codePart, "SecurityAudit.isAlive", 1, true) then
					hasIsAlive = true
				end
				if string.find(codePart, "SecurityAudit.isWithinDistance", 1, true) then
					hasIsWithinDistance = true
				end
				if not isBlankOrComment(rawLine) then
					local indent = getIndentWidth(rawLine)
					local trimmed = string.match(codePart, "^[ \t]*(.-)[ \t]*$") or ""
					if
						indent <= handlerIndent
						and (
							string.match(trimmed, "^end%b()")
							or trimmed == "end"
							or string.match(trimmed, "^end[,;)]")
						)
					then
						if not hasIsAlive or not hasIsWithinDistance then
							local missing: { string } = {}
							if not hasIsAlive then
								table.insert(missing, "isAlive")
							end
							if not hasIsWithinDistance then
								table.insert(missing, "isWithinDistance")
							end
							table.insert(
								violations,
								string.format(
									"line %d (missing %s)",
									handlerStartLine,
									table.concat(missing, "+")
								)
							)
						end
						inHandler = false
					end
				end
			end
		end

		if #violations > 0 then
			recordFail(
				checkName,
				string.format(
					"%d ProximityPrompt handler(s) missing guards: %s",
					#violations,
					table.concat(violations, ", ")
				)
			)
		elseif promptCount == 0 then
			recordFail(checkName, "No .Triggered:Connect handlers found in " .. worldBuilderPath)
		else
			recordPass(
				checkName,
				string.format(
					"All %d ProximityPrompt handlers check isAlive & isWithinDistance",
					promptCount
				)
			)
		end
	end
end

-- 12. 0 occurrences of ReplicatedStorage.Packages.Trove or Packages.Trove in src/**/*.luau
do
	local checkName = "12. 0 Packages.Trove references"
	local hits: { string } = {}
	for _, path in luauFiles do
		local content = fs.readFile(path)
		if
			string.find(content, "ReplicatedStorage.Packages.Trove", 1, true) ~= nil
			or string.find(content, "Packages.Trove", 1, true) ~= nil
		then
			table.insert(hits, path)
		end
	end
	if #hits > 0 then
		recordFail(
			checkName,
			string.format(
				"%d file(s) reference Packages.Trove: %s",
				#hits,
				table.concat(hits, ", ")
			)
		)
	else
		recordPass(
			checkName,
			string.format("0 Packages.Trove occurrences across %d files", #luauFiles)
		)
	end
end

-- 13. UiTheme.COLORS.* token validator across src/client/**/*.luau
local clientLuauFiles: { string } = {}
collectLuauFiles("src/client", clientLuauFiles)

do
	local checkName = "13. UiTheme.COLORS.* token validator"
	local uiThemePath = "src/client/ui/UiTheme.luau"
	if not fs.isFile(uiThemePath) then
		recordFail(checkName, "Missing " .. uiThemePath)
	else
		local themeSrc = fs.readFile(uiThemePath)
		local colorsBlock = string.match(themeSrc, "UiTheme%.COLORS%s*=%s*table%.freeze%({(.-)}%)")
		if not colorsBlock then
			recordFail(checkName, "Could not parse UiTheme.COLORS block")
		else
			local validColors: { [string]: boolean } = {}
			local validColorCount = 0
			for key in string.gmatch(colorsBlock, "([%w_]+)%s*=%s*Color3%.") do
				if not validColors[key] then
					validColors[key] = true
					validColorCount += 1
				end
			end

			local badRefs: { string } = {}
			local checkedRefs = 0
			for _, path in clientLuauFiles do
				local src = fs.readFile(path)
				local lineNum = 0
				for rawLine in string.gmatch(src .. "\n", "([^\r\n]*)\r?\n") do
					lineNum += 1
					local codePart = string.match(rawLine, "^(.-)%-%-.*$") or rawLine
					for token in string.gmatch(codePart, "UiTheme%.COLORS%.([%w_]+)") do
						checkedRefs += 1
						if not validColors[token] then
							table.insert(
								badRefs,
								string.format("%s:%d (UiTheme.COLORS.%s)", path, lineNum, token)
							)
						end
					end
				end
			end

			if validColorCount == 0 then
				recordFail(checkName, "No keys parsed from UiTheme.COLORS")
			elseif #badRefs > 0 then
				recordFail(
					checkName,
					string.format(
						"%d invalid UiTheme.COLORS token(s): %s",
						#badRefs,
						table.concat(badRefs, ", ")
					)
				)
			else
				recordPass(
					checkName,
					string.format(
						"All %d UiTheme.COLORS.* refs valid across %d client files (%d palette keys)",
						checkedRefs,
						#clientLuauFiles,
						validColorCount
					)
				)
			end
		end
	end
end

-- 14. 0 forbidden tofu-box glyphs in src/client/**/*.luau
do
	local checkName = "14. 0 forbidden tofu-box glyphs in src/client/"
	local forbiddenGlyphs = {
		"⬢",
		"✦",
		"✕",
		"🏆",
		"🔒",
		"🔥",
		"💀",
		"⚙",
		"■",
		"◈",
		"✓",
		"⇄",
		"⚡",
		"★",
		"◆",
	}
	local hits: { string } = {}
	for _, path in clientLuauFiles do
		local src = fs.readFile(path)
		local lineNum = 0
		for rawLine in string.gmatch(src .. "\n", "([^\r\n]*)\r?\n") do
			lineNum += 1
			for _, glyph in forbiddenGlyphs do
				if string.find(rawLine, glyph, 1, true) ~= nil then
					table.insert(hits, string.format("%s:%d (%s)", path, lineNum, glyph))
				end
			end
		end
	end
	if #hits > 0 then
		recordFail(
			checkName,
			string.format("%d forbidden glyph(s) found: %s", #hits, table.concat(hits, ", "))
		)
	else
		recordPass(
			checkName,
			string.format("0 forbidden glyphs across %d client files", #clientLuauFiles)
		)
	end
end

-- 15. EconomyConfig & Upgrades Lv.8 invariants
do
	local checkName = "15. EconomyConfig & Upgrades Lv.8 invariants"
	local economyPath = "src/shared/config/EconomyConfig.luau"
	local upgradesPath = "src/shared/config/Upgrades.luau"
	local consumers = {
		"src/server/services/ExtractionRiskService.luau",
	}
	local problems: { string } = {}

	if not fs.isFile(economyPath) then
		table.insert(problems, "Missing " .. economyPath)
	else
		local firstLine = string.match(fs.readFile(economyPath), "^([^\r\n]*)") or ""
		if firstLine ~= "--!strict" then
			table.insert(problems, economyPath .. " missing --!strict on line 1")
		end
	end

	if not fs.isFile(upgradesPath) then
		table.insert(problems, "Missing " .. upgradesPath)
	else
		local upgSrc = fs.readFile(upgradesPath)
		-- Stufe 8: Staerke 8500, Tempo 10000, Schild 11500. Die Tasche endet seit Phase 10 bei Stufe 7
		-- (320 kg, letzte Kosten 4000), weil ein Titan hoechstens 271 kg wiegt.
		for _, cost in { "8500", "10000", "11500" } do
			if string.find(upgSrc, cost, 1, true) == nil then
				table.insert(problems, "Upgrades.luau missing Lv.8 cost " .. cost)
			end
		end
		if string.find(upgSrc, "{ 30, 50, 75, 110, 160, 230, 320 }", 1, true) == nil then
			table.insert(problems, "Upgrades.luau: Tasche muss bei Stufe 7 (320 kg) enden")
		end
		if string.find(upgSrc, "{ 0, 60, 160, 380, 820, 1750, 4000 }", 1, true) == nil then
			table.insert(problems, "Upgrades.luau: Tasche-Kosten bis Stufe 7 fehlen")
		end
	end

	for _, path in consumers do
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		elseif string.find(fs.readFile(path), "EconomyConfig", 1, true) == nil then
			table.insert(problems, basename(path) .. " does not reference EconomyConfig")
		end
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(checkName, "EconomyConfig strict, Upgrades Lv.8 costs present, services wired")
	end
end

-- 16. BossPhaseConfig & O66 Boss Phase wiring
do
	local checkName = "16. BossPhaseConfig & O66 Boss Phase wiring"
	local configPath = "src/shared/config/BossPhaseConfig.luau"
	local consumers = {
		"src/server/services/TitanShieldService.luau",
		"src/server/services/TitanBossAttackService.luau",
	}
	local adminPath = "src/server/services/AdminTestService.luau"
	local problems: { string } = {}

	if not fs.isFile(configPath) then
		table.insert(problems, "Missing " .. configPath)
	else
		local firstLine = string.match(fs.readFile(configPath), "^([^\r\n]*)") or ""
		if firstLine ~= "--!strict" then
			table.insert(problems, configPath .. " missing --!strict on line 1")
		end
	end

	for _, path in consumers do
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		elseif string.find(fs.readFile(path), "BossPhaseConfig", 1, true) == nil then
			table.insert(problems, basename(path) .. " does not use BossPhaseConfig")
		end
	end

	if not fs.isFile(adminPath) then
		table.insert(problems, "Missing " .. adminPath)
	elseif string.find(fs.readFile(adminPath), "O66_SMOKE_PASS", 1, true) == nil then
		table.insert(problems, "AdminTestService.luau missing O66_SMOKE_PASS")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(
			checkName,
			"BossPhaseConfig strict, shield/attack services wired, O66 smoke flag present"
		)
	end
end

-- 17. Responsive Modal Scale & Weakpoint Combo wiring
do
	local checkName = "17. Responsive Modal Scale & Weakpoint Combo wiring"
	local problems: { string } = {}
	local needles: { { string } } = {
		{ "src/client/ui/UiTheme.luau", "computeResponsiveModalScale" },
		{ "src/client/ui/MainHud.luau", "_initBossPhaseHud" },
		{ "src/server/services/SalvageService.luau", "computeWeakpointComboMult" },
		{ "src/server/services/AdminTestService.luau", "O67_SMOKE_PASS" },
	}
	for _, entry in needles do
		local path, needle = entry[1], entry[2]
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		elseif string.find(fs.readFile(path), needle, 1, true) == nil then
			table.insert(problems, basename(path) .. " missing " .. needle)
		end
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(checkName, "modal scale, boss phase chip, weakpoint combo, O67 smoke present")
	end
end

-- 18. CoopEventConfig & O68 Social Co-op wiring
do
	local checkName = "18. CoopEventConfig & O68 Social Co-op wiring"
	local configPath = "src/shared/config/CoopEventConfig.luau"
	local consumers = {
		"src/server/services/RaidRewardService.luau",
		"src/server/services/CrewService.luau",
		"src/server/services/TitanSpawnerService.luau",
	}
	local adminPath = "src/server/services/AdminTestService.luau"
	local problems: { string } = {}

	if not fs.isFile(configPath) then
		table.insert(problems, "Missing " .. configPath)
	else
		local firstLine = string.match(fs.readFile(configPath), "^([^\r\n]*)") or ""
		if firstLine ~= "--!strict" then
			table.insert(problems, configPath .. " missing --!strict on line 1")
		end
	end

	for _, path in consumers do
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		elseif string.find(fs.readFile(path), "CoopEventConfig", 1, true) == nil then
			table.insert(problems, basename(path) .. " does not use CoopEventConfig")
		end
	end

	if not fs.isFile(adminPath) then
		table.insert(problems, "Missing " .. adminPath)
	elseif string.find(fs.readFile(adminPath), "O68_SMOKE_PASS", 1, true) == nil then
		table.insert(problems, "AdminTestService.luau missing O68_SMOKE_PASS")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(
			checkName,
			"CoopEventConfig strict, raid/crew/titan services wired, O68 smoke present"
		)
	end
end

-- 19. OnboardingConfig & O69 FTUE/Streak wiring
do
	local checkName = "19. OnboardingConfig & O69 FTUE/Streak wiring"
	local configPath = "src/shared/config/OnboardingConfig.luau"
	local consumers = {
		"src/server/services/TutorialService.luau",
		"src/shared/config/DailyRewardConfig.luau",
		"src/client/controllers/FtueGuideController.luau",
	}
	local adminPath = "src/server/services/AdminTestService.luau"
	local problems: { string } = {}

	if not fs.isFile(configPath) then
		table.insert(problems, "Missing " .. configPath)
	else
		local firstLine = string.match(fs.readFile(configPath), "^([^\r\n]*)") or ""
		if firstLine ~= "--!strict" then
			table.insert(problems, configPath .. " missing --!strict on line 1")
		end
	end

	for _, path in consumers do
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		elseif string.find(fs.readFile(path), "OnboardingConfig", 1, true) == nil then
			table.insert(problems, basename(path) .. " does not use OnboardingConfig")
		end
	end

	if not fs.isFile(adminPath) then
		table.insert(problems, "Missing " .. adminPath)
	elseif string.find(fs.readFile(adminPath), "O69_SMOKE_PASS", 1, true) == nil then
		table.insert(problems, "AdminTestService.luau missing O69_SMOKE_PASS")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(
			checkName,
			"OnboardingConfig strict, tutorial/daily/guide wired, O69 smoke present"
		)
	end
end

do
	local checkName = "20. O70 Luau-LSP Hardening & Smoke Flag"
	local adminPath = "src/server/services/AdminTestService.luau"
	local configs = {
		"src/shared/config/EconomyConfig.luau",
		"src/shared/config/BossPhaseConfig.luau",
		"src/shared/config/CoopEventConfig.luau",
		"src/shared/config/OnboardingConfig.luau",
	}
	local problems: { string } = {}

	if not fs.isFile(adminPath) then
		table.insert(problems, "Missing " .. adminPath)
	elseif string.find(fs.readFile(adminPath), "O70_SMOKE_PASS", 1, true) == nil then
		table.insert(problems, "AdminTestService.luau missing O70_SMOKE_PASS")
	end

	for _, path in configs do
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		else
			local _, anyCasts = string.gsub(fs.readFile(path), ":: any", "")
			if anyCasts > 0 then
				table.insert(
					problems,
					string.format("%s has %d ':: any' casts", basename(path), anyCasts)
				)
			end
		end
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(checkName, "O70 smoke present, 0 ':: any' in 4 shared configs")
	end
end

do
	local checkName = "21. O71 Launch-Readiness Checklist & RC1 Version"
	local checklistPath = "docs/LAUNCH_CHECKLIST.md"
	local gameInfoPath = "src/shared/config/GameInfo.luau"
	local adminPath = "src/server/services/AdminTestService.luau"
	local problems: { string } = {}

	if not fs.isFile(checklistPath) then
		table.insert(problems, "Missing " .. checklistPath)
	end

	if not fs.isFile(gameInfoPath) then
		table.insert(problems, "Missing " .. gameInfoPath)
	elseif string.find(fs.readFile(gameInfoPath), "1.0.0-rc1", 1, true) == nil then
		table.insert(problems, "GameInfo.luau missing 1.0.0-rc1")
	end

	if not fs.isFile(adminPath) then
		table.insert(problems, "Missing " .. adminPath)
	elseif string.find(fs.readFile(adminPath), "O71_SMOKE_PASS", 1, true) == nil then
		table.insert(problems, "AdminTestService.luau missing O71_SMOKE_PASS")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(checkName, "LAUNCH_CHECKLIST present, RC1 version, O71 smoke present")
	end
end

do
	local checkName = "22. O72 Instant Action & Wave-2 Polish"
	local problems: { string } = {}
	local newFiles = {
		"src/shared/config/Overhaul72Config.luau",
		"src/server/services/CatapultService.luau",
		"src/server/services/TitanCannonService.luau",
		"src/server/services/WorldPerfAuditService.luau",
		"src/client/ui/Overhaul72Hud.luau",
	}
	for _, path in ipairs(newFiles) do
		if not fs.isFile(path) then
			table.insert(problems, "Missing " .. path)
		else
			local src = fs.readFile(path)
			local firstLine = string.match(src, "^([^\r\n]*)")
			if firstLine ~= "--!strict" then
				table.insert(problems, path .. " missing --!strict on line 1")
			end
			if string.find(src, "Packages.Trove", 1, true) ~= nil then
				table.insert(problems, path .. " uses Packages.Trove")
			end
			if string.find(src, "rbxassetid://", 1, true) ~= nil then
				table.insert(problems, path .. " contains rbxassetid://")
			end
		end
	end

	local configPath = "src/shared/config/Overhaul72Config.luau"
	if fs.isFile(configPath) then
		local cfg = fs.readFile(configPath)
		if
			string.find(cfg, "PITCH_MIN = 0.92", 1, true) == nil
			or string.find(cfg, "PITCH_MAX = 1.08", 1, true) == nil
		then
			table.insert(problems, "Overhaul72Config pitch range not 0.92..1.08")
		end
		if string.find(cfg, "CANNON_DAMAGE_MULT = 1.75", 1, true) == nil then
			table.insert(problems, "Overhaul72Config CANNON_DAMAGE_MULT ~= 1.75")
		end
	end

	local adminPath = "src/server/services/AdminTestService.luau"
	if
		fs.isFile(adminPath)
		and string.find(fs.readFile(adminPath), "O72_SMOKE_PASS", 1, true) == nil
	then
		table.insert(problems, "AdminTestService.luau missing O72_SMOKE_PASS")
	end

	local hudPath = "src/client/ui/MainHud.luau"
	if fs.isFile(hudPath) then
		local _, refs = string.gsub(fs.readFile(hudPath), "Overhaul72Hud", "")
		if refs ~= 1 then
			table.insert(
				problems,
				"MainHud.luau must reference Overhaul72Hud exactly once (found "
					.. tostring(refs)
					.. ")"
			)
		end
	end

	local remotesPath = "src/shared/network/Remotes.luau"
	if fs.isFile(remotesPath) then
		local remotesSrc = fs.readFile(remotesPath)
		for _, name in ipairs({
			"CatapultLaunchFx",
			"TitanCannonState",
			"FriendCoopBonusSync",
			"KoLossOffer",
		}) do
			if string.find(remotesSrc, '"' .. name .. '"', 1, true) == nil then
				table.insert(problems, "Remotes.luau missing " .. name)
			end
		end
	end

	local dataPath = "src/server/services/DataService.luau"
	if
		fs.isFile(dataPath)
		and string.match(fs.readFile(dataPath), "local%s+SCHEMA_VERSION%s*=%s*6%f[%D]") == nil
	then
		table.insert(problems, "SCHEMA_VERSION ~= 6")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(
			checkName,
			"O72 files strict, pitch 0.92..1.08, cannon 1.75, remotes, 1 HUD ref, smoke present"
		)
	end
end

do
	local checkName = "23. O73 Live-Haertung (Cut-Cap, Refund, Catapult-Dwell, Perf-Audit-Fix)"
	local problems: { string } = {}

	local configPath = "src/shared/config/Overhaul73Config.luau"
	if not fs.isFile(configPath) then
		table.insert(problems, "Missing " .. configPath)
	else
		local cfg = fs.readFile(configPath)
		if string.match(cfg, "^([^\r\n]*)") ~= "--!strict" then
			table.insert(problems, configPath .. " missing --!strict")
		end
		for _, needle in ipairs({ "CUT_MULT_CAP", "REFUND_PCT", "CATAPULT_DWELL_SEC" }) do
			if string.find(cfg, needle, 1, true) == nil then
				table.insert(problems, "Overhaul73Config missing " .. needle)
			end
		end
	end

	local salvagePath = "src/server/services/SalvageService.luau"
	if
		fs.isFile(salvagePath)
		and string.find(fs.readFile(salvagePath), "computeCutDamageCap", 1, true) == nil
	then
		table.insert(problems, "SalvageService missing Cut-Cap")
	end

	local auditPath = "src/server/services/WorldPerfAuditService.luau"
	if fs.isFile(auditPath) then
		local audit = fs.readFile(auditPath)
		if string.find(audit, "CollisionFidelity =", 1, true) ~= nil then
			table.insert(problems, "WorldPerfAuditService writes CollisionFidelity (runtime error)")
		end
	end

	for _, newFile in ipairs({
		"src/server/services/ContextOfferService.luau",
		"src/server/services/DuoChallengeService.luau",
		"src/client/ui/ContextOfferHud.luau",
	}) do
		if not fs.isFile(newFile) then
			table.insert(problems, "Missing " .. newFile)
		elseif string.match(fs.readFile(newFile), "^([^\r\n]*)") ~= "--!strict" then
			table.insert(problems, newFile .. " missing --!strict")
		end
	end
	for _, uiFile in ipairs({ "src/client/ui/ChipStack.luau" }) do
		if not fs.isFile(uiFile) then
			table.insert(problems, "Missing " .. uiFile)
		elseif string.match(fs.readFile(uiFile), "^([^\r\n]*)") ~= "--!strict" then
			table.insert(problems, uiFile .. " missing --!strict")
		end
	end
	local audioSrc = "src/client/controllers/AudioEngineController.luau"
	if
		fs.isFile(audioSrc)
		and string.find(fs.readFile(audioSrc), "duckAmbient", 1, true) == nil
	then
		table.insert(problems, "AudioEngineController missing duckAmbient")
	end
	local droneSrc = "src/server/services/CompanionDroneService.luau"
	if
		fs.isFile(droneSrc)
		and string.find(fs.readFile(droneSrc), "withTransferLock", 1, true) == nil
	then
		table.insert(problems, "CompanionDroneService Auto-Haul ohne withTransferLock")
	end
	for _, remoteName in ipairs({ "DroneHaulFx", "ContextOffer", "DuoChallengeSync" }) do
		local remotesFile = "src/shared/network/Remotes.luau"
		if
			fs.isFile(remotesFile)
			and string.find(fs.readFile(remotesFile), '"' .. remoteName .. '"', 1, true) == nil
		then
			table.insert(problems, "Remotes.luau missing " .. remoteName)
		end
	end

	local adminPath = "src/server/services/AdminTestService.luau"
	if
		fs.isFile(adminPath)
		and string.find(fs.readFile(adminPath), "O73_SMOKE_PASS", 1, true) == nil
	then
		table.insert(problems, "AdminTestService.luau missing O73_SMOKE_PASS")
	end

	local remotesPath = "src/shared/network/Remotes.luau"
	if
		fs.isFile(remotesPath)
		and string.find(fs.readFile(remotesPath), '"CatapultLandFx"', 1, true) == nil
	then
		table.insert(problems, "Remotes.luau missing CatapultLandFx")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(
			checkName,
			"Overhaul73Config strict, Cut-Cap wired, no CollisionFidelity write, O73 smoke present"
		)
	end
end

do
	local checkName = "24. O74 Katapult 2.0, Titan-Fenster, Assist, Reduced-Motion"
	local problems: { string } = {}

	for _, newFile in ipairs({
		"src/shared/config/Overhaul74Config.luau",
		"src/server/services/TitanWindowService.luau",
	}) do
		if not fs.isFile(newFile) then
			table.insert(problems, "Missing " .. newFile)
		else
			local text = fs.readFile(newFile)
			if string.match(text, "^([^\r\n]*)") ~= "--!strict" then
				table.insert(problems, newFile .. " missing --!strict")
			end
			if
				string.find(text, "Packages.Trove", 1, true) ~= nil
				or string.find(text, "rbxassetid://", 1, true) ~= nil
			then
				table.insert(problems, newFile .. " enthaelt Packages.Trove oder rbxassetid")
			end
		end
	end

	local cfgPath = "src/shared/config/Overhaul74Config.luau"
	if fs.isFile(cfgPath) then
		local cfg = fs.readFile(cfgPath)
		local _, targetCount = string.gsub(cfg, 'id = "', "")
		if targetCount ~= 3 then
			table.insert(
				problems,
				"Overhaul74Config: genau 3 Katapult-Ziele erwartet (gefunden " .. targetCount .. ")"
			)
		end
		for _, needle in ipairs({
			"RETURN_PAD_POS",
			"PERFECT_COOLDOWN_SEC",
			"TITAN_WINDOW_CUT_MULT",
			"ASSIST_WINDOW_SEC",
		}) do
			if string.find(cfg, needle, 1, true) == nil then
				table.insert(problems, "Overhaul74Config missing " .. needle)
			end
		end
	end

	local function _fileHas(path: string, needle: string): boolean
		return fs.isFile(path) and string.find(fs.readFile(path), needle, 1, true) ~= nil
	end
	if not _fileHas("src/server/services/SalvageService.luau", "TitanWindowService.getCutMult") then
		table.insert(problems, "SalvageService: Titan-Fenster-Multiplikator fehlt")
	end
	if not _fileHas("src/server/services/DuoChallengeService.luau", "recordKo") then
		table.insert(problems, "DuoChallengeService: Assist (recordKo) fehlt")
	end
	if not _fileHas("src/server/services/CatapultService.luau", "_arcClear") then
		table.insert(problems, "CatapultService: Bogen-Verifikation fehlt")
	end
	if not _fileHas("src/client/ui/hud/SettingsWindow.luau", "ReducedMotion") then
		table.insert(problems, "SettingsWindow: Reduced-Motion-Schalter fehlt")
	end
	if not _fileHas("src/client/ui/ChipStack.luau", "TitanWindowChip") then
		table.insert(problems, "ChipStack: TitanWindowChip fehlt")
	end
	if
		not _fileHas("src/client/controllers/CombatVfxController.luau", "MAX_CATAPULT_TRAIL = 12")
	then
		table.insert(problems, "CombatVfxController: MAX_CATAPULT_TRAIL <= 24 erwartet")
	end
	if not _fileHas("src/server/services/DataService.luau", "SCHEMA_VERSION = 6") then
		table.insert(problems, "DataService: SCHEMA_VERSION ~= 6")
	end
	if not _fileHas("src/server/services/AdminTestService.luau", "O74_SMOKE_PASS") then
		table.insert(problems, "AdminTestService.luau missing O74_SMOKE_PASS")
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(
			checkName,
			"3 Ziele, Return-Pad, Titan-Fenster im Cut, Assist, Reduced-Motion, SCHEMA 6, O74 smoke present"
		)
	end
end

do
	local checkName = "25. O75 UI-Kontrast (Text >= 4.5:1 auf allen Panel-Farben)"
	local theme = fs.readFile("src/client/ui/UiTheme.luau")
	local function _color(key: string): { number }?
		local r, g, b =
			string.match(theme, "\n\t" .. key .. " = Color3%.fromRGB%((%d+), (%d+), (%d+)%)")
		if not r then
			return nil
		end
		return { tonumber(r) :: number, tonumber(g) :: number, tonumber(b) :: number }
	end
	local function _lum(c: { number }): number
		local function lin(v: number): number
			local x = v / 255
			return if x <= 0.03928 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4
		end
		return 0.2126 * lin(c[1]) + 0.7152 * lin(c[2]) + 0.0722 * lin(c[3])
	end
	local problems: { string } = {}
	local worst = 99
	for _, textKey in ipairs({ "TEXT_MAIN", "TEXT_DIM" }) do
		for _, bgKey in ipairs({
			"BG_VOID",
			"BG_DARK",
			"BG_PANEL",
			"BG_ELEVATED",
			"BG_CARD",
			"BG_GLASS",
		}) do
			local fg, bg = _color(textKey), _color(bgKey)
			if not fg or not bg then
				table.insert(problems, "Token fehlt: " .. textKey .. "/" .. bgKey)
				continue
			end
			local a, b = _lum(fg), _lum(bg)
			local ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
			worst = math.min(worst, ratio)
			if ratio < 4.5 then
				table.insert(problems, string.format("%s auf %s nur %.2f:1", textKey, bgKey, ratio))
			end
		end
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, "; "))
	else
		recordPass(checkName, string.format("12 Paare geprueft, schlechtestes %.1f:1", worst))
	end
end

-- Keine Lade-Ringe: ein Ring ueber require() beim Laden liess am 2026-12-14 die ganze Anzeige verschwinden.
-- Geprueft werden nur require()-Aufrufe ohne Einrueckung (sie laufen beim Laden der Datei).
do
	local checkName = "Lade-Ringe"
	local byName: { [string]: string } = {}
	for _, path in luauFiles do
		byName[(string.gsub(basename(path), "%.luau$", ""))] = path
	end
	local graph: { [string]: { string } } = {}
	local edges = 0
	for _, path in luauFiles do
		local source = fs.readFile(path)
		local targets: { string } = {}
		local position = 1
		while true do
			local first, last, call = string.find(source, "require(%b())", position)
			if not first or not last or not call then
				break
			end
			position = last + 1
			local lineStart = first
			while lineStart > 1 and string.sub(source, lineStart - 1, lineStart - 1) ~= "\n" do
				lineStart -= 1
			end
			if string.match(string.sub(source, lineStart, lineStart), "%s") then
				continue
			end
			local target: string? = nil
			for quoted in string.gmatch(call, '"([%w_]+)"') do
				target = quoted
			end
			target = target or string.match(call, "%.([%w_]+)%s*%)$")
			local targetPath = if target then byName[target] else nil
			if targetPath and targetPath ~= path then
				table.insert(targets, targetPath)
				edges += 1
			end
		end
		graph[path] = targets
	end
	local state: { [string]: number } = {}
	local trail: { string } = {}
	local ring: string? = nil
	local function visit(node: string)
		state[node] = 1
		table.insert(trail, basename(node))
		for _, target in graph[node] or {} do
			if ring then
				break
			end
			if state[target] == 1 then
				ring = table.concat(trail, " -> ") .. " -> " .. basename(target)
			elseif not state[target] then
				visit(target)
			end
		end
		table.remove(trail)
		state[node] = 2
	end
	for _, path in luauFiles do
		if not state[path] and not ring then
			visit(path)
		end
	end
	if ring then
		recordFail(checkName, ring)
	elseif edges < 100 then
		recordFail(
			checkName,
			"nur " .. edges .. " Kanten erkannt: der Test liest die require-Zeilen nicht mehr"
		)
	else
		recordPass(checkName, edges .. " Lade-Kanten, kein Ring")
	end
end

-- 27. Doku-Abgleich: Zahlen stammen aus dem Code, Verweise zeigen auf echte Dateien
do
	local checkName = "27. Doku-Abgleich (Zahlen und tote Verweise)"
	local zahlen = require("../tools/docs_zahlen")
	local problems: { string } = {}

	local zahlenPath = "docs/ZAHLEN.md"
	if not fs.isFile(zahlenPath) then
		table.insert(problems, zahlenPath .. " fehlt (lune run tools/docs_zahlen_schreiben.luau)")
	else
		local have = string.gsub(fs.readFile(zahlenPath), "\r", "")
		if have ~= zahlen.build() then
			table.insert(
				problems,
				"docs/ZAHLEN.md ist veraltet: lune run tools/docs_zahlen_schreiben.luau"
			)
		end
	end

	local liveDocs = {
		"CLAUDE.md",
		".claude/rules/scraptitan-laws.md",
		"docs/AGENT_HANDOFF.md",
		"docs/BESTAND.md",
		"docs/WERKZEUGE.md",
		"docs/ZAHLEN.md",
	}
	local prefixes = { "src/", "tools/", "tests/", "docs/", "assets/", ".claude/" }
	local refs = 0
	for _, doc in liveDocs do
		if not fs.isFile(doc) then
			table.insert(problems, "Doku fehlt: " .. doc)
			continue
		end
		for ref in string.gmatch(fs.readFile(doc), "`([^`\n]+)`") do
			local isPath = false
			for _, prefix in prefixes do
				if string.sub(ref, 1, #prefix) == prefix then
					isPath = true
				end
			end
			if
				isPath
				and not string.find(ref, "[%*<> ]")
				and not string.find(ref, "...", 1, true)
				and (string.find(ref, "%.%w+$") or string.sub(ref, -1) == "/")
			then
				refs += 1
				if not (fs.isFile(ref) or fs.isDir(ref)) then
					table.insert(problems, doc .. " verweist auf fehlende Datei " .. ref)
				end
			end
		end
	end

	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(
			checkName,
			refs
				.. " Verweise in "
				.. #liveDocs
				.. " Dokumenten gefunden, alle da; ZAHLEN.md aktuell"
		)
	end
end

-- 28. Entwickler-Konsole: nur Besitzer, nur Server entscheidet, LIVE gesperrt, Selbsttest eingebunden
do
	local checkName = "28. DevConsole: Besitzer-Pruefung, Server-Hoheit, Selbsttest"
	local problems: { string } = {}
	local server = fs.readFile("src/server/services/DevConsoleService.luau")
	local window = fs.readFile("src/client/ui/hud/DevConsoleWindow.luau")
	local controller = fs.readFile("src/client/controllers/DevConsoleController.luau")
	local admin = fs.readFile("src/server/services/AdminTestService.luau")
	local remotes = fs.readFile("src/shared/network/Remotes.luau")

	local handleStart = string.find(server, "local function _handle(", 1, true)
	local ownerCheck = if handleStart
		then string.find(server, "if not _isOwner(player) then", handleStart, true)
		else nil
	local firstAction = if handleStart
		then string.find(server, "_actions[name]", handleStart, true)
		else nil
	if not (ownerCheck and firstAction and ownerCheck < firstAction) then
		table.insert(problems, "Besitzer-Pruefung steht nicht vor der Aktionsausfuehrung")
	end
	if not string.find(server, '"NotOwner"', 1, true) then
		table.insert(problems, "Nicht-Besitzer wird nicht protokolliert")
	end
	for _, needle in
		{ "SecurityAudit.createLimiter", "PlayerRemoving", "_validParams", "LIVE ist gesperrt" }
	do
		if not string.find(server, needle, 1, true) then
			table.insert(problems, "Server fehlt: " .. needle)
		end
	end
	for _, name in { "DevConsoleAction", "DevConsoleState" } do
		if not string.find(remotes, '"' .. name .. '"', 1, true) then
			table.insert(problems, "Remote fehlt: " .. name)
		end
	end
	-- jede Aktion, die etwas aendert, muss als veraenderlich markiert sein (LIVE-Sperre)
	local defs, mutating = 0, 0
	for flag in string.gmatch(server, '_def%("[%w_]+", (%a+),') do
		defs += 1
		if flag == "true" then
			mutating += 1
		end
	end
	if defs < 15 then
		table.insert(problems, "zu wenige Aktionen registriert: " .. defs)
	end
	-- der Client darf nie selbst Werte setzen
	for _, forbidden in { ".profile", "PlayerDataService", "session.cash", "DataService" } do
		if string.find(window, forbidden, 1, true) then
			table.insert(problems, "Fenster greift selbst auf Daten zu: " .. forbidden)
		end
	end
	if not string.find(controller, 'payload.kind ~= "init"', 1, true) then
		table.insert(problems, "Controller baut Konsole ohne Server-Freigabe")
	end
	if not string.find(admin, "DevConsoleService.selfTest(player)", 1, true) then
		table.insert(problems, "Selbsttest ist nicht im Rauchtest eingebunden")
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(
			checkName,
			defs
				.. " Aktionen ("
				.. mutating
				.. " veraendernd), Besitzer-Pruefung vor Ausfuehrung, Client ohne Datenzugriff"
		)
	end
end

-- 29. Weltausbau: Zonen-Daten vollstaendig, verbunden, Fortschritt steigt
do
	local checkName = "29. WorldConfig: Zonen vollstaendig, verbunden, Zeit und Geld steigen"
	local src = fs.readFile("src/shared/config/WorldConfig.luau")
	local problems: { string } = {}
	local ids: { [string]: boolean } = {}
	local zones: { { id: string, order: number, hours: number, cash: number, block: string } } = {}
	for block in string.gmatch(src, "zone%(%{(.-)\n\t%}%),") do
		local id = string.match(block, 'id = "(%w+)"')
		local order = tonumber(string.match(block, "order = (%d+)"))
		local hours = tonumber(string.match(block, "targetHoursToReach = ([%d%.]+)"))
		local cash = tonumber(string.match(block, "cashMult = ([%d%.]+)"))
		if id and order and hours and cash then
			ids[id] = true
			table.insert(
				zones,
				{ id = id, order = order, hours = hours, cash = cash, block = block }
			)
		else
			table.insert(problems, "Zone mit fehlenden Pflichtfeldern")
		end
	end
	if #zones < 10 then
		table.insert(problems, "weniger als 10 Zonen: " .. #zones)
	end
	local prevHours, prevCash = -1, 0
	for _, z in zones do
		-- Hauptreihe (1..9): Zeit bis Ankunft und Geld-Faktor steigen streng
		if z.order <= 9 then
			if z.hours <= prevHours and z.order > 1 then
				table.insert(problems, z.id .. ": Zeit steigt nicht")
			end
			if z.cash <= prevCash then
				table.insert(problems, z.id .. ": Geld-Faktor steigt nicht")
			end
			prevHours, prevCash = z.hours, z.cash
		end
		for _, field in { "bossId", "markId", "secret", "mood" } do
			if not string.find(z.block, field .. ' = "', 1, true) then
				table.insert(problems, z.id .. ": " .. field .. " fehlt")
			end
		end
		local wildlife = string.match(z.block, "wildlife = %{(.-)%}") or ""
		local species = 0
		for _ in string.gmatch(wildlife, '"%w+"') do
			species += 1
		end
		if species < 10 then
			table.insert(problems, z.id .. ": weniger als 10 Lebewesen-Arten")
		end
		local enemies = string.match(z.block, "enemyIds = %{(.-)%}") or ""
		local enemyCount = 0
		for _ in string.gmatch(enemies, '"%w+"') do
			enemyCount += 1
		end
		if enemyCount < 4 then
			table.insert(problems, z.id .. ": weniger als 4 Gegnerarten")
		end
		local linkCount = 0
		for target in string.gmatch(z.block, 'to = "(%w+)"') do
			linkCount += 1
			if not ids[target] then
				table.insert(problems, z.id .. ": Verbindung zu unbekannter Zone " .. target)
			end
		end
		if linkCount == 0 then
			table.insert(problems, z.id .. ": keine Verbindung")
		end
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(checkName, #zones .. " Zonen, alle verbunden, Zeit und Geld-Faktor steigen")
	end
end

-- 30. Karte und Schnellreise: Server entscheidet, Limiter, Aufraeumen, Preis ueber spendCash
do
	local checkName =
		"30. ZoneTravel: Limiter, isAlive, spendCash, Remotes, Client ohne Datenzugriff"
	local svc = fs.readFile("src/server/services/ZoneTravelService.luau")
	local remotes = fs.readFile("src/shared/network/Remotes.luau")
	local window = fs.readFile("src/client/ui/hud/ZoneMapWindow.luau")
	local problems: { string } = {}
	for _, need in
		{
			'createLimiter("ZoneMap"',
			"_mapLimiter.clear(player)",
			"SecurityAudit.isAlive(player)",
			"PlayerDataService.spendCash(player, fee)",
			"isValidString(id",
		}
	do
		if not string.find(svc, need, 1, true) then
			table.insert(problems, "ZoneTravelService ohne " .. need)
		end
	end
	for _, name in { '"ZoneMapAction"', '"ZoneMapState"' } do
		if not string.find(remotes, name, 1, true) then
			table.insert(problems, "Remote fehlt: " .. name)
		end
	end
	for _, forbidden in { "PlayerDataService", "session.cash", "DataService", ".profile" } do
		if string.find(window, forbidden, 1, true) then
			table.insert(problems, "Karte greift selbst auf Daten zu: " .. forbidden)
		end
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(checkName, "Server-Hoheit, Limiter mit Aufraeumen, Preis ueber spendCash")
	end
end

-- 31. Gegner: mindestens 10 Arten, jede mit Beute, Warnzeit, Schaden im Rahmen, Verhalten bekannt
do
	local checkName = "31. EnemyConfig: 10 Arten, Beute, Warnzeit, Schaden <= 20, Zonen abgedeckt"
	local src = string.gsub(fs.readFile("src/shared/config/EnemyConfig.luau"), "\r\n", "\n")
	local worldSrc = fs.readFile("src/shared/config/WorldConfig.luau")
	local service = fs.readFile("src/server/services/EnemyService.luau")
	local salvage = fs.readFile("src/server/services/SalvageService.luau")
	local problems: { string } = {}
	local known = {
		chaser = true,
		tank = true,
		swarm = true,
		jumper = true,
		charger = true,
		spitter = true,
		lurker = true,
		bloom = true,
		mender = true,
		thief = true,
	}
	local ids: { [string]: boolean } = {}
	local count = 0
	for block in string.gmatch(src, "\n\t%{\n\t\tid = (.-)\n\t%},") do
		local id = string.match(block, '^"(%w+)"')
		if id then
			ids[id] = true
			count += 1
			local behavior = string.match(block, 'behavior = "(%w+)"')
			if not behavior or not known[behavior] then
				table.insert(problems, id .. ": Verhalten unbekannt")
			end
			local damage = tonumber(string.match(block, "damage = (%d+)"))
			local windup = tonumber(string.match(block, "windup = ([%d%.]+)"))
			local hp = tonumber(string.match(block, "hp = (%d+)"))
			local loot = tonumber(string.match(block, "lootValue = (%d+)"))
			if not damage or damage > 20 then
				table.insert(problems, id .. ": Schaden fehlt oder > 20")
			end
			if not windup or windup < 0.4 then
				table.insert(problems, id .. ": Warnzeit zu kurz")
			end
			if not hp or hp <= 0 or not loot or loot <= 0 then
				table.insert(problems, id .. ": Leben oder Beute fehlt")
			end
			if not string.find(block, 'weakness = "', 1, true) then
				table.insert(problems, id .. ": Schwaeche fehlt")
			end
		end
	end
	if count < 10 then
		table.insert(problems, "weniger als 10 Arten: " .. count)
	end
	for _, zoneId in { "GearDesert", "AcidSwamp" } do
		local list = string.match(worldSrc, 'id = "' .. zoneId .. '".-enemyIds = %{(.-)%}') or ""
		for enemy in string.gmatch(list, '"(%w+)"') do
			if not ids[enemy] then
				table.insert(problems, zoneId .. " nennt unbekannten Gegner " .. enemy)
			end
		end
	end
	if not string.find(service, "math.min(amount, MAX_DAMAGE)", 1, true) then
		table.insert(problems, "Schaden-Deckel fehlt")
	end
	if not string.find(salvage, 'GetAttribute("IsZoneEnemy")', 1, true) then
		table.insert(problems, "SalvageService leitet Treffer nicht weiter")
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(checkName, count .. " Arten, alle mit Beute, Warnzeit, Schwaeche und Verhalten")
	end
end

-- 32. Bosse: drei Phasen mit sinkender Schwelle, Warnzeit, Schaden im Rahmen, Belohnung
do
	local checkName = "32. BossConfig: 3 Bosse, je 3 Phasen, Warnzeit, Schaden <= 30, Belohnung"
	local src = string.gsub(fs.readFile("src/shared/config/BossConfig.luau"), "\r\n", "\n")
	local service = fs.readFile("src/server/services/BossService.luau")
	local salvage = fs.readFile("src/server/services/SalvageService.luau")
	local world = fs.readFile("src/shared/config/WorldConfig.luau")
	local problems: { string } = {}
	local count = 0
	for block in string.gmatch(src, "\n\t{\n\t\tid = (.-)\n\t},") do
		local id = string.match(block, '^"([%w_]+)"')
		if id then
			count += 1
			-- Welt-Bosse gehoeren zu keiner Zone, brauchen dafuer eigenen Platz und Zugang
			if string.find(block, 'zone = "World"', 1, true) then
				if
					not string.find(block, "center = Vector3", 1, true)
					or not string.find(block, "home = Vector3", 1, true)
				then
					table.insert(problems, id .. ": Welt-Boss ohne Platz oder Zugang")
				end
			elseif not string.find(world, 'bossId = "' .. id .. '"', 1, true) then
				table.insert(problems, id .. ": in keiner Zone")
			end
			local thresholds: { number } = {}
			for value in string.gmatch(block, "threshold = ([%d%.]+)") do
				table.insert(thresholds, tonumber(value) :: number)
			end
			if
				#thresholds ~= 3
				or not (thresholds[1] == 1 and thresholds[2] < 1 and thresholds[3] < thresholds[2])
			then
				table.insert(problems, id .. ": Phasen falsch")
			end
			for kind, windup, damage in string.gmatch(block, 'attack%("(%a+)", ([%d%.]+), (%d+)') do
				if (tonumber(windup) :: number) < 0.8 or (tonumber(damage) :: number) > 30 then
					table.insert(problems, id .. ": " .. kind .. " zu schnell oder zu stark")
				end
			end
			for _, field in { "reward", "firstBonus", "lootValue", "lootCount", "respawn", "hp" } do
				if (tonumber(string.match(block, "\n\t\t" .. field .. " = (%d+)")) or 0) <= 0 then
					table.insert(problems, id .. ": " .. field .. " fehlt")
				end
			end
		end
	end
	if count < 3 then
		table.insert(problems, "weniger als 3 Bosse: " .. count)
	end
	if not string.find(service, "math.min(amount, BossConfig.MAX_DAMAGE)", 1, true) then
		table.insert(problems, "Schaden-Deckel fehlt")
	end
	if not string.find(service, "table.find(_inside(arena, 6), player)", 1, true) then
		table.insert(problems, "Treffer von ausserhalb der Arena moeglich")
	end
	if not string.find(salvage, 'GetAttribute("IsZoneBoss")', 1, true) then
		table.insert(problems, "SalvageService leitet Treffer nicht weiter")
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(checkName, count .. " Bosse mit je 3 Phasen")
	end
end

-- 33. Werkstatt: 6 Teile, 5 Stufen, Preise steigen, Server prueft Geld und Material
do
	local checkName = "33. GearConfig: 6 Teile, Kosten steigen, Server bucht Geld und Material"
	local src = fs.readFile("src/shared/config/GearConfig.luau")
	local service = fs.readFile("src/server/services/GearService.luau")
	local problems: { string } = {}
	local pieces = 0
	for _ in string.gmatch(src, 'stat = "%a+",') do
		pieces += 1
	end
	if pieces < 6 then
		table.insert(problems, "weniger als 6 Teile")
	end
	local last, rows = 0, 0
	for cash, gear, amount in string.gmatch(src, "{ cash = (%d+), gear = (%d+), amount = (%d+) }") do
		rows += 1
		local value = tonumber(cash) :: number
		if
			value < last * 3
			or (tonumber(gear) :: number) <= 0
			or (tonumber(amount) :: number) <= 0
		then
			table.insert(problems, "Stufe " .. rows .. " zu billig oder ohne Material")
		end
		last = value
	end
	if rows ~= 5 then
		table.insert(problems, "keine 5 Stufen")
	end
	for _, needle in
		{
			"PlayerDataService.spendCash(player, cost.cash)",
			"gears < cost.gear or extra < cost.amount",
			"SecurityAudit.isValidString(id, 20)",
			"_limiter.clear(player)",
		}
	do
		if not string.find(service, needle, 1, true) then
			table.insert(problems, "fehlt: " .. needle)
		end
	end
	if #problems > 0 then
		recordFail(checkName, table.concat(problems, " | "))
	else
		recordPass(checkName, pieces .. " Teile, 5 Stufen")
	end
end

-- 34. Weltausbau W6: Angebote ohne Artikel-Nummer, dokumentiert, Beschleuniger begrenzt
do
	local checkName = "34. Shop: Angebote dokumentiert, Platzhalter, Beschleuniger begrenzt"
	local boost = fs.readFile("src/shared/config/BoostConfig.luau")
	local store = fs.readFile("src/shared/config/Monetization.luau")
	local page = fs.readFile("docs/wirtschaft/shop.md")
	local problems: { string } = {}
	local count = 0
	for key in string.gmatch(boost, 'key = "(%w+)"') do
		count += 1
		if not string.find(store, key .. " = table.freeze", 1, true) then
			table.insert(problems, key .. " fehlt in Monetization")
		end
		if not string.find(page, key, 1, true) then
			table.insert(problems, key .. " fehlt in shop.md")
		end
	end
	if count < 7 then
		table.insert(problems, "weniger als 7 Angebote: " .. count)
	end
	if not string.find(boost, "MAX_SECONDS = 24 * 3600", 1, true) then
		table.insert(problems, "Obergrenze 24 Stunden fehlt")
	end
	if
		not string.find(fs.readFile("src/server/services/BoostService.luau"), "IsStudio()", 1, true)
	then
		table.insert(problems, "Gratis-Test ist nicht auf Studio begrenzt")
	end
	if #problems == 0 then
		recordPass(checkName, "Angebote dokumentiert")
	else
		recordFail(checkName, table.concat(problems, "; "))
	end
end

-- 35. Weltausbau W7: Begleiter und Stufen-Erfolge
do
	local checkName =
		"35. Sammlung: 8 Begleiter, Stufen-Erfolge ohne Talent-Punkte, begrenzte Meldungen"
	local pets = fs.readFile("src/shared/config/PetConfig.luau")
	local goals = fs.readFile("src/shared/config/AchievementConfig.luau")
	local service = fs.readFile("src/server/services/AchievementService.luau")
	local problems: { string } = {}
	local count = 0
	for _ in string.gmatch(pets, 'pet%(%s*"%a+"') do
		count += 1
	end
	if count < 8 then
		table.insert(problems, "weniger als 8 Begleiter: " .. count)
	end
	if not string.find(goals, "spReward = 0,", 1, true) then
		table.insert(problems, "Stufen-Erfolge duerfen keine Talent-Punkte geben")
	end
	if not string.find(service, "news >= 2", 1, true) then
		table.insert(problems, "Erfolge je Durchlauf nicht begrenzt")
	end
	if #problems == 0 then
		recordPass(checkName, count .. " Begleiter")
	else
		recordFail(checkName, table.concat(problems, "; "))
	end
end

-- 36. UI-Bilder: jeder Eintrag in UiKitDaten hat eine Kennung, jeder im Code genannte Bildname existiert
do
	local checkName = "36. UI-Bilder: Daten, Kennungen und im Code genannte Namen stimmen ueberein"
	local daten = fs.readFile("src/client/ui/UiKitDaten.luau")
	local assets = fs.readFile("src/shared/config/AsphaltPbrAssets.luau")
	local problems: { string } = {}
	local shortNames: { [string]: boolean } = {}
	local count = 0
	for key in string.gmatch(daten, '%["(UI_[^"]+)"%] = {') do
		count += 1
		if not string.find(assets, '["' .. key .. '"]', 1, true) then
			table.insert(problems, "ohne Kennung: " .. key)
		end
		local short = string.sub(key, 4)
		-- genau wie UiKit (_short): Groesse, dann _01 beziehungsweise _128 abschneiden
		short = string.gsub(short, "_%d+x%d+$", "")
		short = string.gsub(short, "_01$", "")
		short = string.gsub(short, "_128$", "")
		shortNames[short] = true
	end
	local used: { [string]: string } = {}
	local files: { string } = {}
	collectLuauFiles("src/client", files)
	for _, path in files do
		if not string.find(path, "UiKitDaten", 1, true) then
			local src = fs.readFile(path)
			for name in string.gmatch(src, 'UiKit%.image%(%s*"([%w_%-]+)"%s*%)') do
				used[name] = path
			end
			for name in string.gmatch(src, 'UiKit%.skinFrame%([%w_%.]+,%s*"([%w_%-]+)"%s*%)') do
				used[name] = path
			end
			for name in string.gmatch(src, 'WindowKit%.card%([%w_%.]+,%s*"([%w_%-]+)"%s*%)') do
				used[name] = path
			end
			for name in string.gmatch(src, 'UiKit%.skinExisting%([%w_%.]+,%s*"([%w_%-]+)"%s*%)') do
				used["Knopf_" .. name .. "_Normal"] = path
			end
			for name in string.gmatch(src, 'UiKit%.skinButton%([^"\n]-"[^"]*",%s*"([%w_%-]+)"') do
				used["Knopf_" .. name .. "_Normal"] = path
			end
		end
	end
	local usedCount = 0
	for _ in used do
		usedCount += 1
	end
	if usedCount < 8 then
		table.insert(problems, "Muster finden zu wenige Bildnamen im Code: " .. usedCount)
	end
	for name, path in used do
		if not shortNames[name] and not string.find(name, "^Hintergrund_Ladebildschirm") then
			table.insert(problems, string.format("%s nennt unbekanntes Bild %s", path, name))
		end
	end
	if #problems == 0 then
		recordPass(checkName, count .. " Bilder, " .. usedCount .. " genannte Namen vorhanden")
	else
		recordFail(checkName, table.concat(problems, "; "))
	end
end

-- 37. Claude-Design-Modelle: jede GLB hat eindeutige Teilnamen und bleibt im Dreiecksbudget; ab Lauf v2 und im Ordner ausgabe mit 8 Clips, extras, Vertexfarben und Blick -Z
do
	local checkName =
		"37. Claude-Design-GLB: Namen eindeutig, Dreiecke im Budget, v2 und ausgabe mit Clips, extras, Vertexfarben"
	local serde = require("@lune/serde")
	local problems: { string } = {}
	local files = 0
	local budgets: { [string]: number } =
		{ ENEMY = 2500, BOSS = 5000, TITAN = 8000, COMPANION = 3000 }
	local specs = {
		{ dir = "docs/neubau-360/modelle/claude_design", strict = false },
		{ dir = "docs/neubau-360/modelle/claude_design/ausgabe", strict = true },
	}
	for _, spec in specs do
		local dir = spec.dir
		if not fs.isDir(dir) then
			continue
		end
		for _, entry in fs.readDir(dir) do
			if string.match(entry, "%.glb$") then
				files += 1
				local data = fs.readFile(dir .. "/" .. entry)
				if string.sub(data, 1, 4) ~= "glTF" then
					table.insert(problems, entry .. ": keine GLB")
					continue
				end
				local jsonLen = string.unpack("<I4", data, 13)
				local json = serde.decode("json", string.sub(data, 21, 20 + jsonLen))
				local budget = 2500
				if spec.strict then
					local manifestPath = dir
						.. "/"
						.. string.gsub(
							string.gsub(
								string.gsub(entry, "_spielnamen%.glb$", ".glb"),
								"_roblox%.glb$",
								".glb"
							),
							"%.glb$",
							"_manifest.json"
						)
					if fs.isFile(manifestPath) then
						local manifest = serde.decode("json", fs.readFile(manifestPath))
						budget = budgets[string.upper(tostring(manifest.type))] or 2500
					end
				elseif string.find(entry, "boss", 1, true) then
					budget = 5000
				elseif string.find(entry, "titan", 1, true) then
					budget = 8000
				elseif string.find(entry, "companion", 1, true) then
					budget = 3000
				end
				local seen: { [string]: boolean } = {}
				local tris = 0
				local withExtras = 0
				local meshNodes = 0
				local withColor = 0
				for _, node in json.nodes do
					if seen[node.name] then
						table.insert(problems, entry .. ": doppelter Teilname " .. node.name)
					end
					seen[node.name] = true
					if node.mesh ~= nil then
						meshNodes += 1
						if node.extras ~= nil then
							withExtras += 1
						end
						for _, prim in json.meshes[node.mesh + 1].primitives do
							if prim.attributes.COLOR_0 ~= nil then
								withColor += 1
							end
							local acc = if prim.indices ~= nil
								then json.accessors[prim.indices + 1]
								else json.accessors[prim.attributes.POSITION + 1]
							tris += acc.count // 3
						end
					elseif spec.strict and node.extras ~= nil and node.extras.front ~= nil then
						if node.extras.front ~= "-Z" then
							table.insert(
								problems,
								entry .. ": Blick " .. tostring(node.extras.front) .. " statt -Z"
							)
						end
					end
				end
				if tris > budget then
					table.insert(
						problems,
						string.format("%s: %d Dreiecke, Budget %d", entry, tris, budget)
					)
				end
				if
					spec.strict or (string.find(entry, "_v%d") and not string.find(entry, "_v1"))
				then
					local clips = if json.animations then #json.animations else 0
					if clips < 8 then
						table.insert(
							problems,
							string.format("%s: nur %d Clips (8 erwartet)", entry, clips)
						)
					end
					if withExtras ~= meshNodes then
						table.insert(
							problems,
							string.format(
								"%s: %d von %d Teilen ohne extras",
								entry,
								meshNodes - withExtras,
								meshNodes
							)
						)
					end
				end
				if spec.strict and withColor < meshNodes then
					table.insert(
						problems,
						string.format(
							"%s: %d von %d Teilen ohne Vertexfarben COLOR_0",
							entry,
							meshNodes - withColor,
							meshNodes
						)
					)
				end
			end
		end
	end
	if files == 0 then
		table.insert(problems, "keine GLB in claude_design")
	end
	if #problems == 0 then
		recordPass(checkName, files .. " GLB geprueft")
	else
		recordFail(checkName, table.concat(problems, "; "))
	end
end

-- 38. Gegner-Animationen: Daten in src/shared/config/EnemyClips stimmen in sich (Eltern, Bildzahl, Laengen, Quaternionen), der Schalter existiert und ist bei Auslieferung aus
do
	local checkName =
		"38. Gegner-Animationen: Rig-Daten stimmig, Schalter ENEMY_ANIMATIONS vorhanden und aus"
	local problems: { string } = {}
	local dir = "src/shared/config/EnemyClips"
	local files = 0
	local enemyConfig = fs.readFile("src/shared/config/EnemyConfig.luau")
	local function numbers(list: string): { number }
		local out: { number } = {}
		for token in string.gmatch(list, "[%-%d%.eE]+") do
			local n = tonumber(token)
			if n then
				table.insert(out, n)
			end
		end
		return out
	end
	if fs.isDir(dir) then
		for _, entry in fs.readDir(dir) do
			if not string.match(entry, "%.luau$") then
				continue
			end
			files += 1
			local id = string.gsub(entry, "%.luau$", "")
			local text = fs.readFile(dir .. "/" .. entry)
			if string.sub(text, 1, 9) ~= "--!strict" then
				table.insert(problems, entry .. ": kein --!strict")
			end
			if not string.find(enemyConfig, 'id = "' .. id .. '"', 1, true) then
				table.insert(problems, entry .. ": keine Art mit dieser Id in EnemyConfig")
			end
			local rig: { [string]: string } = {}
			local rigCount = 0
			local inClips = false
			local clip: string? = nil
			local fps, frames, duration = 0, 0, 0
			local clipsSeen = 0
			for line in string.gmatch(text, "[^\n]+") do
				if string.find(line, "^local clips") then
					inClips = true
				end
				if not inClips then
					local name, parent, pivot = string.match(
						line,
						'^%s*%["([^"]+)"%] = { parent = "([^"]*)", pivot = {([^}]*)} },'
					)
					if name then
						rig[name] = parent
						rigCount += 1
						if #numbers(pivot) ~= 3 then
							table.insert(
								problems,
								entry .. ": pivot von " .. name .. " hat nicht 3 Zahlen"
							)
						end
					end
				else
					local clipName = string.match(line, '^\t%["([^"]+)"%] = {$')
					if clipName then
						clip = clipName
						clipsSeen += 1
					end
					local d, f, fr = string.match(
						line,
						"duration = ([%d%.]+), loop = %a+, fps = (%d+), frames = (%d+),"
					)
					if d then
						duration, fps, frames =
							tonumber(d) :: number, tonumber(f) :: number, tonumber(fr) :: number
						if math.abs(frames - (math.ceil(duration * fps) + 1)) > 1 then
							table.insert(
								problems,
								entry
									.. " "
									.. tostring(clip)
									.. ": frames passt nicht zu duration und fps"
							)
						end
					end
					local part, p, r = string.match(
						line,
						'^\t\t\t%["([^"]+)"%] = { p = {([^}]*)}, r = {([^}]*)} },'
					)
					if part then
						local pn, rn = #numbers(p), #numbers(r)
						if rig[part] == nil then
							table.insert(
								problems,
								entry
									.. " "
									.. tostring(clip)
									.. ": Teil "
									.. part
									.. " nicht im Rig"
							)
						end
						if pn % 3 ~= 0 or (pn > 3 and pn // 3 ~= frames) then
							table.insert(
								problems,
								entry .. " " .. tostring(clip) .. ": p-Laenge bei " .. part
							)
						end
						if rn % 4 ~= 0 or (rn > 4 and rn // 4 ~= frames) then
							table.insert(
								problems,
								entry .. " " .. tostring(clip) .. ": r-Laenge bei " .. part
							)
						end
						local q = numbers(r)
						for i = 1, #q - 3, 4 do
							local len =
								math.sqrt(q[i] ^ 2 + q[i + 1] ^ 2 + q[i + 2] ^ 2 + q[i + 3] ^ 2)
							if math.abs(len - 1) > 0.01 then
								table.insert(
									problems,
									entry
										.. " "
										.. tostring(clip)
										.. ": Quaternion von "
										.. part
										.. " nicht normiert"
								)
								break
							end
						end
					end
				end
			end
			for name, parent in rig do
				if parent ~= "" and rig[parent] == nil then
					table.insert(
						problems,
						entry .. ": Eltern-Teil " .. parent .. " von " .. name .. " fehlt"
					)
				end
			end
			if rigCount == 0 or clipsSeen == 0 then
				table.insert(problems, entry .. ": kein Rig oder keine Clips gelesen")
			end
			for _, need in { "idle", "attack", "death" } do
				if not string.find(text, '\t["' .. need .. '"] = {', 1, true) then
					table.insert(problems, entry .. ": Clip " .. need .. " fehlt")
				end
			end
		end
	end
	local flags = fs.readFile("src/shared/config/FeatureFlags.luau")
	if not string.find(flags, "ENEMY_ANIMATIONS = false", 1, true) then
		table.insert(
			problems,
			"FeatureFlags.ENEMY_ANIMATIONS fehlt oder ist nicht false (Auslieferung)"
		)
	end
	if
		not string.find(
			fs.readFile("src/server/services/EnemyService.luau"),
			"FeatureFlags.ENEMY_ANIMATIONS",
			1,
			true
		)
	then
		table.insert(problems, "EnemyService fragt den Schalter nicht ab")
	end
	if files == 0 then
		table.insert(problems, "keine Dateien in EnemyClips")
	end
	if #problems == 0 then
		recordPass(checkName, files .. " Gegner mit Rig, Schalter aus")
	else
		recordFail(checkName, table.concat(problems, "; "))
	end
end

stdio.write(string.format("\nSummary:%d passed, %d failed\n", passed, failed))
if failed > 0 then
	process.exit(1)
end
process.exit(0)
