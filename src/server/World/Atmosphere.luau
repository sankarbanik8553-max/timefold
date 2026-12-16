--!strict
-- Atmosphere.luau
-- Per-chapter lighting presets applied to Lighting. Only the Ancient Forest
-- preset is tuned; other chapters fall back to their palette from LevelConfig.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelConfig = require(ReplicatedStorage:WaitForChild("Shared").Config.LevelConfig)

local Atmosphere = {}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function ensure(className: string, name: string): Instance
	local existing = Lighting:FindFirstChild(name)
	if existing then
		return existing
	end
	local inst = Instance.new(className :: any)
	inst.Name = name
	inst.Parent = Lighting
	return inst
end

function Atmosphere.Apply(chapterId: number)
	local chapter = LevelConfig.GetChapter(chapterId)
	if not chapter then
		return
	end
	local fog = rgb(chapter.Palette.Fog)

	Lighting.ClockTime = 16.4
	Lighting.Brightness = 2.2
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.4
	Lighting.Ambient = Color3.fromRGB(40, 48, 44)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 130, 115)
	Lighting.GlobalShadows = true

	local atmosphere = ensure("Atmosphere", "ChapterAtmosphere") :: Atmosphere
	atmosphere.Density = 0.36
	atmosphere.Offset = 0.15
	atmosphere.Color = fog
	atmosphere.Decay = fog:Lerp(Color3.new(0, 0, 0), 0.45)
	atmosphere.Glare = 0.2
	atmosphere.Haze = 1.6

	local grade = ensure("ColorCorrectionEffect", "ChapterGrade") :: ColorCorrectionEffect
	grade.Saturation = 0.08
	grade.Contrast = 0.08
	grade.TintColor = Color3.fromRGB(240, 255, 245)

	local bloom = ensure("BloomEffect", "ChapterBloom") :: BloomEffect
	bloom.Intensity = 0.6
	bloom.Size = 28
	bloom.Threshold = 1.4

	local rays = ensure("SunRaysEffect", "ChapterSunRays") :: SunRaysEffect
	rays.Intensity = 0.06
	rays.Spread = 0.7
end

return Atmosphere
