--!strict
-- MainClient.client.luau
-- Client entry point. Initialises controllers in dependency order and turns
-- the server's state remotes into ClientState updates.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)

local ClientState = require(script.Parent:WaitForChild("ClientState"))
local Controllers = script.Parent:WaitForChild("Controllers")

local order = {
	"InputController",
	"MovementController",
	"CameraController",
	"AudioController",
	"EffectsController",
	"TimeCoreController",
	"NatureController",
	"PuzzleController",
	"HintController",
	"UIController",
}

-- A focused single-player presentation: hide the player list.
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)

for _, name in order do
	local ok, err = pcall(function()
		(require(Controllers:WaitForChild(name)) :: any).Init()
	end)
	if not ok then
		warn(("[Client] %s failed to initialise: %s"):format(name, tostring(err)))
	end
end

local R = Constants.Remotes

Remotes.Get(R.ProfileSnapshot).OnClientEvent:Connect(function(profile)
	if type(profile) == "table" then
		ClientState.SetProfile(profile)
	end
end)

Remotes.Get(R.LevelStarted).OnClientEvent:Connect(function(levelId: number)
	ClientState.InLevel = true
	ClientState.InputLocked = false
	ClientState.LevelId = levelId
	ClientState.LevelStarted:Fire(levelId)
end)

Remotes.Get(R.LevelCompleted).OnClientEvent:Connect(function(levelId: number, summary)
	ClientState.InLevel = false
	ClientState.InputLocked = true
	ClientState.LevelEnded:Fire(levelId, if type(summary) == "table" then summary else {})
end)

Remotes.Get(R.ClientReady):FireServer()
