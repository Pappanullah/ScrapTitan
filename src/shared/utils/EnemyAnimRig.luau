--!strict
-- Abspiel-Bausteine fuer Gegner-Animationen aus Claude-Design-Modellen (Daten: config/EnemyClips/<Id>).
-- Server: attach() ersetzt die Schweissnaehte der Teile durch eine Motor6D-Kette (nur wenn FeatureFlags.ENEMY_ANIMATIONS an).
-- Client: prepare() wandelt die Zahlenlisten in CFrames, pose() liefert den Transform eines Teils zum Zeitpunkt t.
-- Skalierung der Clips entfaellt (Motor6D kann sie nicht).

local EnemyAnimRig = {}

export type Data = {
	rig: { [string]: { parent: string, pivot: { number } } },
	clips: {
		[string]: {
			duration: number,
			loop: boolean,
			fps: number,
			frames: number,
			parts: { [string]: { p: { number }, r: { number } } },
		},
	},
}

export type ClipRt = {
	duration: number,
	loop: boolean,
	frames: number,
	parts: { [number]: { CFrame } },
}

export type Runtime = {
	names: { string },
	clips: { [string]: ClipRt },
}

local JOINT_NAME = "AnimJoint"

function EnemyAnimRig.jointName(): string
	return JOINT_NAME
end

function EnemyAnimRig.load(id: string): Data?
	local shared = script.Parent and script.Parent.Parent
	local config = shared and shared:FindFirstChild("config")
	local folder = config and config:FindFirstChild("EnemyClips")
	local module = folder and folder:FindFirstChild(id)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, data = pcall(require, module)
	if not ok then
		return nil
	end
	return data :: Data
end

-- Server: gibt die Anzahl der Gelenke zurueck. Teile ohne Eintrag im Rig behalten ihre Schweissnaht.
function EnemyAnimRig.attach(root: BasePart, parts: { BasePart }, data: Data): number
	local byName: { [string]: BasePart } = {}
	for _, part in parts do
		byName[part.Name] = part
	end
	local count = 0
	for _, part in parts do
		local info = data.rig[part.Name]
		if info then
			local parent: BasePart = root
			if info.parent ~= "" and byName[info.parent] then
				parent = byName[info.parent]
			end
			local pivot = CFrame.new(info.pivot[1], info.pivot[2], info.pivot[3])
			local joint = Instance.new("Motor6D")
			joint.Name = JOINT_NAME
			joint.Part0 = parent
			joint.Part1 = part
			joint.C0 = parent.CFrame:Inverse() * part.CFrame * pivot
			joint.C1 = pivot
			local weld = part:FindFirstChildOfClass("WeldConstraint")
			if weld then
				weld:Destroy()
			end
			joint.Parent = part
			count += 1
		end
	end
	return count
end

local function _cframes(p: { number }, r: { number }): { CFrame }
	local pn = #p // 3
	local rn = #r // 4
	local n = math.max(pn, rn, 1)
	local out: { CFrame } = table.create(n)
	for i = 1, n do
		local pi = if pn == 0 then 0 else math.min(i, pn) - 1
		local ri = if rn == 0 then 0 else math.min(i, rn) - 1
		local x, y, z = 0, 0, 0
		if pn > 0 then
			x, y, z = p[pi * 3 + 1], p[pi * 3 + 2], p[pi * 3 + 3]
		end
		if rn > 0 then
			out[i] = CFrame.new(x, y, z, r[ri * 4 + 1], r[ri * 4 + 2], r[ri * 4 + 3], r[ri * 4 + 4])
		else
			out[i] = CFrame.new(x, y, z)
		end
	end
	return out
end

-- Client: names[i] ist der Teilname des i-ten Gelenks (gleiche Reihenfolge wie die Gelenkliste des Akteurs)
function EnemyAnimRig.prepare(data: Data, names: { string }): Runtime
	local clips: { [string]: ClipRt } = {}
	for clipName, clip in data.clips do
		local parts: { [number]: { CFrame } } = {}
		for i, partName in names do
			local pf = clip.parts[partName]
			if pf then
				parts[i] = _cframes(pf.p, pf.r)
			end
		end
		clips[clipName] =
			{ duration = clip.duration, loop = clip.loop, frames = clip.frames, parts = parts }
	end
	return { names = names, clips = clips }
end

function EnemyAnimRig.pose(clip: ClipRt, index: number, t: number): CFrame
	local list = clip.parts[index]
	if not list then
		return CFrame.identity
	end
	local n = #list
	if n == 1 then
		return list[1]
	end
	local f: number
	if clip.loop then
		f = ((t % clip.duration) / clip.duration) * (clip.frames - 1)
	else
		f = math.clamp(t / clip.duration, 0, 1) * (clip.frames - 1)
	end
	local i0 = math.floor(f)
	local a = f - i0
	local lo = list[math.min(i0 + 1, n)]
	local hi = list[math.min(i0 + 2, n)]
	if a < 0.001 then
		return lo
	end
	return lo:Lerp(hi, a)
end

return EnemyAnimRig
