--!strict
-- NatureController.luau
-- Client half of Aerin's Nature Manipulation. The primary ability input
-- (the "TimeShift" action slot: Q / LB / GROW button) asks the server to wake
-- the nearest sleeping plant when Aerin is active. The server picks the target
-- and decides whether anything grows; this only sends the request.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityConfig = require(Shared.Config.AbilityConfig)
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)

local ClientState = require(script.Parent.Parent.ClientState)
local InputController = require(script.Parent.InputController)

local NATURE = AbilityConfig.Abilities.NatureManipulation

local NatureController = {}

local lastRequest = 0

local function requestGrow()
	if
		not ClientState.InLevel
		or ClientState.InputLocked
		or ClientState.ActiveCharacter() ~= NATURE.Owner
	then
		return
	end
	local now = os.clock()
	if now - lastRequest < NATURE.Cooldown then
		return
	end
	lastRequest = now
	Remotes.Get(Constants.Remotes.RequestNatureGrow):FireServer()
end

function NatureController.Init()
	InputController.Action:Connect(function(name, state)
		if state == "Begin" and name == "TimeShift" then
			requestGrow()
		end
	end)
end

return NatureController
