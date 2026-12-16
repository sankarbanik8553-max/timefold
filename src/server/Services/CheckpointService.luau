--!strict
-- CheckpointService.luau
-- Checkpoints are parts tagged TF_Checkpoint with attributes:
--   CheckpointId (string), LevelId (number), Order (number; 1 = level start).
-- Touching one activates it on the server if it belongs to the player's
-- current level and is further along than their current checkpoint.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)

local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local SessionService = require(script.Parent.SessionService)

local Attr = Constants.Attributes
local CheckpointService = {}

local function findCheckpoint(levelId: number, predicate: (BasePart) -> boolean): BasePart?
	for _, inst in CollectionService:GetTagged(Constants.Tags.Checkpoint) do
		if inst:IsA("BasePart") and inst:GetAttribute(Attr.LevelId) == levelId and predicate(inst) then
			return inst
		end
	end
	return nil
end

function CheckpointService.GetStart(levelId: number): BasePart?
	return findCheckpoint(levelId, function(p)
		return p:GetAttribute(Attr.Order) == 1
	end)
end

function CheckpointService.GetById(levelId: number, id: string): BasePart?
	return findCheckpoint(levelId, function(p)
		return p:GetAttribute(Attr.CheckpointId) == id
	end)
end

-- Where the player should appear: their active checkpoint, else the start.
function CheckpointService.GetSpawnCFrame(player: Player): CFrame?
	local session = SessionService.Get(player)
	local pad = (session.CheckpointId and CheckpointService.GetById(session.LevelId, session.CheckpointId))
		or CheckpointService.GetStart(session.LevelId)
	if not pad then
		return nil
	end
	-- Face +X (the direction of travel) and stand on top of the pad.
	local pos = pad.Position + Vector3.new(0, pad.Size.Y / 2 + 3, 0)
	return CFrame.lookAt(pos, pos + Vector3.xAxis)
end

function CheckpointService.GetActivePosition(player: Player): Vector3?
	local session = SessionService.Get(player)
	local pad = session.CheckpointId and CheckpointService.GetById(session.LevelId, session.CheckpointId)
	return pad and pad.Position
end

-- Restore the saved checkpoint when a level is continued.
function CheckpointService.RestoreFromSave(player: Player)
	local data = PlayerDataService.Get(player)
	local session = SessionService.Get(player)
	if not data or data.Checkpoint.LevelId ~= session.LevelId or not data.Checkpoint.CheckpointId then
		return
	end
	local pad = CheckpointService.GetById(session.LevelId, data.Checkpoint.CheckpointId)
	if pad then
		session.CheckpointId = data.Checkpoint.CheckpointId
		session.CheckpointOrder = (pad:GetAttribute(Attr.Order) :: number?) or 0
	end
end

local function onTouched(pad: BasePart, hit: BasePart)
	local character = hit:FindFirstAncestorOfClass("Model")
	local player = character and Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end
	local session = SessionService.Get(player)
	local levelId = pad:GetAttribute(Attr.LevelId)
	local order = pad:GetAttribute(Attr.Order)
	local id = pad:GetAttribute(Attr.CheckpointId)
	if
		not session.InLevel
		or levelId ~= session.LevelId
		or type(order) ~= "number"
		or type(id) ~= "string"
	then
		return
	end
	if order <= session.CheckpointOrder then
		return -- only move forward
	end
	session.CheckpointOrder = order
	session.CheckpointId = id
	ProgressionService.SetCheckpoint(player, levelId, id)
	if order > 1 then
		Remotes.Get(Constants.Remotes.Notify):FireClient(player, "Checkpoint", id)
	end
end

local function bind(inst: Instance)
	if inst:IsA("BasePart") then
		inst.Touched:Connect(function(hit)
			onTouched(inst, hit)
		end)
	end
end

function CheckpointService.Init()
	for _, inst in CollectionService:GetTagged(Constants.Tags.Checkpoint) do
		bind(inst)
	end
	CollectionService:GetInstanceAddedSignal(Constants.Tags.Checkpoint):Connect(bind)
end

return CheckpointService
