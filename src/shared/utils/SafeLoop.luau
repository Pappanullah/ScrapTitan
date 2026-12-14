--!strict

-- Ein Fehler in einer Dauerschleife soll sie nicht fuer immer beenden:
-- melden, kurz warten, beim naechsten Durchlauf weiter.

local SafeLoop = {}

function SafeLoop.step(name: string, step: () -> ()): ()
	local ok, err = pcall(step)
	if not ok then
		warn(string.format("[%s] Schleife: %s", name, tostring(err)))
		task.wait(1)
	end
end

return SafeLoop
