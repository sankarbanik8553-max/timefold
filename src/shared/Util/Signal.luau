--!strict
-- Signal.luau
-- Minimal script-side signal for controller-to-controller events on the client.

local Signal = {}
Signal.__index = Signal

export type Connection = { Disconnect: (self: Connection) -> () }

function Signal.new()
	return setmetatable({ _handlers = {} :: { [number]: (...any) -> () }, _nextId = 0 }, Signal)
end

function Signal:Connect(fn: (...any) -> ()): Connection
	self._nextId += 1
	local id = self._nextId
	self._handlers[id] = fn
	local handlers = self._handlers
	return {
		Disconnect = function()
			handlers[id] = nil
		end,
	} :: any
end

function Signal:Fire(...: any)
	for _, fn in self._handlers do
		task.spawn(fn, ...)
	end
end

return Signal
