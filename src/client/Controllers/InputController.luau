--!strict
-- InputController.luau
-- Platform-aware input. Keyboard and gamepad actions are bound with
-- ContextActionService; touch players get on-screen buttons from the HUD,
-- which call InputController.Trigger. Movement and jumping use Roblox's default
-- controls (keyboard, gamepad stick, mobile thumbstick + jump button).

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ControlsConfig = require(Shared.Config.ControlsConfig)
local HintConfig = require(Shared.Config.HintConfig)
local Signal = require(Shared.Util.Signal)

local ClientState = require(script.Parent.Parent.ClientState)

local InputController = {}
InputController.Action = Signal.new() -- (actionName, inputState: "Begin" | "End")

local ACTIONS = { "TimeShift", "EchoSight", "Run", "Menu" }

local function keyCodes(actionName: string): { Enum.KeyCode }
	local binding = (ControlsConfig.Bindings :: any)[actionName]
	return {
		(Enum.KeyCode :: any)[binding.Keyboard],
		(Enum.KeyCode :: any)[binding.Gamepad],
	}
end

local function deviceFor(inputType: Enum.UserInputType): string?
	if inputType == Enum.UserInputType.Touch then
		return "Touch"
	elseif inputType.Name:sub(1, 7) == "Gamepad" then
		return "Gamepad"
	elseif
		inputType == Enum.UserInputType.Keyboard
		or inputType == Enum.UserInputType.MouseButton1
		or inputType == Enum.UserInputType.MouseMovement
	then
		return "Keyboard"
	end
	return nil
end

local function setDevice(device: string?)
	if device and device ~= ClientState.Device then
		ClientState.Device = device
		ClientState.DeviceChanged:Fire(device)
	end
end

-- Used by on-screen touch buttons and UI.
function InputController.Trigger(actionName: string, state: string)
	InputController.Action:Fire(actionName, state)
end

-- Replace {Action} tokens with the control for the current device.
function InputController.FormatHint(hintId: string): string
	local text = (HintConfig.Hints :: any)[hintId] or hintId
	local labels = (ControlsConfig.Labels :: any)[ClientState.Device] or ControlsConfig.Labels.Keyboard
	return (text:gsub("{(%w+)}", function(token)
		return labels[token] or token
	end))
end

function InputController.Init()
	for _, name in ACTIONS do
		ContextActionService:BindAction("TF_" .. name, function(_, inputState)
			if inputState == Enum.UserInputState.Begin then
				InputController.Action:Fire(name, "Begin")
			elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
				InputController.Action:Fire(name, "End")
			end
			return Enum.ContextActionResult.Pass
		end, false, table.unpack(keyCodes(name)))
	end

	local initial = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		then "Touch"
		elseif UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then "Gamepad"
		else "Keyboard"
	setDevice(initial)
	UserInputService.LastInputTypeChanged:Connect(function(inputType)
		setDevice(deviceFor(inputType))
	end)
end

return InputController
