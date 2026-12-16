--!strict
-- TimeService.luau
-- Server-authoritative Time Core abilities. The client asks; the server checks
-- the player owns the Time Core, is in a level and is off cooldown, then tells
-- the client the new state. Puzzle inputs that need a state (e.g. Past-only
-- runes) check SessionService state, not anything the client says.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityConfig = require(Shared.Config.AbilityConfig)
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)

local PlayerDataService = require(script.Parent.PlayerDataService)
local SessionService = require(script.Parent.SessionService)
local SecurityService = require(script.Parent.SecurityService)

local TimeService = {}

local SHIFT = AbilityConfig.Abilities.TimeShift
local ECHO = AbilityConfig.Abilities.EchoSight

local function canUseCore(player: Player): boolean
	local data = PlayerDataService.Get(player)
	local session = SessionService.Get(player)
	return data ~= nil and data.HasTimeCore and session.InLevel and data.ActiveCharacter == "Aaron"
end

function TimeService.GetState(player: Player): string
	return SessionService.Get(player).TimeState
end

function TimeService.SetState(player: Player, state: string)
	local session = SessionService.Get(player)
	session.TimeState = state
	Remotes.Get(Constants.Remotes.TimeStateChanged):FireClient(player, state)
end

-- Back to the Present with Echo Sight off (used when Aaron is not active).
function TimeService.Reset(player: Player)
	local session = SessionService.Get(player)
	if session.TimeState ~= Constants.TimeState.Present then
		TimeService.SetState(player, Constants.TimeState.Present)
	end
	if session.EchoUntil > os.clock() then
		session.EchoUntil = 0
		Remotes.Get(Constants.Remotes.EchoSightChanged):FireClient(player, false, 0)
	end
end

function TimeService.Init()
	SecurityService.Connect(Constants.Remotes.RequestTimeShift, function(player: Player)
		if not canUseCore(player) then
			return
		end
		local session = SessionService.Get(player)
		local now = os.clock()
		if now - session.LastShift < SHIFT.Cooldown then
			return
		end
		session.LastShift = now
		local nextState = if session.TimeState == Constants.TimeState.Present
			then Constants.TimeState.Past
			else Constants.TimeState.Present
		TimeService.SetState(player, nextState)
	end)

	SecurityService.Connect(Constants.Remotes.RequestEchoSight, function(player: Player)
		if not canUseCore(player) then
			return
		end
		local session = SessionService.Get(player)
		local now = os.clock()
		local duration = ECHO.Duration or 6
		if now < session.EchoUntil or now - session.LastEcho < duration + ECHO.Cooldown then
			return
		end
		session.LastEcho = now
		session.EchoUntil = now + duration
		Remotes.Get(Constants.Remotes.EchoSightChanged):FireClient(player, true, duration)
	end)
end

return TimeService
