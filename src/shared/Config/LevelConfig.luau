--!strict
-- LevelConfig.luau
-- The canon 8 regions and 20 levels (4+2+2+3+2+2+3+2).
-- `Built = true` means geometry exists in the project. Levels 1 and 2 are built
-- in the current milestone; the rest are design entries that drive menus,
-- saves and the roadmap.

export type ChapterDef = {
	Id: number,
	Name: string,
	Theme: string,
	FirstLevel: number,
	LastLevel: number,
	Palette: { Primary: { number }, Secondary: { number }, Fog: { number } },
	MusicKey: string,
}

export type LevelDef = {
	Id: number,
	Chapter: number,
	Name: string,
	Objective: string,
	Introduces: { string },
	Recruits: string?, -- character recruited in this level
	Mandatory: boolean,
	Built: boolean,
	-- Camera bounds along the side-view plane (world X / Y), only for built levels.
	CameraBounds: { MinX: number, MaxX: number, MinY: number, MaxY: number }?,
	-- World X of the level's local origin, so built levels never overlap.
	Origin: number?,
	Story: string,
}

local Chapters: { ChapterDef } = {
	{
		Id = 1,
		Name = "Ancient Forest",
		Theme = "Forgotten nature, ancient ruins, mysterious discovery",
		FirstLevel = 1,
		LastLevel = 4,
		Palette = { Primary = { 70, 130, 60 }, Secondary = { 64, 232, 255 }, Fog = { 150, 190, 160 } },
		MusicKey = "AncientForest",
	},
	{
		Id = 2,
		Name = "Sunken Ruins",
		Theme = "Submerged civilisation and forgotten memories",
		FirstLevel = 5,
		LastLevel = 6,
		Palette = { Primary = { 40, 110, 140 }, Secondary = { 120, 230, 220 }, Fog = { 70, 120, 140 } },
		MusicKey = "SunkenRuins",
	},
	{
		Id = 3,
		Name = "Crystal Canyons",
		Theme = "Ancient energy and unstable geological formations",
		FirstLevel = 7,
		LastLevel = 8,
		Palette = { Primary = { 140, 70, 200 }, Secondary = { 255, 120, 220 }, Fog = { 110, 80, 150 } },
		MusicKey = "CrystalCanyons",
	},
	{
		Id = 4,
		Name = "Abandoned City",
		Theme = "Lost civilisation and advanced machinery",
		FirstLevel = 9,
		LastLevel = 11,
		Palette = { Primary = { 160, 140, 110 }, Secondary = { 255, 190, 80 }, Fog = { 170, 160, 140 } },
		MusicKey = "AbandonedCity",
	},
	{
		Id = 5,
		Name = "Echo Caverns",
		Theme = "Memory, sound and temporal echoes",
		FirstLevel = 12,
		LastLevel = 13,
		Palette = { Primary = { 30, 50, 110 }, Secondary = { 90, 200, 255 }, Fog = { 20, 30, 60 } },
		MusicKey = "EchoCaverns",
	},
	{
		Id = 6,
		Name = "Temporal Peaks",
		Theme = "Extreme temporal instability",
		FirstLevel = 14,
		LastLevel = 15,
		Palette = { Primary = { 180, 200, 230 }, Secondary = { 150, 110, 255 }, Fog = { 190, 200, 230 } },
		MusicKey = "TemporalPeaks",
	},
	{
		Id = 7,
		Name = "Time Lab",
		Theme = "The truth behind the Chronari",
		FirstLevel = 16,
		LastLevel = 18,
		Palette = { Primary = { 30, 60, 90 }, Secondary = { 64, 232, 255 }, Fog = { 20, 40, 60 } },
		MusicKey = "TimeLab",
	},
	{
		Id = 8,
		Name = "Final Timeline",
		Theme = "Final confrontation and restoration",
		FirstLevel = 19,
		LastLevel = 20,
		Palette = { Primary = { 200, 60, 160 }, Secondary = { 255, 160, 60 }, Fog = { 90, 30, 80 } },
		MusicKey = "FinalTimeline",
	},
}

local function level(
	id: number,
	chapter: number,
	name: string,
	objective: string,
	introduces: { string },
	story: string,
	recruits: string?
): LevelDef
	return {
		Id = id,
		Chapter = chapter,
		Name = name,
		Objective = objective,
		Introduces = introduces,
		Recruits = recruits,
		Mandatory = true,
		Built = false,
		Story = story,
	}
end

local Levels: { LevelDef } = {
	-- Chapter 1: Ancient Forest
	level(
		1,
		1,
		"The Whispering Grove",
		"Find the source of the strange light in the forest.",
		{ "Movement", "Jumping", "Interaction", "TimeShift", "EchoSight" },
		"Aaron discovers the Time Core and opens a sealed Chronari gate."
	),
	level(
		2,
		1,
		"Roots of the Past",
		"Follow the Chronari path deeper into the forest.",
		{ "TimeStatePlatforms", "EchoClues" },
		"The forest shows traces of a city that once stood here."
	),
	level(
		3,
		1,
		"The Keeper of Leaves",
		"Restore the forest pathway.",
		{ "NatureManipulation", "Recruitment" },
		"Aaron meets Aerin, who helps him restore a pathway.",
		"Aerin"
	),
	level(
		4,
		1,
		"Heart of the Grove",
		"Reach the forest's ancient heart.",
		{ "CombinedPuzzles" },
		"The first sign that someone else is watching the Time Core."
	),
	-- Chapter 2: Sunken Ruins
	level(
		5,
		2,
		"Drowned Steps",
		"Cross the flooded settlement.",
		{ "MovingPlatforms", "WaterPuzzles" },
		"Aaron and Aerin explore the remains of an ancient settlement."
	),
	level(
		6,
		2,
		"The Frozen Hour",
		"Reach the temporal chamber.",
		{ "TemporalControl", "CharacterSwitching" },
		"Kael is found inside a temporal anomaly. He recognises the Time Core.",
		"Kael"
	),
	-- Chapter 3: Crystal Canyons
	level(
		7,
		3,
		"Resonant Hollow",
		"Restore the flow of energy through the crystals.",
		{ "EnergyPuzzles" },
		"Evidence that the Chronari experimented with energy and stability."
	),
	level(
		8,
		3,
		"Shattered Span",
		"Cross the canyon of unstable crystals.",
		{ "MultiStepPuzzles", "OptionalRoutes" },
		"A Chronari research outpost records a failed stabilisation test."
	),
	-- Chapter 4: Abandoned City
	level(
		9,
		4,
		"Silent Avenues",
		"Find a way into the old city.",
		{ "MechanicalSystems" },
		"The city stopped mid-day, the moment of the Great Fracture."
	),
	level(
		10,
		4,
		"The Engineer",
		"Restart the ancient generator.",
		{ "TechManipulation", "EnergyRedirection" },
		"Aaron finds Nyra repairing a Chronari generator his Time Core can wake.",
		"Nyra"
	),
	level(
		11,
		4,
		"Transit of Ghosts",
		"Ride the old transport line to the laboratories.",
		{ "CharacterBasedSolutions" },
		"Laboratory records mention a scientist who refused to stop the work."
	),
	-- Chapter 5: Echo Caverns
	level(
		12,
		5,
		"Hall of Voices",
		"Follow the echoes through the caverns.",
		{ "AdvancedEchoSight", "MemoryPuzzles" },
		"Memories show the hours before the Fracture."
	),
	level(
		13,
		5,
		"The Last Recording",
		"Recover the final Chronari memory.",
		{ "EchoSequences" },
		"The true consequences of the Great Fracture become clear."
	),
	-- Chapter 6: Temporal Peaks
	level(
		14,
		6,
		"Storm of Hours",
		"Climb through the temporal storm.",
		{ "AdvancedTimeShift", "ComplexPlatforming" },
		"The Fracture was not simply an accident."
	),
	level(
		15,
		6,
		"The Broken Summit",
		"Reach the summit observatory.",
		{ "CombinedAbilities" },
		"Someone continued the experiment after the Fracture."
	),
	-- Chapter 7: Time Lab
	level(
		16,
		7,
		"Archive of the Chronari",
		"Open the research archive.",
		{ "AdvancedMachinery" },
		"The history of the Chronari is recovered."
	),
	level(
		17,
		7,
		"Containment",
		"Pass through the temporal containment wing.",
		{ "CombinedCharacterPuzzles" },
		"Aaron begins to understand his ancestry."
	),
	level(
		18,
		7,
		"The Engine Room",
		"Reach the Chrono Engine's control chamber.",
		{ "EngineMechanics" },
		"The identity and intentions of the Keeper become clear."
	),
	-- Chapter 8: Final Timeline
	level(
		19,
		8,
		"Where Timelines Meet",
		"Cross the overlapping realities.",
		{ "OverlappingStates" },
		"Reality collapses around the Chrono Engine."
	),
	level(
		20,
		8,
		"The Keeper",
		"Restore the natural flow of time.",
		{ "FinalConfrontation" },
		"Aaron and his friends confront the Keeper."
	),
}

-- Levels 1 and 2 are built (procedural greybox, see server/World).
Levels[1].Built = true
Levels[1].CameraBounds = { MinX = -6, MaxX = 226, MinY = 4, MaxY = 40 }
-- Each built level sits at its own X origin so levels never overlap.
Levels[1].Origin = 0
Levels[2].Built = true
Levels[2].Origin = 1000
Levels[2].CameraBounds = { MinX = 994, MaxX = 1254, MinY = 4, MaxY = 40 }

local LevelConfig = {
	Chapters = Chapters,
	Levels = Levels,
	LevelCount = #Levels,
	FirstLevel = 1,
}

function LevelConfig.Get(id: number): LevelDef?
	return Levels[id]
end

function LevelConfig.GetChapter(id: number): ChapterDef?
	return Chapters[id]
end

function LevelConfig.ChapterForLevel(levelId: number): ChapterDef?
	for _, chapter in Chapters do
		if levelId >= chapter.FirstLevel and levelId <= chapter.LastLevel then
			return chapter
		end
	end
	return nil
end

-- The highest level a player may start. Unbuilt levels cannot be entered yet.
function LevelConfig.IsPlayable(levelId: number): boolean
	local def = Levels[levelId]
	return def ~= nil and def.Built
end

return LevelConfig
