--!strict
-- TemporalVisuals.luau  (client only)
-- One reusable component that drives every temporal and echo object, so no
-- object needs its own script.
--
--   Tag TF_Temporal + attribute TemporalState = "Past" | "Present"
--       Solid and visible only while the player is in that state. In the other
--       state it is drawn as a faint, non-solid "ghost" so puzzles can be read
--       by observation.
--   Tag TF_Echo
--       Invisible unless Echo Sight is active. May also be temporal, in which
--       case both conditions must hold.
--   Attribute TF_ForcedHidden = true (set locally by puzzle results)
--       Hidden and non-solid regardless of state (e.g. an opened gate).
--
-- Visibility is applied locally. Because every player's character is
-- simulated by its own client, a part made non-solid here only affects this
-- player, which keeps the time state per-player in a multiplayer server.

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local Constants = require(script.Parent.Parent.Constants)

local Tags = Constants.Tags
local Attr = Constants.Attributes

local TemporalVisuals = {}

local timeState: string = Constants.TimeState.Present
local echoActive = false
local ghostTransparency = 0.88
local tracked: { [Instance]: boolean } = {}
local baseTransparency: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local baseCollide: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local activeTweens: { [Instance]: Tween } = setmetatable({}, { __mode = "k" }) :: any

local function eachElement(root: Instance, fn: (Instance) -> ())
	fn(root)
	for _, d in root:GetDescendants() do
		fn(d)
	end
end

local function remember(inst: Instance)
	if baseTransparency[inst] ~= nil then
		return
	end
	if inst:IsA("BasePart") then
		baseTransparency[inst] = inst.Transparency
		baseCollide[inst] = inst.CanCollide
	elseif inst:IsA("Decal") then
		baseTransparency[inst] = inst.Transparency
	end
end

local function setTransparency(inst: Instance, target: number, duration: number)
	local existing = activeTweens[inst]
	if existing then
		existing:Cancel()
		activeTweens[inst] = nil
	end
	if duration <= 0 then
		(inst :: any).Transparency = target
		return
	end
	local tween =
		TweenService:Create(inst, TweenInfo.new(duration, Enum.EasingStyle.Sine), { Transparency = target })
	activeTweens[inst] = tween
	tween:Play()
end

-- Returns (visibility mode, solid). Mode: "Shown" | "Ghost" | "Hidden".
local function evaluate(root: Instance): (string, boolean)
	if root:GetAttribute("TF_ForcedHidden") == true then
		return "Hidden", false
	end
	local isTemporal = CollectionService:HasTag(root, Tags.Temporal)
	local isEcho = CollectionService:HasTag(root, Tags.Echo)
	local stateMatches = not isTemporal or root:GetAttribute(Attr.TemporalState) == timeState
	if isEcho and not echoActive then
		return "Hidden", false
	end
	if not stateMatches then
		if isEcho then
			return "Hidden", false -- echoes from the other state stay hidden
		end
		return "Ghost", false
	end
	return "Shown", true
end

local function apply(root: Instance, duration: number)
	local mode, solid = evaluate(root)
	local echoTransparency = root:GetAttribute(Attr.EchoTransparency)
	local isEcho = CollectionService:HasTag(root, Tags.Echo)
	local shown = mode == "Shown"

	eachElement(root, function(inst)
		remember(inst)
		if inst:IsA("BasePart") then
			local base = baseTransparency[inst] or 0
			local target
			if mode == "Shown" then
				target = if isEcho and type(echoTransparency) == "number" then echoTransparency else base
			elseif mode == "Ghost" then
				target = if base >= 1 then 1 else math.max(base, ghostTransparency)
			else
				target = 1
			end
			setTransparency(inst, target, duration)
			inst.CanCollide = solid and (baseCollide[inst] == true)
			inst.CanQuery = shown
			inst.CanTouch = shown
		elseif inst:IsA("Decal") then
			local base = baseTransparency[inst] or 0
			setTransparency(inst, if shown then base else 1, duration)
		elseif
			inst:IsA("SurfaceGui")
			or inst:IsA("BillboardGui")
			or inst:IsA("ParticleEmitter")
			or inst:IsA("Beam")
			or inst:IsA("Light")
			or inst:IsA("Trail")
			or inst:IsA("ProximityPrompt")
		then
			(inst :: any).Enabled = shown
		end
	end)
end

local function track(inst: Instance)
	if tracked[inst] then
		return
	end
	tracked[inst] = true
	apply(inst, 0)
	inst:GetAttributeChangedSignal("TF_ForcedHidden"):Connect(function()
		apply(inst, 0.6)
	end)
end

local function untrack(inst: Instance)
	if CollectionService:HasTag(inst, Tags.Temporal) or CollectionService:HasTag(inst, Tags.Echo) then
		return
	end
	tracked[inst] = nil
end

-- Track any other object whose visibility can be forced (puzzle-driven props).
function TemporalVisuals.Track(inst: Instance)
	track(inst)
end

function TemporalVisuals.Init(ghost: number)
	ghostTransparency = ghost
	for _, tag in { Tags.Temporal, Tags.Echo } do
		for _, inst in CollectionService:GetTagged(tag) do
			track(inst)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(track)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(untrack)
	end
end

function TemporalVisuals.SetTimeState(state: string, duration: number)
	if state == timeState then
		return
	end
	timeState = state
	for inst in tracked do
		if inst.Parent then
			apply(inst, duration)
		end
	end
end

function TemporalVisuals.SetEcho(active: boolean, duration: number)
	if active == echoActive then
		return
	end
	echoActive = active
	for inst in tracked do
		if inst.Parent and CollectionService:HasTag(inst, Tags.Echo) then
			apply(inst, duration)
		end
	end
end

function TemporalVisuals.GetTimeState(): string
	return timeState
end

function TemporalVisuals.IsEchoActive(): boolean
	return echoActive
end

-- Would a character at `position` be inside something that becomes solid in
-- `targetState`? Used to refuse a Time Shift that would trap the player.
function TemporalVisuals.WouldBlock(targetState: string, position: Vector3, halfExtents: Vector3): boolean
	for inst in tracked do
		if
			inst.Parent
			and CollectionService:HasTag(inst, Tags.Temporal)
			and inst:GetAttribute(Attr.TemporalState) == targetState
			and inst:GetAttribute("TF_ForcedHidden") ~= true
			and not CollectionService:HasTag(inst, Tags.Echo)
		then
			local blocked = false
			eachElement(inst, function(part)
				if not blocked and part:IsA("BasePart") and baseCollide[part] then
					local localPos = part.CFrame:PointToObjectSpace(position)
					local half = part.Size / 2 + halfExtents
					if
						math.abs(localPos.X) < half.X
						and math.abs(localPos.Y) < half.Y
						and math.abs(localPos.Z) < half.Z
					then
						blocked = true
					end
				end
			end)
			if blocked then
				return true
			end
		end
	end
	return false
end

-- Re-apply everything, e.g. after a level is rebuilt.
function TemporalVisuals.Refresh()
	for inst in tracked do
		if inst.Parent then
			apply(inst, 0)
		end
	end
end

return TemporalVisuals
