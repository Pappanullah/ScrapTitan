--!strict

local Trove = {}
Trove.__index = Trove

export type Trove = typeof(setmetatable({} :: { _objects: { any } }, Trove))

function Trove.new(): Trove
	return setmetatable({
		_objects = {},
	}, Trove)
end

function Trove.Add(self: Trove, obj: any): any
	table.insert(self._objects, obj)
	return obj
end

function Trove.Connect(
	self: Trove,
	signal: RBXScriptSignal,
	fn: (...any) -> ()
): RBXScriptConnection
	local conn = signal:Connect(fn)
	table.insert(self._objects, conn)
	return conn
end

function Trove.Clean(self: Trove): ()
	for i = #self._objects, 1, -1 do
		local obj = self._objects[i]
		self._objects[i] = nil
		local t = typeof(obj)
		if t == "RBXScriptConnection" then
			(obj :: RBXScriptConnection):Disconnect()
		elseif t == "Instance" then
			(obj :: Instance):Destroy()
		elseif t == "function" then
			(obj :: () -> ())()
		elseif type(obj) == "table" then
			if type((obj :: any).Destroy) == "function" then
				(obj :: any):Destroy()
			elseif type((obj :: any).Disconnect) == "function" then
				(obj :: any):Disconnect()
			end
		end
	end
end

function Trove.Destroy(self: Trove): ()
	self:Clean()
end

return Trove
