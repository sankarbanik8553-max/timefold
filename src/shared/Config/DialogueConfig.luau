--!strict
-- DialogueConfig.luau
-- Short story beats. Keep lines concise (master prompt, section 10).
-- Canon reminder: do NOT reveal Aaron's Chronari ancestry in Chapter 1.

export type Line = { Speaker: string, Text: string, Style: string? }
export type Sequence = { Id: string, Lines: { Line } }

local S: { [string]: Sequence } = {
	L1_Intro = {
		Id = "L1_Intro",
		Lines = {
			{ Speaker = "Aaron", Text = "That light again... It's coming from deeper in the forest." },
			{ Speaker = "Aaron", Text = "These stones aren't natural. Someone built here, a long time ago." },
		},
	},
	L1_CoreFound = {
		Id = "L1_CoreFound",
		Lines = {
			{
				Speaker = "Inscription",
				Text = "WHAT WAS, IS. WHAT IS, WAS. THE CORE REMEMBERS BOTH.",
				Style = "Inscription",
			},
			{ Speaker = "Aaron", Text = "It's warm. Like it's been waiting for someone." },
			{ Speaker = "Aaron", Text = "The whole forest just... flickered." },
		},
	},
	L1_BridgeSeen = {
		Id = "L1_BridgeSeen",
		Lines = {
			{ Speaker = "Aaron", Text = "The bridge is gone. But for a second I saw it standing." },
		},
	},
	L1_GateInscription = {
		Id = "L1_GateInscription",
		Lines = {
			{
				Speaker = "Inscription",
				Text = "ONLY THOSE WHO SEE WHAT WAS MAY PASS.",
				Style = "Inscription",
			},
			{ Speaker = "Aaron", Text = "Three runes. There has to be an order to them." },
		},
	},
	L1_GateWrong = {
		Id = "L1_GateWrong",
		Lines = {
			{ Speaker = "Aaron", Text = "The runes went dark. Wrong order." },
		},
	},
	L1_GateOpen = {
		Id = "L1_GateOpen",
		Lines = {
			{ Speaker = "Aaron", Text = "It opened. The Core knew the way." },
		},
	},
	L1_Memory = {
		Id = "L1_Memory",
		Lines = {
			{
				Speaker = "Memory Fragment",
				Text = '"Calibration nineteen. The forest grid holds. The Engine is ready for the next stage."',
				Style = "Memory",
			},
		},
	},
	L1_Outro = {
		Id = "L1_Outro",
		Lines = {
			{ Speaker = "???", Text = "Another Core has woken. Interesting.", Style = "Whisper" },
			{ Speaker = "Aaron", Text = "...Hello? Is someone there?" },
		},
	},
}

return {
	Sequences = S,
	SpeakerColors = {
		Aaron = { 64, 232, 255 },
		Inscription = { 230, 210, 150 },
		["Memory Fragment"] = { 170, 200, 255 },
		["???"] = { 200, 120, 255 },
	},
}
