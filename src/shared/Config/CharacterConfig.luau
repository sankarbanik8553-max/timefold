--!strict
-- CharacterConfig.luau
-- The four canon playable characters. Do not add characters here without
-- approval (master prompt, constraint 7-8).
--
-- Colours are plain {r, g, b} arrays (0-255) so this file stays free of Roblox
-- types and can be unit tested. Use Color3.fromRGB(table.unpack(c)) at runtime.

export type CharacterDef = {
	Id: string,
	DisplayName: string,
	Title: string,
	Role: string,
	Abilities: { string },
	UnlockLevel: number, -- level in which the character is recruited (1 = from the start)
	Order: number,
	Appearance: {
		Skin: { number },
		Hair: { number },
		Jacket: { number },
		Trousers: { number },
		Accent: { number }, -- scarf / signature item
		CoreGlow: { number },
	},
	-- Personality notes for dialogue writers.
	Voice: string,
}

local Characters: { [string]: CharacterDef } = {
	Aaron = {
		Id = "Aaron",
		DisplayName = "Aaron",
		Title = "The Time Explorer",
		Role = "Main Protagonist",
		Abilities = { "TimeShift", "EchoSight" },
		UnlockLevel = 1,
		Order = 1,
		Appearance = {
			Skin = { 234, 192, 160 },
			Hair = { 28, 24, 30 },
			Jacket = { 22, 120, 128 }, -- teal explorer jacket
			Trousers = { 44, 52, 66 },
			Accent = { 196, 32, 38 }, -- red scarf
			CoreGlow = { 64, 232, 255 }, -- Time Core cyan
		},
		Voice = "Curious, determined, observant. Short sentences, asks questions.",
	},
	Aerin = {
		Id = "Aerin",
		DisplayName = "Aerin",
		Title = "The Nature Keeper",
		Role = "Nature Support",
		Abilities = { "NatureManipulation" },
		UnlockLevel = 3,
		Order = 2,
		Appearance = {
			Skin = { 226, 178, 140 },
			Hair = { 120, 74, 40 },
			Jacket = { 46, 124, 58 },
			Trousers = { 70, 58, 40 },
			Accent = { 150, 214, 90 },
			CoreGlow = { 64, 232, 255 },
		},
		Voice = "Calm and grounded. Speaks about the forest as if it were alive.",
	},
	Kael = {
		Id = "Kael",
		DisplayName = "Kael",
		Title = "The Time Walker",
		Role = "Time Specialist",
		Abilities = { "TemporalControl" },
		UnlockLevel = 6,
		Order = 3,
		Appearance = {
			Skin = { 214, 188, 170 },
			Hair = { 212, 216, 230 },
			Jacket = { 40, 34, 60 },
			Trousers = { 30, 28, 40 },
			Accent = { 150, 90, 230 },
			CoreGlow = { 64, 232, 255 },
		},
		Voice = "Experienced and guarded. Answers questions with fewer words than asked.",
	},
	Nyra = {
		Id = "Nyra",
		DisplayName = "Nyra",
		Title = "The Engineer",
		Role = "Tech Specialist",
		Abilities = { "TechManipulation" },
		UnlockLevel = 10,
		Order = 4,
		Appearance = {
			Skin = { 222, 170, 130 },
			Hair = { 110, 60, 36 },
			Jacket = { 214, 150, 40 },
			Trousers = { 60, 52, 44 },
			Accent = { 255, 196, 64 },
			CoreGlow = { 64, 232, 255 },
		},
		Voice = "Analytical, quick, technical. Thinks out loud about how things work.",
	},
}

local CharacterConfig = {
	Characters = Characters,
	DefaultCharacter = "Aaron",
	-- Aaron must be able to finish every mandatory level on his own.
	MandatoryCharacter = "Aaron",
}

function CharacterConfig.Get(id: string): CharacterDef?
	return Characters[id]
end

function CharacterConfig.Ordered(): { CharacterDef }
	local list = {}
	for _, def in Characters do
		table.insert(list, def)
	end
	table.sort(list, function(a, b)
		return a.Order < b.Order
	end)
	return list
end

return CharacterConfig
