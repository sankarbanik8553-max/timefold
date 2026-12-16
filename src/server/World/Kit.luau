--!strict
-- Kit.luau
-- Shared greybox pieces for level builders: ground, checkpoints, hint zones,
-- trees, Chronari columns and exits. A kit is bound to one level id and one
-- world X origin, so builders work in local coordinates (x = 0 at the level
-- start) and levels never overlap. Level 1 predates the kit and still has its
-- own copies of these helpers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Builder = require(script.Parent.Builder)

local Tags = Constants.Tags

local Kit = {}
Kit.__index = Kit

Kit.Colors = {
	Grass = Color3.fromRGB(74, 118, 56),
	Earth = Color3.fromRGB(88, 68, 48),
	Stone = Color3.fromRGB(118, 122, 114),
	Moss = Color3.fromRGB(92, 110, 84),
	Chronari = Color3.fromRGB(160, 162, 176),
	Wood = Color3.fromRGB(96, 66, 42),
	Bark = Color3.fromRGB(70, 52, 38),
	Leaf = Color3.fromRGB(58, 112, 52),
	LeafDark = Color3.fromRGB(38, 82, 42),
	Vine = Color3.fromRGB(88, 150, 64),
	Bloom = Color3.fromRGB(150, 214, 90),
	Cyan = Color3.fromRGB(64, 232, 255),
	Echo = Color3.fromRGB(170, 200, 255),
	Mist = Color3.fromRGB(180, 210, 195),
}
local C = Kit.Colors

export type Kit = typeof(setmetatable(
	{} :: {
		LevelId: number,
		Origin: number,
	},
	Kit
))

function Kit.new(levelId: number, origin: number): Kit
	return setmetatable({ LevelId = levelId, Origin = origin }, Kit)
end

-- World CFrame for a local position.
function Kit.At(self: Kit, x: number, y: number, z: number?): CFrame
	return CFrame.new(self.Origin + x, y, z or 0)
end

-- Solid ground from local x0 to x1 with its top at y = top (default 0).
function Kit.Ground(self: Kit, parent: Instance, name: string, x0: number, x1: number, top: number?)
	local t = top or 0
	Builder.Part(parent, name, Vector3.new(x1 - x0, 60, 16), self:At((x0 + x1) / 2, t - 30), {
		Color = C.Grass,
		Material = Enum.Material.Grass,
	})
	Builder.Part(parent, name .. "Cliff", Vector3.new(x1 - x0, 58, 15.8), self:At((x0 + x1) / 2, t - 31.2), {
		Color = C.Earth,
		Material = Enum.Material.Slate,
		Decor = true,
	})
end

function Kit.Checkpoint(
	self: Kit,
	parent: Instance,
	id: string,
	order: number,
	x: number,
	y: number?
): BasePart
	local top = y or 0
	local pad = Builder.Part(parent, "Checkpoint_" .. id, Vector3.new(6, 0.4, 6), self:At(x, top + 0.2), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
		Attributes = { CheckpointId = id, LevelId = self.LevelId, Order = order },
		Tags = { Tags.Checkpoint },
	})
	Builder.Part(
		parent,
		"CheckpointGlow",
		Vector3.new(0.1, 3.4, 3.4),
		self:At(x, top + 0.42) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Cyan,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
			Transparency = 0.3,
		}
	)
	return pad
end

-- Invisible zone that shows a hint and/or plays a dialogue once per attempt.
function Kit.HintZone(
	self: Kit,
	parent: Instance,
	hintId: string?,
	x0: number,
	x1: number,
	attrs: { [string]: any }?
): BasePart
	local a = attrs or {}
	if hintId then
		a.HintId = hintId
	end
	return Builder.Part(
		parent,
		"HintZone_" .. (hintId or a.DialogueId or "?"),
		Vector3.new(x1 - x0, 24, 16),
		self:At((x0 + x1) / 2, 10),
		{
			Transparency = 1,
			Decor = true,
			Attributes = a,
			Tags = { Tags.HintZone },
		}
	)
end

function Kit.Tree(self: Kit, parent: Instance, x: number, z: number, height: number, rng: Random)
	local w = 2 + rng:NextNumber() * 2.5
	Builder.Part(
		parent,
		"Trunk",
		Vector3.new(height, w, w),
		self:At(x, height / 2 - 1, z) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Bark,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)
	for i = 1, 3 do
		local s = height * (0.45 - i * 0.06) + rng:NextNumber() * 4
		Builder.Part(
			parent,
			"Canopy",
			Vector3.new(s, s * 0.8, s),
			self:At(x + rng:NextNumber(-3, 3), height - 5 + i * 1.5, z + rng:NextNumber(-2, 2)),
			{
				Color = if i % 2 == 0 then C.LeafDark else C.Leaf,
				Material = Enum.Material.Grass,
				Shape = Enum.PartType.Ball,
				Decor = true,
			}
		)
	end
end

function Kit.Column(self: Kit, parent: Instance, x: number, z: number, height: number, broken: boolean)
	Builder.Part(
		parent,
		"Column",
		Vector3.new(height, 2.4, 2.4),
		self:At(x, height / 2, z) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Chronari,
			Material = Enum.Material.Cobblestone,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)
	if not broken then
		Builder.Part(parent, "Capital", Vector3.new(3.2, 0.8, 3.2), self:At(x, height + 0.4, z), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
			Decor = true,
		})
	end
	Builder.Part(parent, "Inlay", Vector3.new(0.2, height * 0.6, 0.3), self:At(x, height * 0.45, z + 1.15), {
		Color = C.Cyan,
		Material = Enum.Material.Neon,
		Transparency = 0.35,
		Decor = true,
	})
end

-- Readable inscription / examine point that plays a dialogue.
function Kit.Inscription(
	self: Kit,
	parent: Instance,
	name: string,
	x: number,
	dialogueId: string,
	objectText: string
): BasePart
	local stone = Builder.Part(parent, name, Vector3.new(3, 4.5, 1.2), self:At(x, 2.25, -3), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
		Attributes = { InteractKind = "Inscription", LevelId = self.LevelId, DialogueId = dialogueId },
		Tags = { Tags.Interactable },
	})
	Builder.Prompt(stone, { ActionText = "Read", ObjectText = objectText, MaxDistance = 7 })
	Builder.Part(parent, name .. "Glow", Vector3.new(2.2, 0.15, 0.1), self:At(x, 3.4, -2.35), {
		Color = C.Cyan,
		Material = Enum.Material.Neon,
		Decor = true,
	})
	return stone
end

-- Exit portal between two columns. Requires the Time Core by default.
function Kit.Exit(self: Kit, parent: Instance, x: number)
	for _, z in { -6, 6 } do
		self:Column(parent, x, z, 14, false)
	end
	local ring = Builder.Part(
		parent,
		"PortalRing",
		Vector3.new(0.6, 11, 11),
		self:At(x, 6.5) * CFrame.Angles(0, math.rad(90), 0),
		{
			Color = C.Cyan,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			Transparency = 0.6,
			Decor = true,
		}
	)
	Builder.Motes(ring, C.Cyan, 10)
	Builder.Part(parent, "LevelExit", Vector3.new(3, 12, 16), self:At(x, 6), {
		Transparency = 1,
		CanCollide = false,
		Attributes = { LevelId = self.LevelId, RequiresTimeCore = true },
		Tags = { Tags.LevelExit },
	})
end

-- Invisible walls that keep the player inside the level.
function Kit.Boundaries(self: Kit, parent: Instance, x0: number, x1: number)
	for _, x in { x0, x1 } do
		Builder.Part(parent, "Boundary", Vector3.new(2, 120, 40), self:At(x, 40), { Transparency = 1 })
	end
end

-- Invisible plane that sends the player back to the checkpoint quickly.
function Kit.FallCatcher(self: Kit, parent: Instance, x0: number, x1: number, y: number)
	Builder.Part(parent, "FallCatcher", Vector3.new(x1 - x0, 2, 40), self:At((x0 + x1) / 2, y), {
		Transparency = 1,
		CanCollide = false,
		Tags = { Tags.Hazard },
	})
end

return Kit
