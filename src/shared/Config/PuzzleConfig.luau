--!strict
-- PuzzleConfig.luau
-- Data for reusable puzzle components. The server reads this to validate
-- solutions; clients only ever receive public state (solved / progress).

export type SequencePuzzle = {
	Id: string,
	Kind: "Sequence",
	LevelId: number,
	-- Inputs must be activated in this order.
	Solution: { string },
	-- Inputs only respond in this temporal state (nil = any state).
	RequiresState: string?,
	Hint: string,
	SolvedDialogue: string?,
	WrongDialogue: string?,
}

local Puzzles: { [string]: SequencePuzzle } = {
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
}

return {
	Puzzles = Puzzles,
}
