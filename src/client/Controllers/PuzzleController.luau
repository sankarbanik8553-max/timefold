--!strict
-- PuzzleController.luau
-- Shows the public puzzle state the server sends:
-- * Rune pedestals light up (material + glow + "lit" text) as they are pressed
--   in the correct order and go dark after a wrong input.
-- * TF_PuzzleDriven objects with PuzzleRole "HideWhenSolved" disappear
--   (and stop colliding) when their puzzle is solved.
-- * Objects with attribute Spin = true slowly rotate and bob.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Net.Remotes)
local TemporalVisuals = require(Shared.Temporal.TemporalVisuals)

local ClientState = require(script.Parent.Parent.ClientState)
local AudioController = require(script.Parent.AudioController)
local EffectsController = require(script.Parent.EffectsController)

local Tags = Constants.Tags
local Attr = Constants.Attributes
local CYAN = Color3.fromRGB(64, 232, 255)
local STONE = Color3.fromRGB(118, 122, 114)

local PuzzleController = {}

local solved: { [string]: boolean } = {}
local spinners: { [BasePart]: CFrame } = {}

local function setRuneLit(pedestal: Instance, lit: boolean)
	local model = pedestal.Parent
	if not model then
		return
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name == "Symbol" then
			part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
			part.Color = if lit then CYAN else STONE
		end
	end
	local prompt = pedestal:FindFirstChildWhichIsA("ProximityPrompt")
	if prompt then
		prompt.ActionText = if lit then "Lit" else "Press"
	end
end

local function applyDriven(puzzleId: string)
	for _, inst in CollectionService:GetTagged(Tags.PuzzleDriven) do
		if inst:GetAttribute(Attr.PuzzleId) == puzzleId then
			local role = inst:GetAttribute(Attr.PuzzleRole)
			if role == "HideWhenSolved" then
				inst:SetAttribute("TF_ForcedHidden", solved[puzzleId] == true)
			elseif role == "ShowWhenSolved" then
				inst:SetAttribute("TF_ForcedHidden", solved[puzzleId] ~= true)
			end
		end
	end
end

local function onPuzzleState(puzzleId: string, state: { [string]: any })
	if type(puzzleId) ~= "string" or type(state) ~= "table" then
		return
	end
	solved[puzzleId] = state.Solved == true
	local lit = if type(state.Lit) == "table" then state.Lit else {}
	for _, inst in CollectionService:GetTagged(Tags.Interactable) do
		if inst:GetAttribute(Attr.PuzzleId) == puzzleId and inst:GetAttribute("InputId") ~= nil then
			setRuneLit(inst, state.Solved == true or table.find(lit, inst:GetAttribute("InputId")) ~= nil)
		end
	end
	applyDriven(puzzleId)
	if state.Result == "Progress" then
		AudioController.Play("RuneCorrect")
	elseif state.Result == "Wrong" then
		AudioController.Play("RuneWrong")
		EffectsController.Flash(Color3.fromRGB(255, 120, 90), 0.25)
	elseif state.Result == "Grown" then
		AudioController.Play("NatureGrow")
		EffectsController.Flash(Color3.fromRGB(190, 240, 140), 0.35)
	elseif state.Result == "Solved" then
		AudioController.Play("PuzzleSolved")
		EffectsController.Flash(Color3.fromRGB(150, 245, 255), 0.5)
	end
end

local function trackDriven(inst: Instance)
	TemporalVisuals.Track(inst)
	if inst:IsA("BasePart") and inst:GetAttribute("Spin") == true then
		spinners[inst] = inst.CFrame
	end
	local puzzleId = inst:GetAttribute(Attr.PuzzleId)
	if type(puzzleId) == "string" and solved[puzzleId] ~= nil then
		applyDriven(puzzleId)
	end
end

function PuzzleController.Init()
	for _, inst in CollectionService:GetTagged(Tags.PuzzleDriven) do
		trackDriven(inst)
	end
	CollectionService:GetInstanceAddedSignal(Tags.PuzzleDriven):Connect(trackDriven)
	Remotes.Get(Constants.Remotes.PuzzleStateChanged).OnClientEvent:Connect(onPuzzleState)

	-- Local-only cosmetic motion; anchored parts, no physics cost.
	local t = 0
	RunService.RenderStepped:Connect(function(dt)
		if ClientState.Settings.ReducedMotion then
			return
		end
		t += dt
		for part, base in spinners do
			if part.Parent then
				part.CFrame = base * CFrame.new(0, math.sin(t * 1.6) * 0.25, 0) * CFrame.Angles(0, t * 0.8, 0)
			else
				spinners[part] = nil
			end
		end
	end)
end

return PuzzleController
