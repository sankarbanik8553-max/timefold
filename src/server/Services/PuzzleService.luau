--!strict
-- PuzzleService.luau
-- Handles every interactable object through one data-driven path.
-- An interactable is an instance tagged TF_Interactable that contains a
-- ProximityPrompt. Attributes decide what it does:
--
--   InteractKind   "TimeCorePickup" | "PuzzleInput" | "Discovery" | "Inscription"
--   LevelId        level the object belongs to
--   PuzzleId       (PuzzleInput) which puzzle
--   InputId        (PuzzleInput) which input of the puzzle
--   DiscoveryId    (Discovery) saved collectible id
--   DialogueId     (Discovery, Inscription) dialogue to play
--   RequiresState  optional "Past" | "Present"
--   RequiresTimeCore optional boolean
--
-- Objects tagged TF_PuzzleDriven with PuzzleId + PuzzleRole react on the client
-- to the public puzzle state ("HideWhenSolved" / "ShowWhenSolved").

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PuzzleConfig = require(Shared.Config.PuzzleConfig)
local Constants = require(Shared.Constants)
local PuzzleLogic = require(Shared.Logic.PuzzleLogic)
local Remotes = require(Shared.Net.Remotes)

local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local SessionService = require(script.Parent.SessionService)
local CharacterService = require(script.Parent.CharacterService)

local Attr = Constants.Attributes
local PuzzleService = {}

-- Pseudo-puzzle id used to hide the pedestal core once it has been taken.
PuzzleService.TimeCoreStateId = "TimeCore"

local function fire(remoteName: string, player: Player, ...: any)
	Remotes.Get(remoteName):FireClient(player, ...)
end

local function sendPuzzleState(player: Player, puzzleId: string, state: { [string]: any })
	fire(Constants.Remotes.PuzzleStateChanged, player, puzzleId, state)
end

-- Sends the public state of every puzzle in a level (used on level start).
function PuzzleService.SyncLevel(player: Player, levelId: number)
	local data = PlayerDataService.Get(player)
	if not data then
		return
	end
	sendPuzzleState(player, PuzzleService.TimeCoreStateId, { Solved = data.HasTimeCore })
	for id, puzzle in PuzzleConfig.Puzzles do
		if puzzle.LevelId == levelId then
			sendPuzzleState(player, id, { Solved = data.SolvedPuzzles[id] == true, Lit = {} })
		end
	end
	-- Plants Aerin can wake: dormant unless grown in this level attempt.
	local session = SessionService.Get(player)
	for _, bud in CollectionService:GetTagged(Constants.Tags.Growable) do
		local growId = bud:GetAttribute(Attr.GrowId)
		if type(growId) == "string" and bud:GetAttribute(Attr.LevelId) == levelId then
			sendPuzzleState(
				player,
				PuzzleService.GrowthStateId(growId),
				{ Solved = session.Grown[growId] == true }
			)
		end
	end
end

-- Public state id for a growable plant, used by TF_PuzzleDriven geometry.
function PuzzleService.GrowthStateId(growId: string): string
	return "Growth:" .. growId
end

-- Sends a growth result to the client (called by NatureService).
function PuzzleService.SendGrowth(player: Player, growId: string)
	sendPuzzleState(player, PuzzleService.GrowthStateId(growId), { Solved = true, Result = "Grown" })
end

function PuzzleService.AllSolved(player: Player, levelId: number): boolean
	for id, puzzle in PuzzleConfig.Puzzles do
		if puzzle.LevelId == levelId and not ProgressionService.IsPuzzleSolved(player, id) then
			return false
		end
	end
	return true
end

-- Applies one input to a puzzle of either kind and returns the next public
-- state. Pure rules live in PuzzleLogic; this only stores the result.
local function stepPuzzle(session: any, puzzle: PuzzleConfig.PuzzleDef, inputId: string): (string, { string })
	if puzzle.Kind == "Set" then
		local activated = session.PuzzleSets[puzzle.Id] or {}
		local nextSet, result = PuzzleLogic.SetStep(puzzle.Solution, puzzle.Inputs or {}, activated, inputId)
		if result ~= "Ignored" then
			session.PuzzleSets[puzzle.Id] = nextSet
		end
		local lit = {}
		for id in nextSet do
			table.insert(lit, id)
		end
		table.sort(lit)
		return result, lit
	end
	local progress = session.PuzzleProgress[puzzle.Id] or 0
	local nextProgress, result = PuzzleLogic.SequenceStep(puzzle.Solution, progress, inputId)
	if result ~= "Ignored" then
		session.PuzzleProgress[puzzle.Id] = nextProgress
	end
	return result, table.move(puzzle.Solution, 1, nextProgress, 1, {})
end

local function handlePuzzleInput(player: Player, object: Instance)
	local puzzleId = object:GetAttribute(Attr.PuzzleId)
	local inputId = object:GetAttribute("InputId")
	local puzzle = type(puzzleId) == "string" and PuzzleConfig.Puzzles[puzzleId]
	if not puzzle or type(inputId) ~= "string" then
		return
	end
	if ProgressionService.IsPuzzleSolved(player, puzzle.Id) then
		return
	end
	local session = SessionService.Get(player)
	if puzzle.RequiresState and session.TimeState ~= puzzle.RequiresState then
		fire(Constants.Remotes.Notify, player, "WrongTime", puzzle.RequiresState)
		return
	end
	local result, lit = stepPuzzle(session, puzzle, inputId)
	if result == "Ignored" then
		return
	end
	if result == "Solved" then
		ProgressionService.MarkPuzzleSolved(player, puzzle.Id)
		sendPuzzleState(player, puzzle.Id, { Solved = true, Lit = lit, Result = "Solved" })
		if puzzle.SolvedDialogue then
			fire(Constants.Remotes.PlayDialogue, player, puzzle.SolvedDialogue)
		end
	elseif result == "Wrong" then
		sendPuzzleState(player, puzzle.Id, { Solved = false, Lit = {}, Result = "Wrong" })
		if puzzle.WrongDialogue then
			fire(Constants.Remotes.PlayDialogue, player, puzzle.WrongDialogue)
		end
	else
		sendPuzzleState(player, puzzle.Id, { Solved = false, Lit = lit, Result = "Progress" })
	end
end

local function onTriggered(object: Instance, prompt: ProximityPrompt, player: Player)
	local session = SessionService.Get(player)
	local data = PlayerDataService.Get(player)
	if not data or not session.InLevel or object:GetAttribute(Attr.LevelId) ~= session.LevelId then
		return
	end
	-- Distance check in addition to the prompt's own.
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local anchor = if object:IsA("BasePart") then object else prompt.Parent :: any
	if not root or not anchor or not anchor:IsA("BasePart") then
		return
	end
	if (root.Position - anchor.Position).Magnitude > prompt.MaxActivationDistance + 6 then
		return
	end
	local requiredState = object:GetAttribute(Attr.RequiresState)
	if type(requiredState) == "string" and session.TimeState ~= requiredState then
		fire(Constants.Remotes.Notify, player, "WrongTime", requiredState)
		return
	end
	if object:GetAttribute(Attr.RequiresTimeCore) == true and not data.HasTimeCore then
		return
	end
	if CollectionService:HasTag(object, Constants.Tags.Echo) and os.clock() > session.EchoUntil + 0.5 then
		return -- echo objects can only be used while Echo Sight is active
	end

	local kind = object:GetAttribute("InteractKind")
	if kind == "TimeCorePickup" then
		if ProgressionService.GrantTimeCore(player) then
			CharacterService.RefreshTimeCore(player)
			sendPuzzleState(player, PuzzleService.TimeCoreStateId, { Solved = true })
			fire(Constants.Remotes.PlayDialogue, player, "L1_CoreFound")
			fire(Constants.Remotes.Notify, player, "CoreAcquired", "")
		end
	elseif kind == "PuzzleInput" then
		handlePuzzleInput(player, object)
	elseif kind == "Discovery" then
		local discoveryId = object:GetAttribute("DiscoveryId")
		if type(discoveryId) == "string" and ProgressionService.AddDiscovery(player, discoveryId) then
			sendPuzzleState(player, "Discovery:" .. discoveryId, { Solved = true })
			local dialogueId = object:GetAttribute("DialogueId")
			if type(dialogueId) == "string" then
				fire(Constants.Remotes.PlayDialogue, player, dialogueId)
			end
			fire(Constants.Remotes.Notify, player, "Discovery", discoveryId)
		end
	elseif kind == "Inscription" then
		local dialogueId = object:GetAttribute("DialogueId")
		if type(dialogueId) == "string" then
			fire(Constants.Remotes.PlayDialogue, player, dialogueId)
		end
	end
end

local function bind(object: Instance)
	local prompt = object:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not prompt then
		warn("[Puzzle] Interactable without ProximityPrompt: " .. object:GetFullName())
		return
	end
	prompt.Triggered:Connect(function(player)
		onTriggered(object, prompt, player)
	end)
end

function PuzzleService.Init()
	for _, object in CollectionService:GetTagged(Constants.Tags.Interactable) do
		bind(object)
	end
	CollectionService:GetInstanceAddedSignal(Constants.Tags.Interactable):Connect(bind)
end

return PuzzleService
