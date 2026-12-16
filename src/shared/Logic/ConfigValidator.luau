--!strict
-- ConfigValidator.luau
-- Checks the canon structure in config: 4 characters, 8 chapters, 20 levels,
-- contiguous chapter ranges, recruitment levels that match the story, and
-- puzzles that reference real levels. Returns a list of problems (empty = ok).
-- Run by the server at start-up and by the unit tests.

local ConfigValidator = {}

function ConfigValidator.Validate(characterConfig: any, levelConfig: any, puzzleConfig: any): { string }
	local problems = {}
	local function fail(msg: string)
		table.insert(problems, msg)
	end

	-- Characters
	local expected = { Aaron = 1, Aerin = 3, Kael = 6, Nyra = 10 }
	local count = 0
	for id, def in characterConfig.Characters do
		count += 1
		if expected[id] == nil then
			fail("Unexpected playable character: " .. tostring(id))
		elseif def.UnlockLevel ~= expected[id] then
			fail(("%s should unlock in level %d, got %s"):format(id, expected[id], tostring(def.UnlockLevel)))
		end
		if def.Id ~= id then
			fail("Character id mismatch for " .. tostring(id))
		end
	end
	if count ~= 4 then
		fail(("Expected 4 playable characters, found %d"):format(count))
	end

	-- Chapters and levels
	local chapters = levelConfig.Chapters
	local levels = levelConfig.Levels
	if #chapters ~= 8 then
		fail(("Expected 8 chapters, found %d"):format(#chapters))
	end
	if #levels ~= 20 then
		fail(("Expected 20 levels, found %d"):format(#levels))
	end
	local nextLevel = 1
	for index, chapter in chapters do
		if chapter.Id ~= index then
			fail("Chapter ids must be 1..8 in order")
		end
		if chapter.FirstLevel ~= nextLevel then
			fail(("Chapter %d should start at level %d"):format(index, nextLevel))
		end
		nextLevel = chapter.LastLevel + 1
	end
	if nextLevel ~= #levels + 1 then
		fail("Chapters do not cover every level exactly once")
	end
	for index, def in levels do
		if def.Id ~= index then
			fail(("Level at index %d has id %s"):format(index, tostring(def.Id)))
		end
		local chapter = chapters[def.Chapter]
		if not chapter or index < chapter.FirstLevel or index > chapter.LastLevel then
			fail(("Level %d is assigned to the wrong chapter"):format(index))
		end
		if def.Recruits then
			local character = characterConfig.Characters[def.Recruits]
			if not character or character.UnlockLevel ~= index then
				fail(("Level %d recruits %s but the character config disagrees"):format(index, def.Recruits))
			end
		end
		if def.Built and not def.CameraBounds then
			fail(("Built level %d needs CameraBounds"):format(index))
		end
		if def.Built and type(def.Origin) ~= "number" then
			fail(("Built level %d needs an Origin"):format(index))
		end
	end

	-- Built levels must not overlap along X (each spans its camera bounds).
	for i, a in levels do
		for j, b in levels do
			if i < j and a.Built and b.Built and a.CameraBounds and b.CameraBounds then
				local ab, bb = a.CameraBounds, b.CameraBounds
				if ab.MinX - 40 < bb.MaxX + 40 and bb.MinX - 40 < ab.MaxX + 40 then
					fail(("Built levels %d and %d overlap"):format(i, j))
				end
			end
		end
	end

	-- Puzzles
	for id, puzzle in puzzleConfig.Puzzles do
		if puzzle.Id ~= id then
			fail("Puzzle id mismatch: " .. tostring(id))
		end
		if levels[puzzle.LevelId] == nil then
			fail(("Puzzle %s references missing level %s"):format(id, tostring(puzzle.LevelId)))
		end
		if puzzle.Kind == "Sequence" then
			if #puzzle.Solution < 2 then
				fail(("Sequence puzzle %s needs at least 2 steps"):format(id))
			end
		elseif puzzle.Kind == "Set" then
			if type(puzzle.Inputs) ~= "table" or #puzzle.Solution < 1 then
				fail(("Set puzzle %s needs Inputs and a Solution"):format(id))
			else
				for _, input in puzzle.Solution do
					if table.find(puzzle.Inputs, input) == nil then
						fail(("Set puzzle %s: solution input %s is not in Inputs"):format(id, input))
					end
				end
			end
		else
			fail(("Puzzle %s has unknown kind %s"):format(id, tostring(puzzle.Kind)))
		end
	end

	return problems
end

return ConfigValidator
