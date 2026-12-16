--!strict
-- HintConfig.luau
-- Tutorial hints. {Action} tokens are replaced on the client with the control
-- for the player's current input device (see Config/ControlsConfig).

return {
	Hints = {
		Move = "{Move} to move. Hold {Run} to run.",
		Jump = "{Jump} to jump. You can steer in the air.",
		Interact = "Walk up to glowing objects and press {Interact}.",
		TimeShift = "Press {TimeShift} to shift between Present and Past.",
		EchoSight = "Press {EchoSight} to use Echo Sight and see traces of the past.",
		Gate = "The gate only exists in the Past. Echo Sight may reveal the rune order.",
		Checkpoint = "Checkpoint reached.",
		Platforms = "Some platforms exist in only one time. Stand on a stone pillar, then {TimeShift} before you jump.",
		Seals = "Use {EchoSight} in the Present to see which stones were touched.",
		Grow = "As Aerin, stand near a glowing bud and press {Grow} to wake it.",
	} :: { [string]: string },
}
