--!strict
-- ProgressionService.luau
-- The only code allowed to change persistent progress. Every mutation is
-- triggered by a server-side check (touch, prompt, puzzle result), never by a
-- client claiming progress.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.Config.CharacterConfig)
local LevelConfig = require(Shared.Config.LevelConfig)
local PuzzleConfig = require(Shared.Config.PuzzleConfig)
local DataSchema = require(Shared.Logic.DataSchema)
local Remotes = require(Shared.Net.Remotes)
local Constants = require(Shared.Constants)

local PlayerDataService = require(script.Parent.PlayerDataService)

local ProgressionService = {}

function ProgressionService.PushSnapshot(player: Player)
	local data = PlayerDataService.Get(player)
	if not data then
		return
	end
	local public = DataSchema.ToPublic(data)
	public.CanSave = PlayerDataService.CanSave(player)
	Remotes.Get(Constants.Remotes.ProfileSnapshot):FireClient(player, public)
end

function ProgressionService.MarkStarted(player: Player)
	local data = PlayerDataService.Get(player)
	if data and not data.Started then
		data.Started = true
		PlayerDataService.MarkDirty(player)
	end
end

-- New Game: wipe progress but keep the player's settings.
function ProgressionService.ResetForNewGame(player: Player)
	local data = PlayerDataService.Get(player)
	if not data then
		return
	end
	local settings = data.Settings
	local fresh = DataSchema.Default()
	for key, value in fresh :: any do
		(data :: any)[key] = value
	end
	data.Settings = settings
	data.Started = true
	PlayerDataService.MarkDirty(player, true)
	ProgressionService.PushSnapshot(player)
end

function ProgressionService.GrantTimeCore(player: Player): boolean
	local data = PlayerDataService.Get(player)
	if not data or data.HasTimeCore then
		return false
	end
	data.HasTimeCore = true
	PlayerDataService.MarkDirty(player, true)
	ProgressionService.PushSnapshot(player)
	return true
end

function ProgressionService.SetCheckpoint(player: Player, levelId: number, checkpointId: string)
	local data = PlayerDataService.Get(player)
	if not data or data.CurrentLevel ~= levelId then
		return
	end
	data.Checkpoint = { LevelId = levelId, CheckpointId = checkpointId }
	PlayerDataService.MarkDirty(player)
end

function ProgressionService.MarkPuzzleSolved(player: Player, puzzleId: string)
	local data = PlayerDataService.Get(player)
	if not data or PuzzleConfig.Puzzles[puzzleId] == nil then
		return
	end
	data.SolvedPuzzles[puzzleId] = true
	PlayerDataService.MarkDirty(player)
end

function ProgressionService.IsPuzzleSolved(player: Player, puzzleId: string): boolean
	local data = PlayerDataService.Get(player)
	return data ~= nil and data.SolvedPuzzles[puzzleId] == true
end

-- Replaying a level clears that level's puzzles so it can be solved again.
function ProgressionService.ClearLevelPuzzles(player: Player, levelId: number)
	local data = PlayerDataService.Get(player)
	if not data then
		return
	end
	for id, puzzle in PuzzleConfig.Puzzles do
		if puzzle.LevelId == levelId then
			data.SolvedPuzzles[id] = nil
		end
	end
	PlayerDataService.MarkDirty(player)
end

function ProgressionService.AddDiscovery(player: Player, discoveryId: string): boolean
	local data = PlayerDataService.Get(player)
	if not data or data.Discoveries[discoveryId] then
		return false
	end
	data.Discoveries[discoveryId] = true
	PlayerDataService.MarkDirty(player)
	ProgressionService.PushSnapshot(player)
	return true
end

function ProgressionService.UnlockCharacter(player: Player, characterId: string)
	local data = PlayerDataService.Get(player)
	if not data or CharacterConfig.Get(characterId) == nil then
		return
	end
	data.UnlockedCharacters[characterId] = true
	PlayerDataService.MarkDirty(player, true)
	ProgressionService.PushSnapshot(player)
end

-- Called by LevelService after it has verified the level's requirements.
function ProgressionService.CompleteLevel(player: Player, levelId: number)
	local data = PlayerDataService.Get(player)
	local def = LevelConfig.Get(levelId)
	if not data or not def then
		return
	end
	data.CompletedLevels[tostring(levelId)] = true
	if def.Recruits then
		data.UnlockedCharacters[def.Recruits] = true
	end
	if levelId >= data.CurrentLevel and levelId < LevelConfig.LevelCount then
		data.CurrentLevel = levelId + 1
		data.Checkpoint = { LevelId = data.CurrentLevel, CheckpointId = nil }
	end
	PlayerDataService.MarkDirty(player, true)
	ProgressionService.PushSnapshot(player)
end

function ProgressionService.UpdateSettings(player: Player, raw: any)
	local data = PlayerDataService.Get(player)
	if not data then
		return
	end
	data.Settings = DataSchema.SanitizeSettings(raw, data.Settings)
	PlayerDataService.MarkDirty(player)
end

function ProgressionService.Init() end

return ProgressionService
