--!strict
-- SecurityService.luau
-- Every client->server remote goes through SecurityService.Connect, which
-- rate-limits per player and per remote, and drops malformed calls before the
-- handler runs. Handlers must still validate their own arguments' meaning.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RateLimiter = require(Shared.Logic.RateLimiter)
local Remotes = require(Shared.Net.Remotes)

local SecurityService = {}

local limiters: { [string]: any } = {}
local strikes: { [Player]: number } = {}

local STRIKE_LIMIT = 200 -- rejected calls before the player is logged as suspicious

local function strike(player: Player, remoteName: string, reason: string)
	strikes[player] = (strikes[player] or 0) + 1
	if strikes[player] == STRIKE_LIMIT then
		warn(
			("[Security] %s exceeded %d rejected requests (last: %s, %s)"):format(
				player.Name,
				STRIKE_LIMIT,
				remoteName,
				reason
			)
		)
	end
end

export type ConnectOptions = { Rate: number?, Burst: number? }

-- handler(player, ...) runs only for rate-allowed calls from in-game players.
function SecurityService.Connect(
	remoteName: string,
	handler: (Player, ...any) -> (),
	options: ConnectOptions?
)
	local rate = options and options.Rate or GameConfig.Security.DefaultRate
	local burst = options and options.Burst or GameConfig.Security.DefaultBurst
	local limiter = RateLimiter.new(rate, burst, os.clock)
	limiters[remoteName] = limiter
	Remotes.Get(remoteName).OnServerEvent:Connect(function(player: Player, ...)
		if player.Parent ~= Players then
			return
		end
		if not limiter:Allow(player) then
			strike(player, remoteName, "rate")
			return
		end
		local ok, err = pcall(handler, player, ...)
		if not ok then
			warn(("[Security] handler %s failed for %s: %s"):format(remoteName, player.Name, tostring(err)))
		end
	end)
end

-- Argument helpers. Return nil for anything unexpected.
function SecurityService.String(value: any, maxLength: number): string?
	if type(value) == "string" and #value <= maxLength then
		return value
	end
	return nil
end

function SecurityService.OneOf(value: any, allowed: { string }): string?
	if type(value) == "string" and table.find(allowed, value) then
		return value
	end
	return nil
end

function SecurityService.Init()
	Players.PlayerRemoving:Connect(function(player)
		strikes[player] = nil
		for _, limiter in limiters do
			limiter:Forget(player)
		end
	end)
end

return SecurityService
