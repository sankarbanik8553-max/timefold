--!strict
-- PuzzleLogic.luau
-- Pure rules for reusable puzzle kinds. The server owns the state; this module
-- only computes the next state so it can be unit tested.

local PuzzleLogic = {}

export type StepResult = "Progress" | "Solved" | "Wrong" | "Ignored"

-- Sequence puzzle: inputs must be pressed in `solution` order.
-- `progress` is how many correct inputs have been made so far.
-- A wrong input resets progress to 0. Pressing the same first input again after
-- a reset counts as a fresh attempt.
function PuzzleLogic.SequenceStep(solution: { string }, progress: number, input: string): (number, StepResult)
	if progress >= #solution then
		return progress, "Ignored" -- already solved
	end
	if table.find(solution, input) == nil then
		return progress, "Ignored" -- not part of this puzzle
	end
	if solution[progress + 1] == input then
		local nextProgress = progress + 1
		if nextProgress == #solution then
			return nextProgress, "Solved"
		end
		return nextProgress, "Progress"
	end
	return 0, "Wrong"
end

return PuzzleLogic
