--!strict
-- LevelService.luau
-- Builds level geometry, starts levels, spawns/respawns players, resets falls
-- and validates level exits.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local GameConfig = require(Shared.Config.GameConfig)
local LevelConfig = require(Shared.Config.LevelConfig)
local DialogueConfig = require(Shared.Config.DialogueConfig)
local Remotes = require(Shared.Net.Remotes)

local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local SessionService = require(script.Parent.SessionService)
local SecurityService = require(script.Parent.SecurityService)
local CharacterService = require(script.Parent.CharacterService)
local CheckpointService = require(script.Parent.CheckpointService)
local PuzzleService = require(script.Parent.PuzzleService)
local TimeService = require(script.Parent.TimeService)

local Attr = Constants.Attributes
local LevelService = {}

local function fire(remoteName: string, player: Player, ...: any)
	Remotes.Get(remoteName):FireClient(player, ...)
end

-- Story beats follow the naming convention L<levelId>_Intro / L<levelId>_Outro.
local function playLevelDialogue(player: Player, levelId: number, suffix: string)
	local id = ("L%d_%s"):format(levelId, suffix)
	if DialogueConfig.Sequences[id] then
		fire(Constants.Remotes.PlayDialogue, player, id)
	end
end

-- Move the existing character back to the checkpoint without reloading it.
function LevelService.ResetToCheckpoint(player: Player, reason: string)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local spawnCFrame = CheckpointService.GetSpawnCFrame(player)
	if not character or not root or not spawnCFrame then
		return
	end
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	character:PivotTo(spawnCFrame)
	fire(Constants.Remotes.Respawned, player, reason)
end

-- Reload the character (used at level start, after death and after a switch).
function LevelService.Respawn(player: Player, reason: string)
	local session = SessionService.Get(player)
	if session.Respawning then
		return
	end
	session.Respawning = true
	local character = CharacterService.Spawn(player)
	session.Respawning = false
	if not character then
		return
	end
	local spawnCFrame = CheckpointService.GetSpawnCFrame(player)
	if spawnCFrame then
		character:PivotTo(spawnCFrame)
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Died:Connect(function()
			task.wait(Players.RespawnTime)
			if
				player.Parent == Players
				and SessionService.Get(player).InLevel
				and player.Character == character
			then
				LevelService.Respawn(player, "Died")
			end
		end)
	end
	fire(Constants.Remotes.Respawned, player, reason)
end

function LevelService.StartLevel(player: Player, levelId: number, fresh: boolean)
	if not LevelConfig.IsPlayable(levelId) then
		fire(Constants.Remotes.Notify, player, "NotBuilt", tostring(levelId))
		return
	end
	SessionService.BeginLevel(player, levelId)
	if fresh then
		ProgressionService.ClearLevelPuzzles(player, levelId)
		ProgressionService.ResetActiveCharacter(player)
	else
		CheckpointService.RestoreFromSave(player)
	end
	ProgressionService.MarkStarted(player)
	ProgressionService.PushSnapshot(player)
	fire(Constants.Remotes.LevelStarted, player, levelId)
	TimeService.SetState(player, Constants.TimeState.Present)
	PuzzleService.SyncLevel(player, levelId)
	LevelService.Respawn(player, "Start")
	if fresh then
		playLevelDialogue(player, levelId, "Intro")
	end
end

function LevelService.ReturnToMenu(player: Player)
	local session = SessionService.Get(player)
	session.InLevel = false
	if player.Character then
		player.Character:Destroy()
		player.Character = nil
	end
end

local function onExitTouched(exitPart: BasePart, hit: BasePart)
	local character = hit:FindFirstAncestorOfClass("Model")
	local player = character and Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end
	local session = SessionService.Get(player)
	local data = PlayerDataService.Get(player)
	local levelId = exitPart:GetAttribute(Attr.LevelId)
	if not data or not session.InLevel or levelId ~= session.LevelId then
		return
	end
	if exitPart:GetAttribute(Attr.RequiresTimeCore) == true and not data.HasTimeCore then
		return
	end
	if not PuzzleService.AllSolved(player, levelId) then
		return
	end
	session.InLevel = false
	ProgressionService.CompleteLevel(player, levelId)
	local def = LevelConfig.Get(levelId)
	local nextId = levelId + 1
	local nextDef = LevelConfig.Get(nextId)
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.Anchored = true
	end
	playLevelDialogue(player, levelId, "Outro")
	local discoveries = 0
	for _ in data.Discoveries do
		discoveries += 1
	end
	fire(Constants.Remotes.LevelCompleted, player, levelId, {
		LevelName = def and def.Name or "",
		NextLevel = if nextDef then nextId else nil,
		NextLevelName = nextDef and nextDef.Name or nil,
		NextPlayable = LevelConfig.IsPlayable(nextId),
		Recruited = def and def.Recruits or nil,
		Discoveries = discoveries,
	})
end

local function bindExit(inst: Instance)
	if inst:IsA("BasePart") then
		inst.Touched:Connect(function(hit)
			onExitTouched(inst, hit)
		end)
	end
end

local function bindHazard(inst: Instance)
	if inst:IsA("BasePart") then
		inst.Touched:Connect(function(hit)
			local character = hit:FindFirstAncestorOfClass("Model")
			local player = character and Players:GetPlayerFromCharacter(character)
			if player and SessionService.Get(player).InLevel then
				LevelService.ResetToCheckpoint(player, "Hazard")
			end
		end)
	end
end

function LevelService.Init()
	-- Build the prototype geometry for every level that has a builder.
	local levelsFolder = workspace:FindFirstChild("Levels") or Instance.new("Folder")
	levelsFolder.Name = "Levels"
	levelsFolder.Parent = workspace
	local builders = script.Parent.Parent:WaitForChild("World")
	for _, def in LevelConfig.Levels do
		local builder = builders:FindFirstChild("Level" .. def.Id)
		if def.Built and builder and not levelsFolder:FindFirstChild("Level_" .. def.Id) then
			local ok, err = pcall(function()
				(require(builder) :: any).Build(levelsFolder)
			end)
			if not ok then
				warn(("[Level] Builder for level %d failed: %s"):format(def.Id, tostring(err)))
			end
		end
	end

	for _, inst in CollectionService:GetTagged(Constants.Tags.LevelExit) do
		bindExit(inst)
	end
	CollectionService:GetInstanceAddedSignal(Constants.Tags.LevelExit):Connect(bindExit)
	for _, inst in CollectionService:GetTagged(Constants.Tags.Hazard) do
		bindHazard(inst)
	end
	CollectionService:GetInstanceAddedSignal(Constants.Tags.Hazard):Connect(bindHazard)

	SecurityService.Connect(Constants.Remotes.StartGame, function(player: Player, rawMode: any, rawLevel: any)
		local mode = SecurityService.OneOf(rawMode, { "New", "Continue", "Replay" })
		local data = PlayerDataService.Get(player)
		if not mode or not data or SessionService.Get(player).InLevel then
			return
		end
		if mode == "New" then
			ProgressionService.ResetForNewGame(player)
			LevelService.StartLevel(player, 1, true)
		elseif mode == "Continue" then
			if not data.Started then
				return
			end
			LevelService.StartLevel(player, data.CurrentLevel, false)
		else
			local levelId = if type(rawLevel) == "number" and rawLevel % 1 == 0 then rawLevel else nil
			local allowed = levelId ~= nil
				and (data.CompletedLevels[tostring(levelId)] == true or levelId <= data.CurrentLevel)
			if allowed then
				LevelService.StartLevel(player, levelId :: number, true)
			end
		end
	end, { Rate = 0.5, Burst = 2 })

	SecurityService.Connect(Constants.Remotes.ReturnToMenu, function(player: Player)
		LevelService.ReturnToMenu(player)
	end, { Rate = 0.5, Burst = 2 })

	SecurityService.Connect(Constants.Remotes.UpdateSettings, function(player: Player, raw: any)
		ProgressionService.UpdateSettings(player, raw)
	end, { Rate = 1, Burst = 3 })

	SecurityService.Connect(Constants.Remotes.ClientReady, function(player: Player)
		-- The profile may still be loading; ProfileLoaded pushes it when ready.
		if PlayerDataService.IsLoaded(player) then
			ProgressionService.PushSnapshot(player)
		end
	end, { Rate = 0.5, Burst = 2 })

	PlayerDataService.ProfileLoaded:Connect(function(player)
		ProgressionService.PushSnapshot(player)
	end)

	-- Fall detection: cheap position check four times a second.
	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator < 0.25 then
			return
		end
		accumulator = 0
		for _, player in Players:GetPlayers() do
			local session = SessionService.Get(player)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if session.InLevel and root and root.Position.Y < GameConfig.Movement.FallResetY then
				LevelService.ResetToCheckpoint(player, "Fell")
			end
		end
	end)
end

return LevelService
