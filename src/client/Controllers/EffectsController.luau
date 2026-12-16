--!strict
-- EffectsController.luau
-- Screen-level feedback: the Past / Present colour grade, the Echo Sight grade,
-- a short flash on Time Shift and fades between menu and level. Everything is
-- toned down or skipped with Reduced Motion. Colour is never the only cue: the
-- HUD also names the active state in text.

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local ClientState = require(script.Parent.Parent.ClientState)

local EffectsController = {}

local timeGrade: ColorCorrectionEffect
local echoGrade: ColorCorrectionEffect
local overlay: Frame? = nil

local PAST_GRADE =
	{ TintColor = Color3.fromRGB(255, 222, 186), Saturation = -0.12, Contrast = 0.06, Brightness = 0.02 }
local PRESENT_GRADE = { TintColor = Color3.new(1, 1, 1), Saturation = 0, Contrast = 0, Brightness = 0 }
local ECHO_ON = { TintColor = Color3.fromRGB(196, 214, 255), Saturation = -0.45, Brightness = -0.03 }
local ECHO_OFF = { TintColor = Color3.new(1, 1, 1), Saturation = 0, Brightness = 0 }

local function tween(inst: Instance, seconds: number, goal: { [string]: any })
	TweenService:Create(inst, TweenInfo.new(seconds, Enum.EasingStyle.Sine), goal):Play()
end

-- The UI controller hands over a full-screen frame used for flashes and fades.
function EffectsController.SetOverlay(frame: Frame)
	overlay = frame
end

function EffectsController.Flash(color: Color3, strength: number)
	if not overlay or ClientState.Settings.ReducedMotion then
		return
	end
	local o = overlay :: Frame
	o.BackgroundColor3 = color
	o.BackgroundTransparency = 1 - strength
	tween(o, 0.4, { BackgroundTransparency = 1 })
end

function EffectsController.Fade(toBlack: boolean, seconds: number)
	if not overlay then
		return
	end
	local o = overlay :: Frame
	o.BackgroundColor3 = Color3.new(0, 0, 0)
	tween(o, seconds, { BackgroundTransparency = if toBlack then 0 else 1 })
end

function EffectsController.Init()
	timeGrade = Instance.new("ColorCorrectionEffect")
	timeGrade.Name = "TF_TimeGrade"
	timeGrade.Parent = Lighting
	echoGrade = Instance.new("ColorCorrectionEffect")
	echoGrade.Name = "TF_EchoGrade"
	echoGrade.Parent = Lighting

	ClientState.TimeStateChanged:Connect(function(state)
		local goal = if state == "Past" then PAST_GRADE else PRESENT_GRADE
		tween(timeGrade, if ClientState.Settings.ReducedMotion then 0.1 else 0.5, goal)
		EffectsController.Flash(Color3.fromRGB(150, 245, 255), 0.45)
	end)
	ClientState.EchoChanged:Connect(function(active)
		tween(echoGrade, 0.35, if active then ECHO_ON else ECHO_OFF)
	end)
end

return EffectsController
