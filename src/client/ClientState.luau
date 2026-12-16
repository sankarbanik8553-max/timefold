--!strict
-- ClientState.luau
-- What the client knows: the latest public profile from the server, local
-- settings, the active input device and whether the player is in a level.
-- Presentation only — nothing here is trusted by the server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Signal = require(Shared.Util.Signal)
local DataSchema = require(Shared.Logic.DataSchema)

local ClientState = {
	Profile = nil :: { [string]: any }?,
	Settings = DataSchema.DefaultSettings(),
	Device = "Keyboard", -- "Keyboard" | "Gamepad" | "Touch"
	InLevel = false,
	LevelId = 0,
	TimeState = "Present",
	EchoActive = false,
	InputLocked = false, -- true during level-complete screens and menus

	ProfileChanged = Signal.new(), -- (profile)
	SettingsChanged = Signal.new(), -- (settings)
	DeviceChanged = Signal.new(), -- (device)
	TimeStateChanged = Signal.new(), -- (state)
	EchoChanged = Signal.new(), -- (active, duration)
	LevelStarted = Signal.new(), -- (levelId)
	LevelEnded = Signal.new(), -- (levelId, summary)
	Landed = Signal.new(),
	Jumped = Signal.new(),
}

function ClientState.SetProfile(profile: { [string]: any })
	local first = ClientState.Profile == nil
	ClientState.Profile = profile
	-- Settings come from the save only once; after that the client is the
	-- source of local changes and sends them to the server itself.
	if first and type(profile.Settings) == "table" then
		ClientState.Settings = DataSchema.SanitizeSettings(profile.Settings)
		ClientState.SettingsChanged:Fire(ClientState.Settings)
	end
	ClientState.ProfileChanged:Fire(profile)
end

function ClientState.HasTimeCore(): boolean
	return ClientState.Profile ~= nil and ClientState.Profile.HasTimeCore == true
end

-- The character the player is currently playing ("Aaron" until told otherwise).
function ClientState.ActiveCharacter(): string
	local profile = ClientState.Profile
	return if profile and type(profile.ActiveCharacter) == "string" then profile.ActiveCharacter else "Aaron"
end

return ClientState
