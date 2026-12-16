--!strict
-- PuzzleConfig.luau
-- Data for reusable puzzle components. The server reads this to validate
-- solutions; clients only ever receive public state (solved / progress).
--
-- Kinds
--   Sequence  inputs must be activated in Solution order; a wrong one resets.
--   Set       every input in Solution must be activated, in any order. Inputs
--             lists every input including decoys; a decoy resets the set.

export type PuzzleDef = {
	Id: string,
	Kind: "Sequence" | "Set",
	LevelId: number,
	Solution: { string },
	-- Set puzzles: every input, decoys included.
	Inputs: { string }?,
	-- Inputs only respond in this temporal state (nil = any state).
	RequiresState: string?,
	Hint: string,
	SolvedDialogue: string?,
	WrongDialogue: string?,
}

local Puzzles: { [string]: PuzzleDef } = {
	L1_ChronariGate = {
		Id = "L1_ChronariGate",
		Kind = "Sequence",
		LevelId = 1,
		-- Order is revealed by Echo Sight glyphs (numbered, not colour-only).
		Solution = { "Triangle", "Circle", "Square" },
		RequiresState = "Past",
		Hint = "The gate remembers an order. Look for echoes near the runes.",
		SolvedDialogue = "L1_GateOpen",
		WrongDialogue = "L1_GateWrong",
	},
	L2_RootSeals = {
		Id = "L2_RootSeals",
		Kind = "Set",
		LevelId = 2,
		-- Echo Sight shows glowing handprints on the three real seals.
		Solution = { "Stone2", "Stone4", "Stone5" },
		Inputs = { "Stone1", "Stone2", "Stone3", "Stone4", "Stone5" },
		RequiresState = "Present",
		Hint = "Three hands sealed the roots. Echo Sight shows where they touched.",
		SolvedDialogue = "L2_SealsOpen",
		WrongDialogue = "L2_SealsWrong",
	},
}

return {
	Puzzles = Puzzles,
}
