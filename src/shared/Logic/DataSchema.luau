--!strict
-- DataSchema.luau
-- Pure functions for player save data: defaults, validation, migration and the
-- public snapshot sent to clients. No Roblox APIs, so it is unit tested.
--
-- Rule: anything loaded from a DataStore is untrusted until Sanitize() has run.

export type Settings = {
	MusicVolume: number,
	SfxVolume: number,
	CameraZoom: number,
	ReducedMotion: boolean,
	LargeText: boolean,
}

export type SaveData = {
	SchemaVersion: number,
	CurrentLevel: number,
	CompletedLevels: { [string]: boolean }, -- keys are level ids as strings
	UnlockedCharacters: { [string]: boolean },
	ActiveCharacter: string,
	HasTimeCore: boolean,
	Checkpoint: { LevelId: number, CheckpointId: string? },
	SolvedPuzzles: { [string]: boolean },
	Discoveries: { [string]: boolean },
	Settings: Settings,
	Started: boolean, -- has the player ever pressed New Game
}

local DataSchema = {}

DataSchema.SchemaVersion = 1

local SETTINGS_LIMITS = {
	MusicVolume = { 0, 1 },
	SfxVolume = { 0, 1 },
	CameraZoom = { 0.8, 1.3 },
}

function DataSchema.DefaultSettings(): Settings
	return {
		MusicVolume = 0.6,
		SfxVolume = 0.8,
		CameraZoom = 1,
		ReducedMotion = false,
		LargeText = false,
	}
end

function DataSchema.Default(): SaveData
	return {
		SchemaVersion = DataSchema.SchemaVersion,
		CurrentLevel = 1,
		CompletedLevels = {},
		UnlockedCharacters = { Aaron = true },
		ActiveCharacter = "Aaron",
		HasTimeCore = false,
		Checkpoint = { LevelId = 1, CheckpointId = nil },
		SolvedPuzzles = {},
		Discoveries = {},
		Settings = DataSchema.DefaultSettings(),
		Started = false,
	}
end

local function isFiniteNumber(v: any): boolean
	return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local function clampNumber(v: any, lo: number, hi: number, fallback: number): number
	if not isFiniteNumber(v) then
		return fallback
	end
	return math.clamp(v, lo, hi)
end

local function boolMap(v: any, isValidKey: (string) -> boolean): { [string]: boolean }
	local out = {}
	if type(v) ~= "table" then
		return out
	end
	for key, value in v do
		if type(key) == "string" and value == true and #key <= 64 and isValidKey(key) then
			out[key] = true
		end
	end
	return out
end

-- Settings from a client or a save. Unknown keys are dropped, numbers clamped.
function DataSchema.SanitizeSettings(raw: any, base: Settings?): Settings
	local result = base and table.clone(base) or DataSchema.DefaultSettings()
	if type(raw) ~= "table" then
		return result
	end
	for key, limits in SETTINGS_LIMITS do
		if raw[key] ~= nil then
			(result :: any)[key] = clampNumber(raw[key], limits[1], limits[2], (result :: any)[key])
		end
	end
	if type(raw.ReducedMotion) == "boolean" then
		result.ReducedMotion = raw.ReducedMotion
	end
	if type(raw.LargeText) == "boolean" then
		result.LargeText = raw.LargeText
	end
	return result
end

-- Upgrade older schema versions. Add a step per version bump.
function DataSchema.Migrate(raw: { [string]: any }): { [string]: any }
	local version = if isFiniteNumber(raw.SchemaVersion) then raw.SchemaVersion else 0
	if version < 1 then
		-- v0 (pre-release) had no Settings table.
		raw.Settings = raw.Settings or DataSchema.DefaultSettings()
		version = 1
	end
	raw.SchemaVersion = version
	return raw
end

-- `validCharacters` and `levelCount` come from config so this stays pure.
function DataSchema.Sanitize(raw: any, validCharacters: { [string]: any }, levelCount: number): SaveData
	local data = DataSchema.Default()
	if type(raw) ~= "table" then
		return data
	end
	raw = DataSchema.Migrate(table.clone(raw))

	local function validLevelKey(key: string): boolean
		local n = tonumber(key)
		return n ~= nil and n % 1 == 0 and n >= 1 and n <= levelCount
	end
	local function validCharacter(key: string): boolean
		return validCharacters[key] ~= nil
	end
	local function anyKey(_key: string): boolean
		return true
	end

	data.CurrentLevel = math.floor(clampNumber(raw.CurrentLevel, 1, levelCount, 1))
	data.CompletedLevels = boolMap(raw.CompletedLevels, validLevelKey)
	data.UnlockedCharacters = boolMap(raw.UnlockedCharacters, validCharacter)
	data.UnlockedCharacters.Aaron = true -- Aaron is always available
	if type(raw.ActiveCharacter) == "string" and data.UnlockedCharacters[raw.ActiveCharacter] then
		data.ActiveCharacter = raw.ActiveCharacter
	end
	data.HasTimeCore = raw.HasTimeCore == true
	data.SolvedPuzzles = boolMap(raw.SolvedPuzzles, anyKey)
	data.Discoveries = boolMap(raw.Discoveries, anyKey)
	data.Settings = DataSchema.SanitizeSettings(raw.Settings)
	data.Started = raw.Started == true

	if type(raw.Checkpoint) == "table" then
		local levelId = math.floor(clampNumber(raw.Checkpoint.LevelId, 1, levelCount, data.CurrentLevel))
		local cpId = raw.Checkpoint.CheckpointId
		data.Checkpoint = {
			LevelId = levelId,
			CheckpointId = if type(cpId) == "string" and #cpId <= 64 then cpId else nil,
		}
	end
	-- A checkpoint from another level is meaningless; restart the current level.
	if data.Checkpoint.LevelId ~= data.CurrentLevel then
		data.Checkpoint = { LevelId = data.CurrentLevel, CheckpointId = nil }
	end
	return data
end

-- What a client is allowed to see about its own save.
function DataSchema.ToPublic(data: SaveData): { [string]: any }
	local completed = {}
	for key in data.CompletedLevels do
		table.insert(completed, tonumber(key))
	end
	table.sort(completed)
	local unlocked = {}
	for key in data.UnlockedCharacters do
		table.insert(unlocked, key)
	end
	table.sort(unlocked)
	local discoveries = 0
	for _ in data.Discoveries do
		discoveries += 1
	end
	return {
		CurrentLevel = data.CurrentLevel,
		CompletedLevels = completed,
		UnlockedCharacters = unlocked,
		ActiveCharacter = data.ActiveCharacter,
		HasTimeCore = data.HasTimeCore,
		DiscoveryCount = discoveries,
		Settings = table.clone(data.Settings),
		CanContinue = data.Started,
	}
end

return DataSchema
