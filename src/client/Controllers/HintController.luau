--!strict
-- HintController.luau
-- Shows tutorial hints and local story lines when the player enters a zone
-- tagged TF_HintZone. Each zone fires once per level attempt. Zones with
-- RequiresTimeCore = true wait until the player has the Time Core.
-- Presentation only: hints never change game state.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Signal = require(Shared.Util.Signal)

local ClientState = require(script.Parent.Parent.ClientState)

local HintController = {}
HintController.ShowHint = Signal.new() -- (hintId)
HintController.PlayDialogue = Signal.new() -- (dialogueId)

local player = Players.LocalPlayer
local seen: { [Instance]: boolean } = {}

local function inside(zone: BasePart, position: Vector3): boolean
	local p = zone.CFrame:PointToObjectSpace(position)
	local h = zone.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

function HintController.Init()
	ClientState.LevelStarted:Connect(function()
		table.clear(seen)
	end)
	task.spawn(function()
		while true do
			task.wait(0.2)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if ClientState.InLevel and root then
				for _, zone in CollectionService:GetTagged(Constants.Tags.HintZone) do
					if
						zone:IsA("BasePart")
						and not seen[zone]
						and (zone:GetAttribute("RequiresTimeCore") ~= true or ClientState.HasTimeCore())
						and (zone:GetAttribute("RequiresCharacter") == nil or zone:GetAttribute(
							"RequiresCharacter"
						) == ClientState.ActiveCharacter())
						and inside(zone, root.Position)
					then
						seen[zone] = true
						local hintId = zone:GetAttribute("HintId")
						local dialogueId = zone:GetAttribute("DialogueId")
						if type(hintId) == "string" then
							HintController.ShowHint:Fire(hintId)
						end
						if type(dialogueId) == "string" then
							HintController.PlayDialogue:Fire(dialogueId)
						end
					end
				end
			end
		end
	end)
end

return HintController
