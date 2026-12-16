--!strict
-- Builder.luau
-- Small helpers for building greybox level geometry from code. The same tags
-- and attributes are used for geometry built by hand in Studio, so a level can
-- later be rebuilt in Studio without touching any system code.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage:WaitForChild("Shared").Constants)

local Builder = {}

export type PartProps = {
	Color: Color3?,
	Material: Enum.Material?,
	Transparency: number?,
	CanCollide: boolean?,
	Shape: Enum.PartType?,
	Class: string?, -- "Part" | "WedgePart"
	Decor: boolean?, -- non-colliding, not queryable, no shadow cost
	Attributes: { [string]: any }?,
	Tags: { string }?,
}

function Builder.Part(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	props: PartProps?
): BasePart
	local p = props or {}
	local part = Instance.new((p.Class or "Part") :: any) :: BasePart
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = p.Color or Color3.fromRGB(120, 120, 120)
	part.Material = p.Material or Enum.Material.SmoothPlastic
	part.Transparency = p.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if p.Shape and part:IsA("Part") then
		part.Shape = p.Shape
	end
	if p.Decor then
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	elseif p.CanCollide ~= nil then
		part.CanCollide = p.CanCollide
	end
	for key, value in p.Attributes or {} do
		part:SetAttribute(key, value)
	end
	for _, tag in p.Tags or {} do
		CollectionService:AddTag(part, tag)
	end
	part.Parent = parent
	return part
end

function Builder.Model(
	parent: Instance,
	name: string,
	attributes: { [string]: any }?,
	tags: { string }?
): Model
	local model = Instance.new("Model")
	model.Name = name
	for key, value in attributes or {} do
		model:SetAttribute(key, value)
	end
	for _, tag in tags or {} do
		CollectionService:AddTag(model, tag)
	end
	model.Parent = parent
	return model
end

function Builder.Folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- Mark an existing instance as belonging to a temporal state.
function Builder.Temporal(inst: Instance, state: string)
	inst:SetAttribute(Constants.Attributes.TemporalState, state)
	CollectionService:AddTag(inst, Constants.Tags.Temporal)
end

function Builder.Echo(inst: Instance, echoTransparency: number?)
	if echoTransparency then
		inst:SetAttribute(Constants.Attributes.EchoTransparency, echoTransparency)
	end
	CollectionService:AddTag(inst, Constants.Tags.Echo)
end

export type PromptProps = {
	ActionText: string,
	ObjectText: string,
	HoldDuration: number?,
	MaxDistance: number?,
}

function Builder.Prompt(parent: BasePart, props: PromptProps): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = props.ActionText
	prompt.ObjectText = props.ObjectText
	prompt.HoldDuration = props.HoldDuration or 0
	prompt.MaxActivationDistance = props.MaxDistance or 9
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.Style = Enum.ProximityPromptStyle.Default
	prompt.Parent = parent
	return prompt
end

function Builder.Billboard(
	parent: BasePart,
	text: string,
	color: Color3,
	size: UDim2?,
	offset: Vector3?
): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Size = size or UDim2.fromOffset(120, 60)
	gui.StudsOffset = offset or Vector3.new(0, 3, 0)
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.MaxDistance = 120
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.4
	label.Parent = gui
	gui.Parent = parent
	return gui
end

-- An emitter of soft floating motes. Kept light for mobile.
function Builder.Motes(parent: BasePart, color: Color3, rate: number)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.25),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new(0.2)
	emitter.Lifetime = NumberRange.new(4, 7)
	emitter.Rate = rate
	emitter.Speed = NumberRange.new(0.3, 1)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, 0.3, 0)
	emitter.Parent = parent
	return emitter
end

return Builder
