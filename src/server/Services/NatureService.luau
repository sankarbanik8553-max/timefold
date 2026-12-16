--!strict
-- NatureService.luau
-- Aerin's Nature Manipulation, server side. The client only asks to grow; the
-- server checks that Aerin is the active character, the player is in a level
-- and off cooldown, then finds the nearest dormant plant (TF_Growable) of this
-- level within range of the character. Growth is kept for the rest of the
-- level attempt (respawns and character switches keep it) and is shown on the
-- client through the same public puzzle state as puzzle-driven geometry.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityConfig = require(Shared.Config.AbilityConfig)
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)

local PlayerDataService = require(script.Parent.PlayerDataService)
local SessionService = require(script.Parent.SessionService)
local SecurityService = require(script.Parent.SecurityService)
local PuzzleService = require(script.Parent.PuzzleService)

local Attr = Constants.Attributes
local NATURE = AbilityConfig.Abilities.NatureManipulation

local NatureService = {}

local function budPosition(bud: Instance): Vector3?
	if bud:IsA("BasePart") then
		return bud.Position
	elseif bud:IsA("Model") then
		return bud:GetPivot().Position
	end
	return nil
end

-- Nearest dormant plant of `levelId` within range of `position`, or nil.
function NatureService.FindTarget(levelId: number, position: Vector3, grown: { [string]: boolean }): string?
	local bestId, bestDistance = nil, NATURE.Range or 12
	for _, bud in CollectionService:GetTagged(Constants.Tags.Growable) do
		local growId = bud:GetAttribute(Attr.GrowId)
		local budPos = budPosition(bud)
		if
			type(growId) == "string"
			and not grown[growId]
			and bud:GetAttribute(Attr.LevelId) == levelId
			and budPos
		then
			local distance = (budPos - position).Magnitude
			if distance <= bestDistance then
				bestId, bestDistance = growId, distance
			end
		end
	end
	return bestId
end

function NatureService.Init()
	SecurityService.Connect(Constants.Remotes.RequestNatureGrow, function(player: Player)
		local data = PlayerDataService.Get(player)
		local session = SessionService.Get(player)
		if not data or not session.InLevel or data.ActiveCharacter ~= NATURE.Owner then
			return
		end
		local now = os.clock()
		if now - session.LastGrow < NATURE.Cooldown then
			return
		end
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		session.LastGrow = now
		local growId = NatureService.FindTarget(session.LevelId, root.Position, session.Grown)
		if not growId then
			Remotes.Get(Constants.Remotes.Notify):FireClient(player, "NothingToGrow", "")
			return
		end
		session.Grown[growId] = true
		PuzzleService.SendGrowth(player, growId)
		Remotes.Get(Constants.Remotes.Notify):FireClient(player, "Grown", growId)
	end, { Rate = 2, Burst = 3 })
end

return NatureService
