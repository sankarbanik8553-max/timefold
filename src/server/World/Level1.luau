--!strict
-- Level1.luau — Chapter 1, Ancient Forest: "The Whispering Grove"
-- Greybox prototype built from code (no Studio access was available while
-- writing it). Layout along world X; the play lane is Z = 0, ground top Y = 0.
--
--   x -20..60   Start clearing: move / jump tutorial          (CP1 L1_Start)
--   x  60..94   Ruined shrine with the Time Core               (CP2 L1_Shrine)
--   x  94..134  Chasm: the bridge only exists in the Past
--   x 134..182  Far side: inscription, 3 Past-only runes, gate (CP3 L1_FarSide)
--   x 182..236  Beyond the gate: optional echo memory, level exit
--
-- Puzzle logic: the gate is blocked by roots in the Present and sealed in the
-- Past. The sealed door opens when the runes are pressed in the order shown by
-- Echo Sight numerals (I, II, III), which are only visible in the Past.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Builder = require(script.Parent.Builder)
local Atmosphere = require(script.Parent.Atmosphere)

local Tags = Constants.Tags
local PAST = Constants.TimeState.Past
local PRESENT = Constants.TimeState.Present
local LEVEL_ID = 1

local C = {
	Grass = Color3.fromRGB(74, 118, 56),
	Earth = Color3.fromRGB(88, 68, 48),
	Stone = Color3.fromRGB(118, 122, 114),
	Moss = Color3.fromRGB(92, 110, 84),
	Chronari = Color3.fromRGB(160, 162, 176),
	Wood = Color3.fromRGB(96, 66, 42),
	Bark = Color3.fromRGB(70, 52, 38),
	Leaf = Color3.fromRGB(58, 112, 52),
	LeafDark = Color3.fromRGB(38, 82, 42),
	Cyan = Color3.fromRGB(64, 232, 255),
	Echo = Color3.fromRGB(170, 200, 255),
	Mist = Color3.fromRGB(180, 210, 195),
}

local Level1 = {}

local function ground(parent: Instance, name: string, x0: number, x1: number)
	-- Tall blocks so the chasm reads as a cliff.
	Builder.Part(parent, name, Vector3.new(x1 - x0, 60, 16), CFrame.new((x0 + x1) / 2, -30, 0), {
		Color = C.Grass,
		Material = Enum.Material.Grass,
	})
	Builder.Part(
		parent,
		name .. "Cliff",
		Vector3.new(x1 - x0, 58, 15.8),
		CFrame.new((x0 + x1) / 2, -31.2, 0),
		{
			Color = C.Earth,
			Material = Enum.Material.Slate,
			Decor = true,
		}
	)
end

local function checkpoint(parent: Instance, id: string, order: number, x: number, y: number?)
	local top = y or 0
	local pad =
		Builder.Part(parent, "Checkpoint_" .. id, Vector3.new(6, 0.4, 6), CFrame.new(x, top + 0.2, 0), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
			Attributes = { CheckpointId = id, LevelId = LEVEL_ID, Order = order },
			Tags = { Tags.Checkpoint },
		})
	Builder.Part(
		parent,
		"CheckpointGlow",
		Vector3.new(0.1, 3.4, 3.4),
		CFrame.new(x, top + 0.42, 0) * CFrame.Angles(0, 0, math.rad(90)),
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

local function hintZone(parent: Instance, hintId: string?, x0: number, x1: number, attrs: { [string]: any }?)
	local a = attrs or {}
	if hintId then
		a.HintId = hintId
	end
	local zone = Builder.Part(
		parent,
		"HintZone_" .. (hintId or a.DialogueId or "?"),
		Vector3.new(x1 - x0, 14, 16),
		CFrame.new((x0 + x1) / 2, 7, 0),
		{
			Transparency = 1,
			Decor = true,
			Attributes = a,
			Tags = { Tags.HintZone },
		}
	)
	return zone
end

local function tree(parent: Instance, x: number, z: number, height: number, rng: Random)
	local w = 2 + rng:NextNumber() * 2.5
	Builder.Part(
		parent,
		"Trunk",
		Vector3.new(height, w, w),
		CFrame.new(x, height / 2 - 1, z) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Bark,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)
	for i = 1, 3 do
		local s = height * (0.45 - i * 0.06) + rng:NextNumber() * 4
		local offset = Vector3.new(rng:NextNumber(-3, 3), height - 2 + i * 1.5 - 3, rng:NextNumber(-2, 2))
		Builder.Part(
			parent,
			"Canopy",
			Vector3.new(s, s * 0.8, s),
			CFrame.new(Vector3.new(x, 0, z) + offset),
			{
				Color = if i % 2 == 0 then C.LeafDark else C.Leaf,
				Material = Enum.Material.Grass,
				Shape = Enum.PartType.Ball,
				Decor = true,
			}
		)
	end
end

local function column(parent: Instance, x: number, z: number, height: number, broken: boolean)
	Builder.Part(
		parent,
		"Column",
		Vector3.new(height, 2.4, 2.4),
		CFrame.new(x, height / 2, z) * CFrame.Angles(0, 0, math.rad(90)),
		{
			Color = C.Chronari,
			Material = Enum.Material.Cobblestone,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		}
	)
	if not broken then
		Builder.Part(parent, "Capital", Vector3.new(3.2, 0.8, 3.2), CFrame.new(x, height + 0.4, z), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
			Decor = true,
		})
	end
	-- A thin cyan inlay: Chronari technology under the moss.
	Builder.Part(
		parent,
		"Inlay",
		Vector3.new(0.2, height * 0.6, 0.3),
		CFrame.new(x, height * 0.45, z + 1.15),
		{
			Color = C.Cyan,
			Material = Enum.Material.Neon,
			Transparency = 0.35,
			Decor = true,
		}
	)
end

-- One rune: a Past-only model with a pedestal (the interactable) and a symbol
-- made of parts, so the rune is identified by shape and name, not colour.
local function rune(parent: Instance, inputId: string, x: number)
	local model = Builder.Model(parent, "Rune_" .. inputId)
	Builder.Temporal(model, PAST)
	local pedestal = Builder.Part(model, "Pedestal", Vector3.new(2.2, 3, 2.2), CFrame.new(x, 1.5, -2.2), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
		Attributes = {
			InteractKind = "PuzzleInput",
			LevelId = LEVEL_ID,
			PuzzleId = "L1_ChronariGate",
			InputId = inputId,
			RequiresState = PAST,
		},
		Tags = { Tags.Interactable },
	})
	Builder.Prompt(pedestal, { ActionText = "Press", ObjectText = inputId .. " Rune", MaxDistance = 7 })
	local base = CFrame.new(x, 4.1, -2.2)
	local props = { Color = C.Stone, Material = Enum.Material.SmoothPlastic, Decor = true }
	if inputId == "Circle" then
		Builder.Part(model, "Symbol", Vector3.new(0.3, 1.6, 1.6), base * CFrame.Angles(0, math.rad(90), 0), {
			Color = props.Color,
			Material = props.Material,
			Shape = Enum.PartType.Cylinder,
			Decor = true,
		})
	elseif inputId == "Square" then
		Builder.Part(model, "Symbol", Vector3.new(1.4, 1.4, 0.3), base, props)
	else -- Triangle from two mirrored wedges
		Builder.Part(
			model,
			"Symbol",
			Vector3.new(0.3, 1.6, 0.8),
			base * CFrame.new(-0.4, 0, 0) * CFrame.Angles(0, math.rad(90), 0),
			{
				Color = props.Color,
				Material = props.Material,
				Class = "WedgePart",
				Decor = true,
			}
		)
		Builder.Part(
			model,
			"Symbol",
			Vector3.new(0.3, 1.6, 0.8),
			base * CFrame.new(0.4, 0, 0) * CFrame.Angles(0, math.rad(-90), 0),
			{
				Color = props.Color,
				Material = props.Material,
				Class = "WedgePart",
				Decor = true,
			}
		)
	end
	return model
end

-- Echo numeral above a rune: visible only with Echo Sight AND in the Past.
local function echoNumeral(parent: Instance, numeral: string, x: number)
	local anchor =
		Builder.Part(parent, "EchoNumeral_" .. numeral, Vector3.new(1, 1, 1), CFrame.new(x, 7.2, -2.2), {
			Transparency = 1,
			Decor = true,
		})
	Builder.Temporal(anchor, PAST)
	Builder.Echo(anchor, 1)
	local gui = Builder.Billboard(anchor, numeral, C.Echo, UDim2.fromOffset(90, 70), Vector3.zero)
	gui.AlwaysOnTop = true
	return anchor
end

local function buildStart(parent: Instance)
	checkpoint(parent, "L1_Start", 1, 0)
	hintZone(parent, "Move", -4, 16)
	hintZone(parent, "Jump", 22, 34)
	-- Fallen log to jump over.
	Builder.Part(
		parent,
		"FallenLog",
		Vector3.new(15, 3, 3),
		CFrame.new(32, 1.5, 0) * CFrame.Angles(0, math.rad(90), 0),
		{
			Color = C.Wood,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
		}
	)
	-- Raised ruin platform and a higher step.
	Builder.Part(parent, "RuinPlatform", Vector3.new(10, 4, 14), CFrame.new(48, 2, 0), {
		Color = C.Moss,
		Material = Enum.Material.Cobblestone,
	})
	Builder.Part(parent, "RuinStep", Vector3.new(5, 7, 14), CFrame.new(54.5, 3.5, -1), {
		Color = C.Stone,
		Material = Enum.Material.Cobblestone,
	})
	column(parent, 8, -6, 14, false)
	column(parent, 20, -6.5, 9, true)
	column(parent, 44, -6, 16, false)
end

local function buildShrine(parent: Instance)
	Builder.Part(parent, "ShrineDais", Vector3.new(14, 1, 12), CFrame.new(72, 0.5, 0), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
	})
	column(parent, 66, -5, 15, false)
	column(parent, 78, -5, 15, false)
	Builder.Part(parent, "ShrineLintel", Vector3.new(15, 1.6, 3), CFrame.new(72, 15.8, -5), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
		Decor = true,
	})
	local pedestal = Builder.Part(parent, "CorePedestal", Vector3.new(2, 3, 2), CFrame.new(72, 2.5, -2.6), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
		Attributes = { InteractKind = "TimeCorePickup", LevelId = LEVEL_ID },
		Tags = { Tags.Interactable },
	})
	Builder.Prompt(
		pedestal,
		{ ActionText = "Take", ObjectText = "Glowing Device", HoldDuration = 0.5, MaxDistance = 8 }
	)
	local gem = Builder.Part(parent, "PedestalCore", Vector3.new(1.3, 1.3, 1.3), CFrame.new(72, 5.1, -2.6), {
		Color = C.Cyan,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		Decor = true,
		Attributes = { PuzzleId = "TimeCore", PuzzleRole = "HideWhenSolved", Spin = true },
		Tags = { Tags.PuzzleDriven },
	})
	local light = Instance.new("PointLight")
	light.Color = C.Cyan
	light.Range = 14
	light.Brightness = 2
	light.Parent = gem
	Builder.Motes(gem, C.Cyan, 6)
	hintZone(parent, "Interact", 62, 70)
	checkpoint(parent, "L1_Shrine", 2, 86)
	hintZone(parent, "TimeShift", 86, 94, { RequiresTimeCore = true })
	hintZone(parent, nil, 89, 94, { DialogueId = "L1_BridgeSeen", RequiresTimeCore = true })
end

local function buildChasm(parent: Instance)
	-- Past: the intact Chronari bridge.
	local bridge = Builder.Model(parent, "AncientBridge")
	Builder.Temporal(bridge, PAST)
	Builder.Part(bridge, "Deck", Vector3.new(42, 1, 6), CFrame.new(114, -0.5, 0), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
	})
	for i = 0, 6 do
		Builder.Part(bridge, "Rail", Vector3.new(0.6, 3, 0.6), CFrame.new(95 + i * 6.3, 1.5, -2.7), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
			Decor = true,
		})
	end
	Builder.Part(bridge, "RailTop", Vector3.new(40, 0.4, 0.4), CFrame.new(114, 3.1, -2.7), {
		Color = C.Cyan,
		Material = Enum.Material.Neon,
		Decor = true,
	})
	-- Present: snapped planks hanging from each side.
	local ruins = Builder.Model(parent, "BrokenBridge")
	Builder.Temporal(ruins, PRESENT)
	Builder.Part(
		ruins,
		"HangingPlankA",
		Vector3.new(6, 0.8, 5),
		CFrame.new(96, -3, 0) * CFrame.Angles(0, 0, math.rad(-60)),
		{
			Color = C.Wood,
			Material = Enum.Material.Wood,
			Decor = true,
		}
	)
	Builder.Part(
		ruins,
		"HangingPlankB",
		Vector3.new(6, 0.8, 5),
		CFrame.new(132, -3, 0) * CFrame.Angles(0, 0, math.rad(60)),
		{
			Color = C.Wood,
			Material = Enum.Material.Wood,
			Decor = true,
		}
	)
	-- Mist in the gorge.
	local mist = Builder.Part(parent, "GorgeMist", Vector3.new(40, 1, 60), CFrame.new(114, -22, -20), {
		Color = C.Mist,
		Material = Enum.Material.SmoothPlastic,
		Transparency = 0.55,
		Decor = true,
	})
	Builder.Motes(mist, C.Mist, 4)
end

local function buildFarSide(parent: Instance)
	checkpoint(parent, "L1_FarSide", 3, 140)
	hintZone(parent, "EchoSight", 142, 150, { RequiresTimeCore = true })
	local stone =
		Builder.Part(parent, "InscriptionStone", Vector3.new(3, 4.5, 1.2), CFrame.new(150, 2.25, -3), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
			Attributes = {
				InteractKind = "Inscription",
				LevelId = LEVEL_ID,
				DialogueId = "L1_GateInscription",
			},
			Tags = { Tags.Interactable },
		})
	Builder.Prompt(stone, { ActionText = "Read", ObjectText = "Ancient Inscription", MaxDistance = 7 })
	Builder.Part(parent, "InscriptionGlow", Vector3.new(2.2, 0.15, 0.1), CFrame.new(150, 3.4, -2.35), {
		Color = C.Cyan,
		Material = Enum.Material.Neon,
		Decor = true,
	})
	hintZone(parent, "Gate", 152, 160, { RequiresTimeCore = true })

	-- Present-only echo: a Chronari researcher's trace pointing to the past.
	local ghost = Builder.Model(parent, "EchoResearcher")
	Builder.Temporal(ghost, PRESENT)
	Builder.Echo(ghost, 0.55)
	local body = Builder.Part(ghost, "Body", Vector3.new(1.6, 3.4, 1), CFrame.new(158, 1.7, -4), {
		Color = C.Echo,
		Material = Enum.Material.Neon,
		Decor = true,
		Transparency = 1,
	})
	Builder.Part(ghost, "Head", Vector3.new(1.1, 1.1, 1.1), CFrame.new(158, 4, -4), {
		Color = C.Echo,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		Decor = true,
		Transparency = 1,
	})
	Builder.Billboard(
		body,
		'"...the gate answers only to what was..."',
		C.Echo,
		UDim2.fromOffset(260, 50),
		Vector3.new(0, 4.2, 0)
	)

	-- Runes in a non-obvious left-to-right order; solution is Triangle, Circle, Square.
	rune(parent, "Circle", 160)
	rune(parent, "Square", 166)
	rune(parent, "Triangle", 172)
	echoNumeral(parent, "II", 160)
	echoNumeral(parent, "III", 166)
	echoNumeral(parent, "I", 172)

	-- The gate frame exists in both states.
	for _, z in { -9.2, 9.2 } do
		Builder.Part(parent, "GatePillar", Vector3.new(3, 26, 2.4), CFrame.new(180, 13, z), {
			Color = C.Chronari,
			Material = Enum.Material.Slate,
		})
	end
	Builder.Part(parent, "GateLintel", Vector3.new(4, 3, 21), CFrame.new(180, 27.5, 0), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
	})

	-- Present: roots have swallowed the gate.
	local roots = Builder.Model(parent, "RootWall")
	Builder.Temporal(roots, PRESENT)
	Builder.Part(roots, "RootMass", Vector3.new(4, 26, 16.4), CFrame.new(180, 13, 0), {
		Color = C.Bark,
		Material = Enum.Material.Wood,
	})
	for i = 1, 5 do
		Builder.Part(
			roots,
			"Root",
			Vector3.new(18, 1.6, 1.6),
			CFrame.new(178.5, 2 + i * 4, -7 + i * 2.6) * CFrame.Angles(0, math.rad(90), math.rad(20 + i * 10)),
			{
				Color = C.Bark,
				Material = Enum.Material.Wood,
				Shape = Enum.PartType.Cylinder,
				Decor = true,
			}
		)
	end

	-- Past: the sealed Chronari door, opened by the rune puzzle.
	local door = Builder.Model(
		parent,
		"SealedGate",
		{ PuzzleId = "L1_ChronariGate", PuzzleRole = "HideWhenSolved" },
		{ Tags.PuzzleDriven }
	)
	Builder.Temporal(door, PAST)
	Builder.Part(door, "Door", Vector3.new(2, 26, 16.4), CFrame.new(180, 13, 0), {
		Color = C.Chronari,
		Material = Enum.Material.Slate,
	})
	for i = -1, 1 do
		Builder.Part(door, "DoorLine", Vector3.new(0.2, 20, 0.35), CFrame.new(181.05, 12, i * 4), {
			Color = C.Cyan,
			Material = Enum.Material.Neon,
			Decor = true,
		})
	end
end

local function buildEnd(parent: Instance)
	Builder.Part(parent, "MossRock", Vector3.new(5, 3, 8), CFrame.new(193, 1.5, 0), {
		Color = C.Moss,
		Material = Enum.Material.Rock,
	})
	Builder.Part(parent, "HighLedge", Vector3.new(6, 1.2, 8), CFrame.new(200, 6.4, 0), {
		Color = C.Stone,
		Material = Enum.Material.Cobblestone,
	})
	-- Optional discovery: a memory fragment visible only with Echo Sight.
	local fragment =
		Builder.Part(parent, "MemoryFragment", Vector3.new(1.2, 1.2, 1.2), CFrame.new(200, 8.4, 0), {
			Color = C.Echo,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Ball,
			CanCollide = false,
			Attributes = {
				InteractKind = "Discovery",
				LevelId = LEVEL_ID,
				DiscoveryId = "L1_Memory1",
				DialogueId = "L1_Memory",
				PuzzleId = "Discovery:L1_Memory1",
				PuzzleRole = "HideWhenSolved",
				Spin = true,
			},
			Tags = { Tags.Interactable, Tags.PuzzleDriven },
		})
	Builder.Echo(fragment, 0.1)
	Builder.Prompt(fragment, { ActionText = "Touch", ObjectText = "Memory Fragment", MaxDistance = 7 })

	-- Exit portal.
	for _, z in { -6, 6 } do
		column(parent, 222, z, 14, false)
	end
	local ring = Builder.Part(
		parent,
		"PortalRing",
		Vector3.new(0.6, 11, 11),
		CFrame.new(222, 6.5, 0) * CFrame.Angles(0, math.rad(90), 0),
		{
			Color = C.Cyan,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			Transparency = 0.6,
			Decor = true,
		}
	)
	Builder.Motes(ring, C.Cyan, 10)
	Builder.Part(parent, "LevelExit", Vector3.new(3, 12, 16), CFrame.new(222, 6, 0), {
		Transparency = 1,
		CanCollide = false,
		Attributes = { LevelId = LEVEL_ID, RequiresTimeCore = true },
		Tags = { Tags.LevelExit },
	})
end

local function buildScenery(parent: Instance)
	local rng = Random.new(1701)
	-- Background ground with a gap behind the chasm.
	Builder.Part(parent, "BackgroundL", Vector3.new(160, 4, 120), CFrame.new(14, -2.1, -68), {
		Color = C.Grass,
		Material = Enum.Material.Grass,
		Decor = true,
	})
	Builder.Part(parent, "BackgroundR", Vector3.new(160, 4, 120), CFrame.new(214, -2.1, -68), {
		Color = C.Grass,
		Material = Enum.Material.Grass,
		Decor = true,
	})
	Builder.Part(parent, "BackgroundFar", Vector3.new(400, 4, 200), CFrame.new(110, -1.5, -228), {
		Color = C.LeafDark,
		Material = Enum.Material.Grass,
		Decor = true,
	})
	for x = -30, 250, 13 do
		if x < 92 or x > 136 then
			tree(parent, x + rng:NextNumber(-4, 4), rng:NextNumber(-34, -14), rng:NextNumber(20, 34), rng)
		end
		if rng:NextNumber() < 0.5 then
			tree(parent, x + rng:NextNumber(-4, 4), rng:NextNumber(-90, -50), rng:NextNumber(30, 46), rng)
		end
	end
	for i = 1, 6 do
		Builder.Part(
			parent,
			"Hill",
			Vector3.new(160, 70, 120),
			CFrame.new(-80 + i * 60, -20, -260 - (i % 2) * 40),
			{
				Color = C.LeafDark:Lerp(C.Mist, 0.5),
				Material = Enum.Material.Grass,
				Shape = Enum.PartType.Ball,
				Decor = true,
			}
		)
	end
	for _, x in { 30, 110, 190 } do
		local emitterPart = Builder.Part(parent, "Motes", Vector3.new(40, 10, 10), CFrame.new(x, 6, -4), {
			Transparency = 1,
			Decor = true,
		})
		Builder.Motes(emitterPart, Color3.fromRGB(220, 255, 200), 3)
	end
	-- Invisible boundaries at both ends.
	for _, x in { -22, 238 } do
		Builder.Part(parent, "Boundary", Vector3.new(2, 120, 40), CFrame.new(x, 40, 0), { Transparency = 1 })
	end
end

function Level1.Build(levelsFolder: Instance): Model
	local level = Builder.Model(levelsFolder, "Level_1", { LevelId = LEVEL_ID })
	local geometry = Builder.Folder(level, "Geometry")
	local interactive = Builder.Folder(level, "InteractiveObjects")
	local scenery = Builder.Folder(level, "Scenery")

	ground(geometry, "GroundWest", -24, 94)
	ground(geometry, "GroundEast", 134, 240)
	buildStart(interactive)
	buildShrine(interactive)
	buildChasm(interactive)
	buildFarSide(interactive)
	buildEnd(interactive)
	buildScenery(scenery)
	Atmosphere.Apply(1)
	return level
end

return Level1
