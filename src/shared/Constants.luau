--!strict
-- Constants.luau
-- Names shared by server and client: CollectionService tags, attribute names,
-- remote names and enum-like string values. Changing a value here changes it
-- everywhere, so level geometry built in Studio must use these exact strings.

local Constants = {}

Constants.Tags = table.freeze({
	-- Object that exists only in one temporal state. Attribute: TemporalState.
	Temporal = "TF_Temporal",
	-- Object only visible while Echo Sight is active.
	Echo = "TF_Echo",
	-- Checkpoint pad. Attributes: CheckpointId, LevelId, Order.
	Checkpoint = "TF_Checkpoint",
	-- Invisible zone that shows a tutorial hint. Attributes: HintId.
	HintZone = "TF_HintZone",
	-- Touching it resets the player to the last checkpoint.
	Hazard = "TF_Hazard",
	-- Level exit. Attributes: LevelId.
	LevelExit = "TF_LevelExit",
	-- Interactable object with a ProximityPrompt. Attributes: InteractId.
	Interactable = "TF_Interactable",
	-- Object whose state is driven by a puzzle. Attributes: PuzzleId, PuzzleRole.
	PuzzleDriven = "TF_PuzzleDriven",
	-- Dormant plant Aerin can wake with Nature Manipulation. Attributes: GrowId, LevelId.
	-- The grown geometry is tagged TF_PuzzleDriven with PuzzleId "Growth:<GrowId>"
	-- and PuzzleRole "ShowWhenSolved".
	Growable = "TF_Growable",
})

Constants.Attributes = table.freeze({
	TemporalState = "TemporalState", -- "Past" | "Present"
	BaseTransparency = "TF_BaseTransparency",
	BaseCanCollide = "TF_BaseCanCollide",
	EchoTransparency = "EchoTransparency",
	CheckpointId = "CheckpointId",
	LevelId = "LevelId",
	Order = "Order",
	HintId = "HintId",
	InteractId = "InteractId",
	PuzzleId = "PuzzleId",
	PuzzleRole = "PuzzleRole", -- e.g. "Door"
	RequiresState = "RequiresState", -- prompt only usable in this temporal state
	RequiresTimeCore = "RequiresTimeCore",
	GrowId = "GrowId",
	RequiresCharacter = "RequiresCharacter", -- hint zone only shown for this character
})

Constants.TimeState = table.freeze({
	Present = "Present",
	Past = "Past",
})

-- Remote names. The server creates every remote at start-up (see Net/Remotes).
Constants.Remotes = table.freeze({
	-- client -> server
	ClientReady = "ClientReady",
	StartGame = "StartGame", -- (mode: "New" | "Continue")
	RequestTimeShift = "RequestTimeShift",
	RequestEchoSight = "RequestEchoSight",
	RequestCharacterSwitch = "RequestCharacterSwitch", -- (characterId)
	RequestNatureGrow = "RequestNatureGrow", -- Aerin: wake the nearest dormant plant
	UpdateSettings = "UpdateSettings", -- (settings table)
	ReturnToMenu = "ReturnToMenu",
	-- server -> client
	ProfileSnapshot = "ProfileSnapshot", -- sanitised public profile
	TimeStateChanged = "TimeStateChanged", -- (state)
	EchoSightChanged = "EchoSightChanged", -- (active, duration)
	PuzzleStateChanged = "PuzzleStateChanged", -- (puzzleId, publicState)
	PlayDialogue = "PlayDialogue", -- (sequenceId)
	ShowHint = "ShowHint", -- (hintId)
	Notify = "Notify", -- (kind, text)
	LevelStarted = "LevelStarted", -- (levelId)
	LevelCompleted = "LevelCompleted", -- (levelId, summary)
	Respawned = "Respawned", -- (reason)
})

return table.freeze(Constants)
