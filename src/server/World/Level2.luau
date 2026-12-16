--!strict
-- Level2.luau — Chapter 1, Ancient Forest: "Roots of the Past"
-- Greybox built from code (no Studio access was available while writing it).
-- Local coordinates: x = 0 at the level start; the level sits at world
-- X = LevelConfig Origin (1000). Lane Z = 0, ground top Y = 0.
--
--   x -20..40   Overgrown road, intro                          (CP1 L2_Start)
--   x  40..106  Sunken grove: time-state platforms over a drop
--               Past stump · pillar · Present trunk · pillar · Past root bridge
--   x 106..176  Root seals: five moss stones, three real seals shown by echo
--               handprints (Present + Echo Sight); root gate   (CP2 L2_Grove)
--   x 176..256  Beyond the gate: exit; optional Aerin route    (CP3 L2_Roots)
--               up a vine ladder and across a root bridge to a memory
--
-- Teaches: time-state platforms (Introduces: TimeStatePlatforms) and echo
-- clues (EchoClues). Aaron alone finishes the level. The Aerin route is
-- optional: on a replay after she joins (Level 3), she can wake the sleeping
-- roots. Nothing in this level introduces or names her.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local LevelConfig = require(Shared.Config.LevelConfig)
local Builder = require(script.Parent.Builder)
local Atmosphere = require(script.Parent.Atmosphere)
local Kit = require(script.Parent.Kit)

local Tags = Constants.Tags
local PAST = Constants.TimeState.Past
local PRESENT = Constants.TimeState.Present
local LEVEL_ID = 2
local PUZZLE_ID = "L2_RootSeals"
local C = Kit.Colors

local Level2 = {}

local function platform(
	kit: Kit.Kit,
	parent: Instance,
	name: string,
	x0: number,
	x1: number,
	state: string?,
	color: Color3,
	material: Enum.Material
): Instance
	local model = Builder.Model(parent, name)
	Builder.Part(model, "Top", Vector3.new(x1 - x0, 2, 6), kit:At((x0 + x1) / 2, -1), {
		Color = color,
		Material = material,
	})
	if state then
		Builder.Temporal(model, state)
	end
	return model
end

-- Stone pillar that exists in both times: the safe place to shift.
local function pillar(kit: Kit.Kit, parent: Instance, x: number)
	Builder.Part(parent, "Pillar", Vector3.new(6, 44, 6), kit:At(x, -22), {
		Color = C.Chronari,
		Material = Enum.Material.Cobblestone,
	})
	Builder.Part(parent, "PillarInlay", Vector3.new(4.6, 0.15, 0.2), kit:At(x, -0.4, 3.05), {
		Color = C.Cyan,
		Material = Enum.Material.Neon,
		Transparency = 0.2,
		Decor = true,
	})
end

local function buildRoad(kit: Kit.Kit, parent: Instance)
	kit:Checkpoint(parent, "L2_Start", 1, 0)
	-- Paving stones poking through the grass: the old road.
	for i = 0, 7 do
		Builder.Part(parent, "Paving", Vector3.new(3.4, 0.2, 5), kit:At(6 + i * 4.2, 0.05, 0.5), {
			Color = C.Stone,
			Material = Enum.Material.Slate,
			Decor = true,
		})
	end
	kit:Column(parent, 12, -6, 12, true)
	kit:Column(parent, 30, -6.5, 16, false)
	kit:HintZone(parent, "Platforms", 28, 40, { RequiresTimeCore = true })
	kit:HintZone(parent, nil, 33, 40, { DialogueId = "L2_PlatformsSeen", RequiresTimeCore = true })
end

local function buildSunkenGrove(kit: Kit.Kit, parent: Instance)
	-- Route: shift to Past → stump → pillar → shift to Present → trunk → pillar
	-- → shift to Past → root bridge → far bank. Ghosts show the other time.
	platform(kit, parent, "PastStump", 44, 52, PAST, C.Bark, Enum.Material.Wood)
	pillar(kit, parent, 60)
	platform(kit, parent, "PresentTrunk", 68, 76, PRESENT, C.Wood, Enum.Material.Wood)
	pillar(kit, parent, 84)
	platform(kit, parent, "PastRootBridge", 91, 102, PAST, C.Vine, Enum.Material.Grass)

	-- Decoration that sells each time: a living canopy root in the Past, a
	-- snapped stump in the Present.
	local pastDecor = Builder.Model(parent, "PastGroveDecor")
	Builder.Temporal(pastDecor, PAST)
	Builder.Part(
		pastDecor,
		"StumpTrunk",
		Vector3.new(8, 4, 4),
		kit:At(48, -6) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Bark,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)
	local presentDecor = Builder.Model(parent, "PresentGroveDecor")
	Builder.Temporal(presentDecor, PRESENT)
	Builder.Part(
		presentDecor,
		"SnappedStump",
		Vector3.new(3, 3.5, 3.5),
		kit:At(48, -14) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Bark,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)

	-- Quick reset when falling, and mist to hide the bottom.
	kit:FallCatcher(parent, 40, 106, -18)
	local mist = Builder.Part(parent, "GroveMist", Vector3.new(66, 1, 50), kit:At(73, -14, -12), {
		Color = C.Mist,
		Transparency = 0.5,
		Decor = true,
	})
	Builder.Motes(mist, C.Mist, 4)
end

-- One moss stone: the stone is the input; "Symbol" lights up when pressed.
local function sealStone(kit: Kit.Kit, parent: Instance, inputId: string, x: number, isSeal: boolean)
	local model = Builder.Model(parent, "Seal_" .. inputId)
	local stone = Builder.Part(model, "Stone", Vector3.new(2.6, 2.4, 2.6), kit:At(x, 1.2, -2.4), {
		Color = C.Moss,
		Material = Enum.Material.Rock,
		Attributes = {
			InteractKind = "PuzzleInput",
			LevelId = LEVEL_ID,
			PuzzleId = PUZZLE_ID,
			InputId = inputId,
			RequiresState = PRESENT,
		},
		Tags = { Tags.Interactable },
	})
	Builder.Prompt(stone, { ActionText = "Press", ObjectText = "Moss Stone", MaxDistance = 7 })
	Builder.Part(model, "Symbol", Vector3.new(1.6, 0.12, 1.6), kit:At(x, 2.46, -2.4), {
		Color = C.Stone,
		Material = Enum.Material.SmoothPlastic,
		Decor = true,
	})
	if isSeal then
		-- Echo handprint on the front face: Present + Echo Sight only.
		local hand = Builder.Model(parent, "EchoHand_" .. inputId)
		Builder.Temporal(hand, PRESENT)
		Builder.Echo(hand, 0.15)
		local face = kit:At(x, 1.3, -1.05)
		Builder.Part(hand, "Palm", Vector3.new(0.8, 0.8, 0.1), face, {
			Color = C.Echo,
			Material = Enum.Material.Neon,
			Decor = true,
		})
		for i = -1.5, 1.5 do
			Builder.Part(hand, "Finger", Vector3.new(0.14, 0.5, 0.1), face * CFrame.new(i * 0.2, 0.62, 0), {
				Color = C.Echo,
				Material = Enum.Material.Neon,
				Decor = true,
			})
		end
		Builder.Part(
			hand,
			"Thumb",
			Vector3.new(0.14, 0.4, 0.1),
			face * CFrame.new(-0.5, 0.1, 0) * CFrame.Angles(0, 0, math.rad(40)),
			{
				Color = C.Echo,
				Material = Enum.Material.Neon,
				Decor = true,
			}
		)
	end
	return model
end

local function buildSeals(kit: Kit.Kit, parent: Instance)
	kit:Checkpoint(parent, "L2_Grove", 2, 112)
	kit:Inscription(parent, "SealInscription", 120, "L2_SealInscription", "Ancient Inscription")
	kit:HintZone(parent, "Seals", 122, 130, { RequiresTimeCore = true })

	-- Real seals: Stone2, Stone4, Stone5 (see PuzzleConfig.L2_RootSeals).
	local stones = { "Stone1", "Stone2", "Stone3", "Stone4", "Stone5" }
	for i, id in stones do
		sealStone(kit, parent, id, 130 + (i - 1) * 7, id == "Stone2" or id == "Stone4" or id == "Stone5")
	end

	-- A Chronari keeper's echo, kneeling by the stones (Present + Echo).
	local ghost = Builder.Model(parent, "EchoKeeper")
	Builder.Temporal(ghost, PRESENT)
	Builder.Echo(ghost, 0.55)
	local body = Builder.Part(ghost, "Body", Vector3.new(1.6, 2.6, 1), kit:At(162, 1.3, -4.5), {
		Color = C.Echo,
		Material = Enum.Material.Neon,
		Decor = true,
		Transparency = 1,
	})
	Builder.Part(ghost, "Head", Vector3.new(1.1, 1.1, 1.1), kit:At(162, 3.2, -4.5), {
		Color = C.Echo,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		Decor = true,
		Transparency = 1,
	})
	Builder.Billboard(
		body,
		'"...a hand on each, and the roots will listen..."',
		C.Echo,
		UDim2.fromOffset(260, 50),
		Vector3.new(0, 3.6, 0)
	)

	-- Arch around the gate (both times).
	for _, z in { -9.2, 9.2 } do
		Builder.Part(parent, "ArchPillar", Vector3.new(3, 24, 2.4), kit:At(172, 12, z), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
		})
	end
	Builder.Part(parent, "ArchLintel", Vector3.new(4, 3, 21), kit:At(172, 25.5), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
	})

	-- The root gate exists in both times, so it can't be skipped by shifting.
	local gate = Builder.Model(parent, "RootGate", { PuzzleId = PUZZLE_ID, PuzzleRole = "HideWhenSolved" }, {
		Tags.PuzzleDriven,
	})
	Builder.Part(gate, "RootMass", Vector3.new(4, 24, 16.4), kit:At(172, 12), {
		Color = C.Bark,
		Material = Enum.Material.Wood,
	})
	for i = 1, 5 do
		Builder.Part(
			gate,
			"Root",
			Vector3.new(16, 1.4, 1.4),
			kit:At(170.6, 2 + i * 4, -6 + i * 2.4) * CFrame.Angles(0, math.rad(90), math.rad(15 + i * 12)),
			{
				Color = C.Bark,
				Material = Enum.Material.Wood,
				Shape = Enum.PartType.Cylinder,
				Decor = true,
			}
		)
	end
end

-- A sleeping bud Aerin can wake. It disappears once the plant has grown.
local function bud(kit: Kit.Kit, parent: Instance, growId: string, x: number, y: number)
	local part =
		Builder.Part(parent, "Bud_" .. growId, Vector3.new(1.4, 1.4, 1.4), kit:At(x, y + 0.7, -2.2), {
			Color = C.Bloom,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Ball,
			Decor = true,
			Attributes = {
				GrowId = growId,
				LevelId = LEVEL_ID,
				PuzzleId = "Growth:" .. growId,
				PuzzleRole = "HideWhenSolved",
			},
			Tags = { Tags.Growable, Tags.PuzzleDriven },
		})
	Builder.Motes(part, C.Bloom, 3)
	for i = 0, 2 do
		Builder.Part(
			parent,
			"BudLeaf",
			Vector3.new(1.6, 0.15, 0.7),
			kit:At(x, y + 0.2, -2.2)
				* CFrame.Angles(0, math.rad(i * 120), math.rad(-20))
				* CFrame.new(0.8, 0, 0),
			{
				Color = C.Leaf,
				Material = Enum.Material.Grass,
				Decor = true,
			}
		)
	end
	return part
end

-- Geometry that appears when a bud is woken (hidden until then).
local function grown(parent: Instance, growId: string, name: string): Model
	local model = Builder.Model(
		parent,
		name,
		{ PuzzleId = "Growth:" .. growId, PuzzleRole = "ShowWhenSolved", TF_ForcedHidden = true },
		{ Tags.PuzzleDriven }
	)
	return model
end

local function buildBeyond(kit: Kit.Kit, parent: Instance)
	kit:Checkpoint(parent, "L2_Roots", 3, 182)

	-- Overhanging ledge the main path walks under (headroom 11 studs).
	Builder.Part(parent, "Ledge", Vector3.new(18, 1.2, 8), kit:At(213, 11.4), {
		Color = C.Stone,
		Material = Enum.Material.Cobblestone,
	})
	Builder.Part(parent, "LedgeRoots", Vector3.new(18, 2.5, 7), kit:At(213, 9.6), {
		Color = C.Bark,
		Material = Enum.Material.Wood,
		Decor = true,
	})
	-- Alcove with the memory fragment, out of reach without Aerin.
	Builder.Part(parent, "Alcove", Vector3.new(8, 1.2, 8), kit:At(238, 11.4), {
		Color = C.Stone,
		Material = Enum.Material.Cobblestone,
	})
	local fragment = Builder.Part(parent, "MemoryFragment", Vector3.new(1.2, 1.2, 1.2), kit:At(238, 13.4), {
		Color = C.Echo,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		Attributes = {
			InteractKind = "Discovery",
			LevelId = LEVEL_ID,
			DiscoveryId = "L2_Memory1",
			DialogueId = "L2_Memory",
			PuzzleId = "Discovery:L2_Memory1",
			PuzzleRole = "HideWhenSolved",
			Spin = true,
		},
		Tags = { Tags.Interactable, Tags.PuzzleDriven },
	})
	Builder.Prompt(fragment, { ActionText = "Touch", ObjectText = "Memory Fragment", MaxDistance = 7 })
	Builder.Motes(fragment, C.Echo, 4)

	-- Sleeping roots: Aaron can only examine them.
	local examine = Builder.Part(parent, "SleepingRoots", Vector3.new(3, 1.6, 2), kit:At(196, 0.8, -3.4), {
		Color = C.Bark,
		Material = Enum.Material.Wood,
		Attributes = { InteractKind = "Inscription", LevelId = LEVEL_ID, DialogueId = "L2_DormantRoots" },
		Tags = { Tags.Interactable },
	})
	Builder.Prompt(examine, { ActionText = "Examine", ObjectText = "Sleeping Roots", MaxDistance = 7 })
	kit:HintZone(parent, "Grow", 186, 200, { RequiresCharacter = "Aerin" })

	-- Bud 1 → vine ladder up to the ledge (climbable truss).
	bud(kit, parent, "L2_VineLadder", 199, 0)
	local ladder = grown(parent, "L2_VineLadder", "VineLadder")
	Builder.Part(ladder, "Vine", Vector3.new(2, 12, 2), kit:At(203, 6), {
		Class = "TrussPart",
		Color = C.Vine,
		Material = Enum.Material.Grass,
	})
	for i = 1, 4 do
		Builder.Part(ladder, "VineLeaf", Vector3.new(1.4, 0.15, 0.8), kit:At(203.9, i * 2.6, 0.6), {
			Color = C.Leaf,
			Material = Enum.Material.Grass,
			Decor = true,
		})
	end

	-- Bud 2 on the ledge → root bridge to the alcove.
	bud(kit, parent, "L2_RootBridge", 219, 12)
	local bridge = grown(parent, "L2_RootBridge", "RootBridge")
	Builder.Part(bridge, "Deck", Vector3.new(14, 1, 4), kit:At(227, 11.5), {
		Color = C.Vine,
		Material = Enum.Material.Grass,
	})
	Builder.Part(
		bridge,
		"Root",
		Vector3.new(14, 1.2, 1.2),
		kit:At(227, 11, -1.8) * CFrame.Angles(0, 0, math.rad(4)),
		{
			Color = C.Bark,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)

	kit:Exit(parent, 250)
end

local function buildScenery(kit: Kit.Kit, parent: Instance)
	local rng = Random.new(2024)
	Builder.Part(parent, "Background", Vector3.new(320, 4, 120), kit:At(118, -2.1, -68), {
		Color = C.Grass,
		Material = Enum.Material.Grass,
		Decor = true,
	})
	Builder.Part(parent, "BackgroundFar", Vector3.new(420, 4, 200), kit:At(118, -1.5, -228), {
		Color = C.LeafDark,
		Material = Enum.Material.Grass,
		Decor = true,
	})
	for x = -30, 270, 11 do
		kit:Tree(parent, x + rng:NextNumber(-3, 3), rng:NextNumber(-34, -14), rng:NextNumber(22, 36), rng)
		if rng:NextNumber() < 0.6 then
			kit:Tree(parent, x + rng:NextNumber(-4, 4), rng:NextNumber(-90, -50), rng:NextNumber(30, 48), rng)
		end
	end
	-- Ruined walls of the city the forest swallowed.
	for _, x in { 20, 128, 160, 228 } do
		Builder.Part(parent, "RuinWall", Vector3.new(10, rng:NextNumber(5, 12), 1.6), kit:At(x, 3, -10), {
			Color = C.Chronari:Lerp(C.Moss, 0.5),
			Material = Enum.Material.Cobblestone,
			Decor = true,
		})
	end
	for _, x in { 10, 80, 150, 220 } do
		local emitterPart = Builder.Part(parent, "Motes", Vector3.new(40, 10, 10), kit:At(x, 6, -4), {
			Transparency = 1,
			Decor = true,
		})
		Builder.Motes(emitterPart, Color3.fromRGB(220, 255, 200), 3)
	end
	kit:Boundaries(parent, -22, 266)
end

function Level2.Build(levelsFolder: Instance): Model
	local def = LevelConfig.Get(LEVEL_ID)
	local kit = Kit.new(LEVEL_ID, def and def.Origin or 1000)
	local level = Builder.Model(levelsFolder, "Level_2", { LevelId = LEVEL_ID })
	local geometry = Builder.Folder(level, "Geometry")
	local interactive = Builder.Folder(level, "InteractiveObjects")
	local scenery = Builder.Folder(level, "Scenery")

	kit:Ground(geometry, "GroundWest", -24, 40)
	kit:Ground(geometry, "GroundEast", 106, 268)
	buildRoad(kit, interactive)
	buildSunkenGrove(kit, interactive)
	buildSeals(kit, interactive)
	buildBeyond(kit, interactive)
	buildScenery(kit, scenery)
	Atmosphere.Apply(1)
	return level
end

return Level2
