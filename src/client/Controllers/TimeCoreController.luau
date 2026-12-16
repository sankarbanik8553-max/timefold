--!strict
-- TimeCoreController.luau
-- Client half of the Time Core. Sends ability requests to the server and
-- applies the server's answer through TemporalVisuals. It also refuses a Time
-- Shift locally when the player would end up inside an object from the other
-- state (and tells them why) so they can never get stuck in a wall.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local GameConfig = require(Shared.Config.GameConfig)
local Remotes = require(Shared.Net.Remotes)
local TemporalVisuals = require(Shared.Temporal.TemporalVisuals)
local Signal = require(Shared.Util.Signal)

local ClientState = require(script.Parent.Parent.ClientState)
local InputController = require(script.Parent.InputController)
local AudioController = require(script.Parent.AudioController)

local TimeCoreController = {}
TimeCoreController.Blocked = Signal.new() -- () shift refused because something is in the way

local player = Players.LocalPlayer
local echoToken = 0

-- Only Aaron carries the Time Core.
local function coreUsable(): boolean
	return ClientState.InLevel
		and not ClientState.InputLocked
		and ClientState.HasTimeCore()
		and ClientState.ActiveCharacter() == "Aaron"
end

local function requestShift()
	if not coreUsable() then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local target = if ClientState.TimeState == "Present" then "Past" else "Present"
	if TemporalVisuals.WouldBlock(target, root.Position, Vector3.new(1, 2.5, 1)) then
		TimeCoreController.Blocked:Fire()
		return
	end
	Remotes.Get(Constants.Remotes.RequestTimeShift):FireServer()
end

local function requestEcho()
	if not coreUsable() or ClientState.EchoActive then
		return
	end
	Remotes.Get(Constants.Remotes.RequestEchoSight):FireServer()
end

function TimeCoreController.Init()
	TemporalVisuals.Init(GameConfig.TimeCore.GhostTransparency)

	InputController.Action:Connect(function(name, state)
		if state ~= "Begin" then
			return
		end
		if name == "TimeShift" then
			requestShift()
		elseif name == "EchoSight" then
			requestEcho()
		end
	end)

	Remotes.Get(Constants.Remotes.TimeStateChanged).OnClientEvent:Connect(function(state: string)
		if state ~= "Past" and state ~= "Present" then
			return
		end
		local changed = state ~= ClientState.TimeState
		ClientState.TimeState = state
		TemporalVisuals.SetTimeState(state, if changed then GameConfig.TimeCore.TransitionSeconds else 0)
		if changed then
			AudioController.Play(if state == "Past" then "TimeShiftToPast" else "TimeShiftToPresent")
			ClientState.TimeStateChanged:Fire(state)
		end
	end)

	Remotes.Get(Constants.Remotes.EchoSightChanged).OnClientEvent
		:Connect(function(active: boolean, duration: number)
			echoToken += 1
			local token = echoToken
			ClientState.EchoActive = active
			TemporalVisuals.SetEcho(active, 0.35)
			ClientState.EchoChanged:Fire(active, duration)
			AudioController.Play(if active then "EchoSightOn" else "EchoSightOff")
			if active then
				-- The server sets the duration; the client only ends the visuals.
				task.delay(duration, function()
					if token == echoToken and ClientState.EchoActive then
						ClientState.EchoActive = false
						TemporalVisuals.SetEcho(false, 0.35)
						ClientState.EchoChanged:Fire(false, 0)
						AudioController.Play("EchoSightOff")
					end
				end)
			end
		end)

	-- Echo Sight ends with the level.
	ClientState.LevelEnded:Connect(function()
		echoToken += 1
		ClientState.EchoActive = false
		TemporalVisuals.SetEcho(false, 0)
		ClientState.EchoChanged:Fire(false, 0)
	end)
end

return TimeCoreController
