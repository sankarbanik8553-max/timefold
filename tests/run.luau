-- tests/run.luau
-- Pure-logic unit tests. Run from the repo root:
--   tools/luau-runner/target/release/luau-runner tests/run.luau
-- These run in a plain Luau VM. They do NOT test Roblox engine behaviour.

local passed, failed = 0, 0
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("  ok   " .. name)
	else
		failed += 1
		print("  FAIL " .. name .. "\n       " .. tostring(err))
	end
end
local function eq(a, b, msg)
	if a ~= b then
		error((msg or "expected equal") .. (": got %s, expected %s"):format(tostring(a), tostring(b)), 2)
	end
end

local CharacterConfig = requireFile("src/shared/Config/CharacterConfig")
local LevelConfig = requireFile("src/shared/Config/LevelConfig")
local PuzzleConfig = requireFile("src/shared/Config/PuzzleConfig")
local GameConfig = requireFile("src/shared/Config/GameConfig")
local DialogueConfig = requireFile("src/shared/Config/DialogueConfig")
local AbilityConfig = requireFile("src/shared/Config/AbilityConfig")
local ConfigValidator = requireFile("src/shared/Logic/ConfigValidator")
local DataSchema = requireFile("src/shared/Logic/DataSchema")
local PuzzleLogic = requireFile("src/shared/Logic/PuzzleLogic")
local SwitchRules = requireFile("src/shared/Logic/SwitchRules")
local RateLimiter = requireFile("src/shared/Logic/RateLimiter")

print("Config")
test("canon config validates with no problems", function()
	local problems = ConfigValidator.Validate(CharacterConfig, LevelConfig, PuzzleConfig)
	eq(#problems, 0, table.concat(problems, "; "))
end)
test("chapter level counts are 4,2,2,3,2,2,3,2", function()
	local expected = { 4, 2, 2, 3, 2, 2, 3, 2 }
	for i, chapter in LevelConfig.Chapters do
		eq(chapter.LastLevel - chapter.FirstLevel + 1, expected[i], "chapter " .. i)
	end
end)
test("validator catches an extra character", function()
	local bad = { Characters = table.clone(CharacterConfig.Characters) }
	bad.Characters.Extra = { Id = "Extra", UnlockLevel = 2 }
	eq(#ConfigValidator.Validate(bad, LevelConfig, PuzzleConfig) > 0, true)
end)
test("ordered characters start with Aaron", function()
	eq(CharacterConfig.Ordered()[1].Id, "Aaron")
end)
test("only built levels are playable", function()
	eq(LevelConfig.IsPlayable(1), true)
	eq(LevelConfig.IsPlayable(2), true)
	eq(LevelConfig.IsPlayable(3), false)
	eq(LevelConfig.IsPlayable(21), false)
end)
test("ChapterForLevel maps level 10 to Abandoned City", function()
	eq(LevelConfig.ChapterForLevel(10).Name, "Abandoned City")
end)
test("switch limit is 3", function()
	eq(GameConfig.Switching.MaxSwitchesPerLevel, 3)
end)
test("every dialogue line has speaker and text", function()
	for id, seq in DialogueConfig.Sequences do
		eq(seq.Id, id)
		for _, line in seq.Lines do
			eq(type(line.Speaker), "string")
			eq(type(line.Text), "string")
		end
	end
end)

print("DataSchema")
local chars = CharacterConfig.Characters
test("default data has Aaron unlocked and level 1", function()
	local d = DataSchema.Default()
	eq(d.UnlockedCharacters.Aaron, true)
	eq(d.CurrentLevel, 1)
	eq(d.HasTimeCore, false)
end)
test("sanitize rejects garbage", function()
	local d = DataSchema.Sanitize("nonsense", chars, 20)
	eq(d.CurrentLevel, 1)
	d = DataSchema.Sanitize({ CurrentLevel = 0 / 0, UnlockedCharacters = { Hacker = true } }, chars, 20)
	eq(d.CurrentLevel, 1)
	eq(d.UnlockedCharacters.Hacker, nil)
end)
test("sanitize clamps level and keeps valid data", function()
	local d = DataSchema.Sanitize({
		CurrentLevel = 99,
		CompletedLevels = { ["1"] = true, ["25"] = true, x = true },
		UnlockedCharacters = { Aerin = true },
		ActiveCharacter = "Aerin",
		HasTimeCore = true,
		Started = true,
	}, chars, 20)
	eq(d.CurrentLevel, 20)
	eq(d.CompletedLevels["1"], true)
	eq(d.CompletedLevels["25"], nil)
	eq(d.CompletedLevels.x, nil)
	eq(d.UnlockedCharacters.Aaron, true, "Aaron always unlocked")
	eq(d.ActiveCharacter, "Aerin")
	eq(d.HasTimeCore, true)
end)
test("active character must be unlocked", function()
	local d = DataSchema.Sanitize({ ActiveCharacter = "Nyra" }, chars, 20)
	eq(d.ActiveCharacter, "Aaron")
end)
test("checkpoint from another level is dropped", function()
	local d = DataSchema.Sanitize(
		{ CurrentLevel = 2, Checkpoint = { LevelId = 1, CheckpointId = "cp" } },
		chars,
		20
	)
	eq(d.Checkpoint.LevelId, 2)
	eq(d.Checkpoint.CheckpointId, nil)
end)
test("settings are clamped and unknown keys dropped", function()
	local s =
		DataSchema.SanitizeSettings({ MusicVolume = 5, CameraZoom = -3, Evil = true, ReducedMotion = true })
	eq(s.MusicVolume, 1)
	eq(s.CameraZoom, 0.8)
	eq((s :: any).Evil, nil)
	eq(s.ReducedMotion, true)
end)
test("migrate v0 adds settings", function()
	local d = DataSchema.Sanitize({ CurrentLevel = 1 }, chars, 20)
	eq(d.SchemaVersion, 1)
	eq(d.Settings.SfxVolume, 0.8)
end)
test("public snapshot hides puzzle internals", function()
	local d = DataSchema.Default()
	d.SolvedPuzzles.X = true
	local p = DataSchema.ToPublic(d)
	eq(p.SolvedPuzzles, nil)
	eq(p.UnlockedCharacters[1], "Aaron")
end)

print("PuzzleLogic")
local solution = PuzzleConfig.Puzzles.L1_ChronariGate.Solution
test("correct sequence solves", function()
	local p, r = PuzzleLogic.SequenceStep(solution, 0, "Triangle")
	eq(r, "Progress")
	p, r = PuzzleLogic.SequenceStep(solution, p, "Circle")
	eq(r, "Progress")
	p, r = PuzzleLogic.SequenceStep(solution, p, "Square")
	eq(r, "Solved")
	eq(p, 3)
end)
test("wrong input resets", function()
	local p, r = PuzzleLogic.SequenceStep(solution, 1, "Square")
	eq(r, "Wrong")
	eq(p, 0)
end)
test("unknown input is ignored", function()
	local p, r = PuzzleLogic.SequenceStep(solution, 1, "Hexagon")
	eq(r, "Ignored")
	eq(p, 1)
end)
test("solved puzzle ignores more input", function()
	local _, r = PuzzleLogic.SequenceStep(solution, 3, "Triangle")
	eq(r, "Ignored")
end)

local seals = PuzzleConfig.Puzzles.L2_RootSeals
test("set puzzle solves in any order", function()
	local set, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, {}, "Stone5")
	eq(r, "Progress")
	set, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, set, "Stone2")
	eq(r, "Progress")
	set, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, set, "Stone4")
	eq(r, "Solved")
	eq(set.Stone2 and set.Stone4 and set.Stone5, true)
end)
test("set puzzle decoy clears the set", function()
	local set = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, {}, "Stone2")
	local cleared, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, set, "Stone3")
	eq(r, "Wrong")
	eq(next(cleared), nil)
	eq(set.Stone2, true, "input table must not be modified")
end)
test("set puzzle ignores repeats, unknown inputs and solved state", function()
	local set = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, {}, "Stone2")
	local _, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, set, "Stone2")
	eq(r, "Ignored")
	_, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, set, "Rock")
	eq(r, "Ignored")
	local done = { Stone2 = true, Stone4 = true, Stone5 = true }
	_, r = PuzzleLogic.SetStep(seals.Solution, seals.Inputs, done, "Stone1")
	eq(r, "Ignored")
end)
test("validator catches a set solution outside its inputs", function()
	local bad = { Puzzles = table.clone(PuzzleConfig.Puzzles) }
	bad.Puzzles.Bad = { Id = "Bad", Kind = "Set", LevelId = 2, Solution = { "X" }, Inputs = { "Y" } }
	eq(#ConfigValidator.Validate(CharacterConfig, LevelConfig, bad) > 0, true)
end)
test("validator catches overlapping built levels", function()
	local levels = {}
	for i, def in LevelConfig.Levels do
		levels[i] = table.clone(def)
	end
	levels[2].CameraBounds = table.clone(levels[1].CameraBounds)
	local bad = { Chapters = LevelConfig.Chapters, Levels = levels }
	eq(#ConfigValidator.Validate(CharacterConfig, bad, PuzzleConfig) > 0, true)
end)
test("Aerin's ability is implemented and targeted", function()
	local nature = AbilityConfig.Abilities.NatureManipulation
	eq(nature.Owner, "Aerin")
	eq(nature.Implemented, true)
	eq(type(nature.Range), "number")
end)
test("debug unlock flag exists (Studio only)", function()
	eq(type(GameConfig.Debug.UnlockAllCharactersInStudio), "boolean")
end)

print("SwitchRules")
local function ctx(over)
	local c = {
		Target = "Aerin",
		Current = "Aaron",
		Unlocked = { Aaron = true, Aerin = true },
		KnownCharacters = chars,
		SwitchesUsed = 0,
		MaxSwitches = 3,
		AtCheckpoint = true,
	}
	for k, v in over or {} do
		c[k] = v
	end
	return c
end
test("valid switch is allowed", function()
	eq(SwitchRules.CanSwitch(ctx()), true)
end)
test("locked character is refused", function()
	local ok, why = SwitchRules.CanSwitch(ctx({ Target = "Nyra" }))
	eq(ok, false)
	eq(why, "Locked")
end)
test("switch away from checkpoint is refused", function()
	local _, why = SwitchRules.CanSwitch(ctx({ AtCheckpoint = false }))
	eq(why, "NotAtCheckpoint")
end)
test("fourth switch is refused", function()
	local _, why = SwitchRules.CanSwitch(ctx({ SwitchesUsed = 3 }))
	eq(why, "LimitReached")
end)
test("unknown character is refused", function()
	local _, why = SwitchRules.CanSwitch(ctx({ Target = "Keeper" }))
	eq(why, "UnknownCharacter")
end)

print("RateLimiter")
test("burst then refill", function()
	local now = 0
	local rl = RateLimiter.new(2, 3, function()
		return now
	end)
	eq(rl:Allow("p"), true)
	eq(rl:Allow("p"), true)
	eq(rl:Allow("p"), true)
	eq(rl:Allow("p"), false)
	now = 0.5
	eq(rl:Allow("p"), true)
	eq(rl:Allow("p"), false)
	eq(rl:Allow("other"), true)
end)

print(("\n%d passed, %d failed"):format(passed, failed))
if failed > 0 then
	error("tests failed")
end
