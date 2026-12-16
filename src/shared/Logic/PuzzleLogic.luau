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

-- Set puzzle: every input in `solution` must be activated, in any order.
-- `inputs` lists every input of the puzzle, including decoys. Activating a
-- decoy clears the set. Returns a new table; `activated` is never modified.
function PuzzleLogic.SetStep(
	solution: { string },
	inputs: { string },
	activated: { [string]: boolean },
	input: string
): ({ [string]: boolean }, StepResult)
	local count = 0
	for _, id in solution do
		if activated[id] then
			count += 1
		end
	end
	if count >= #solution then
		return table.clone(activated), "Ignored" -- already solved
	end
	if table.find(inputs, input) == nil then
		return table.clone(activated), "Ignored" -- not part of this puzzle
	end
	if table.find(solution, input) == nil then
		return {}, "Wrong" -- a decoy
	end
	if activated[input] then
		return table.clone(activated), "Ignored" -- already lit
	end
	local nextSet = table.clone(activated)
	nextSet[input] = true
	if count + 1 == #solution then
		return nextSet, "Solved"
	end
	return nextSet, "Progress"
end

return PuzzleLogic
