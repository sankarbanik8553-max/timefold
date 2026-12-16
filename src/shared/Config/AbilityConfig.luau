--!strict
-- AbilityConfig.luau
-- Canon abilities only. Proposed expansions from the visual board (Time
-- Resonance, Temporal Rewind) are listed in docs/FEATURE_CHECKLIST.md and are
-- NOT implemented until approved.

export type AbilityDef = {
	Id: string,
	DisplayName: string,
	Owner: string,
	Description: string,
	Cooldown: number,
	Duration: number?, -- for timed abilities
	Range: number?, -- for targeted abilities, in studs
	Milestone: number, -- roadmap milestone where it is implemented
	Implemented: boolean,
}

local Abilities: { [string]: AbilityDef } = {
	TimeShift = {
		Id = "TimeShift",
		DisplayName = "Time Shift",
		Owner = "Aaron",
		Description = "Switch the world around you between its Present and Past states.",
		Cooldown = 0.6,
		Milestone = 2,
		Implemented = true,
	},
	EchoSight = {
		Id = "EchoSight",
		DisplayName = "Echo Sight",
		Owner = "Aaron",
		Description = "See traces of the past: hidden symbols, objects and memories.",
		Cooldown = 2,
		Duration = 6,
		Milestone = 2,
		Implemented = true,
	},
	NatureManipulation = {
		Id = "NatureManipulation",
		DisplayName = "Nature Manipulation",
		Owner = "Aerin",
		Description = "Grow vines, restore natural bridges and wake ancient plant mechanisms.",
		Cooldown = 1,
		Range = 12,
		Milestone = 3,
		Implemented = true,
	},
	TemporalControl = {
		Id = "TemporalControl",
		DisplayName = "Temporal Control",
		Owner = "Kael",
		Description = "Slow and stabilise unstable objects and time anomalies.",
		Cooldown = 4,
		Duration = 5,
		Milestone = 3,
		Implemented = false,
	},
	TechManipulation = {
		Id = "TechManipulation",
		DisplayName = "Technology Manipulation",
		Owner = "Nyra",
		Description = "Repair generators, redirect energy and open Chronari machinery.",
		Cooldown = 1,
		Milestone = 3,
		Implemented = false,
	},
}

return {
	Abilities = Abilities,
}
