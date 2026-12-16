--!strict
-- SessionService.luau
-- Runtime (non-persistent) state per player: whether they are in a level,
-- their current time state, puzzle input progress, switches used, etc.
-- Persistent progress lives in PlayerDataService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)

export type Session = {
	InLevel: boolean,
	LevelId: number,
	TimeState: string,
	LastShift: number,
	EchoUntil: number,
	LastEcho: number,
	PuzzleProgress: { [string]: number }, -- Sequence puzzles: correct inputs so far
	PuzzleSets: { [string]: { [string]: boolean } }, -- Set puzzles: inputs lit so far
	Grown: { [string]: boolean }, -- GrowIds Aerin has woken in this level attempt
	LastGrow: number,
	SwitchesUsed: number,
	CheckpointOrder: number,
	CheckpointId: string?,
	Respawning: boolean,
}

local SessionService = {}
local sessions: { [Player]: Session } = {}

function SessionService.Get(player: Player): Session
	local session = sessions[player]
	if not session then
		session = {
			InLevel = false,
			LevelId = 0,
			TimeState = Constants.TimeState.Present,
			LastShift = 0,
			EchoUntil = 0,
			LastEcho = 0,
			PuzzleProgress = {},
			PuzzleSets = {},
			Grown = {},
			LastGrow = 0,
			SwitchesUsed = 0,
			CheckpointOrder = 0,
			CheckpointId = nil,
			Respawning = false,
		}
		sessions[player] = session
	end
	return session
end

-- Reset level-scoped runtime state when a level (re)starts.
function SessionService.BeginLevel(player: Player, levelId: number)
	local s = SessionService.Get(player)
	s.InLevel = true
	s.LevelId = levelId
	s.TimeState = Constants.TimeState.Present
	s.EchoUntil = 0
	s.PuzzleProgress = {}
	s.PuzzleSets = {}
	s.Grown = {}
	s.SwitchesUsed = 0
	s.CheckpointOrder = 0
	s.CheckpointId = nil
end

function SessionService.Init()
	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
	end)
end

return SessionService
