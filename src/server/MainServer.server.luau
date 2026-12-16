--!strict
-- MainServer.server.luau
-- Server entry point. Creates remotes, validates config, then initialises the
-- services in dependency order. Services hold no references to each other
-- beyond `require`, except where a circular need is passed in via `services`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)
local ConfigValidator = require(Shared.Logic.ConfigValidator)
local CharacterConfig = require(Shared.Config.CharacterConfig)
local LevelConfig = require(Shared.Config.LevelConfig)
local PuzzleConfig = require(Shared.Config.PuzzleConfig)
local GameConfig = require(Shared.Config.GameConfig)

Remotes.Setup()

local problems = ConfigValidator.Validate(CharacterConfig, LevelConfig, PuzzleConfig)
for _, problem in problems do
	warn("[Config] " .. problem)
end

local Services = script.Parent:WaitForChild("Services")
local services = {
	SecurityService = require(Services.SecurityService),
	PlayerDataService = require(Services.PlayerDataService),
	SessionService = require(Services.SessionService),
	ProgressionService = require(Services.ProgressionService),
	CharacterService = require(Services.CharacterService),
	CheckpointService = require(Services.CheckpointService),
	TimeService = require(Services.TimeService),
	PuzzleService = require(Services.PuzzleService),
	NatureService = require(Services.NatureService),
	LevelService = require(Services.LevelService),
}

-- Order matters: LevelService builds geometry that Checkpoint/Puzzle bind to,
-- but both also listen for tagged instances added later, so either order works.
local initOrder = {
	"SecurityService",
	"SessionService",
	"ProgressionService",
	"LevelService",
	"CheckpointService",
	"PuzzleService",
	"TimeService",
	"NatureService",
	"CharacterService",
	"PlayerDataService", -- last: starts loading players once every listener exists
}
for _, name in initOrder do
	(services :: any)[name].Init(services)
end

print(("[%s] server ready (%s)"):format(GameConfig.Title, GameConfig.Version))
