--!strict
-- ControlsConfig.luau
-- Control labels per device and the bindings used by InputController.
-- Key names are Enum.KeyCode member names so this file stays Roblox-free.
--
-- "TimeShift" is the primary ability slot: Time Shift for Aaron, Nature
-- Manipulation (Grow) for Aerin. Kael and Nyra will use the same slot.

return {
	Bindings = {
		Interact = { Keyboard = "E", Gamepad = "ButtonX" },
		TimeShift = { Keyboard = "Q", Gamepad = "ButtonL1" },
		EchoSight = { Keyboard = "F", Gamepad = "ButtonR1" },
		Run = { Keyboard = "LeftShift", Gamepad = "ButtonL3" },
		Menu = { Keyboard = "M", Gamepad = "ButtonStart" },
	},
	Labels = {
		Keyboard = {
			Move = "A / D",
			Jump = "Space",
			Run = "Shift",
			Interact = "E",
			TimeShift = "Q",
			EchoSight = "F",
			Menu = "M",
		},
		Gamepad = {
			Move = "Left stick",
			Jump = "A",
			Run = "L3",
			Interact = "X",
			TimeShift = "LB",
			Grow = "LB",
			EchoSight = "RB",
			Menu = "Start",
		},
		Touch = {
			Move = "The thumbstick",
			Jump = "The jump button",
			Run = "The RUN button",
			Interact = "Tap the prompt",
			TimeShift = "The SHIFT button",
			Grow = "The GROW button",
			EchoSight = "The ECHO button",
			Menu = "The menu button",
		},
	},
}
