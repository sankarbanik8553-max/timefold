--!strict
-- Theme.luau
-- Visual language for all TIMEFOLD UI plus small constructors so screens stay
-- consistent: deep navy panels, gold titles, Time Core cyan accents.
-- Minimum touch target 48px; text scales with the Large Text setting.

local Theme = {}

Theme.Colors = {
	Panel = Color3.fromRGB(12, 22, 44),
	PanelLight = Color3.fromRGB(22, 38, 70),
	Stroke = Color3.fromRGB(64, 120, 170),
	Gold = Color3.fromRGB(236, 196, 110),
	Cyan = Color3.fromRGB(64, 232, 255),
	Text = Color3.fromRGB(232, 240, 250),
	Muted = Color3.fromRGB(150, 170, 195),
	Past = Color3.fromRGB(255, 200, 140),
	Nature = Color3.fromRGB(150, 214, 90),
	Danger = Color3.fromRGB(255, 130, 110),
	Locked = Color3.fromRGB(90, 100, 120),
}

Theme.Fonts = {
	Title = Enum.Font.Bodoni,
	Heading = Enum.Font.GothamBold,
	Body = Enum.Font.Gotham,
}

Theme.TextScale = 1

local function corner(parent: GuiObject, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: GuiObject, color: Color3, thickness: number, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

function Theme.Panel(parent: Instance, name: string, size: UDim2, position: UDim2, anchor: Vector2?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = position
	f.AnchorPoint = anchor or Vector2.zero
	f.BackgroundColor3 = Theme.Colors.Panel
	f.BackgroundTransparency = 0.12
	f.BorderSizePixel = 0
	corner(f, 14)
	stroke(f, Theme.Colors.Stroke, 1.5, 0.3)
	f.Parent = parent
	return f
end

function Theme.Label(
	parent: Instance,
	name: string,
	text: string,
	size: number,
	props: { [string]: any }?
): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Theme.Colors.Text
	l.Font = Theme.Fonts.Body
	l.TextSize = math.floor(size * Theme.TextScale)
	l.TextWrapped = true
	l.Size = UDim2.new(1, 0, 0, size + 8)
	l:SetAttribute("BaseTextSize", size)
	for key, value in props or {} do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

function Theme.Button(
	parent: Instance,
	name: string,
	text: string,
	onClick: () -> (),
	props: { [string]: any }?
): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.Size = UDim2.new(1, 0, 0, 52)
	b.BackgroundColor3 = Theme.Colors.PanelLight
	b.AutoButtonColor = true
	b.TextColor3 = Theme.Colors.Text
	b.Font = Theme.Fonts.Heading
	b.TextSize = math.floor(20 * Theme.TextScale)
	b:SetAttribute("BaseTextSize", 20)
	b.BorderSizePixel = 0
	corner(b, 10)
	stroke(b, Theme.Colors.Cyan, 1.2, 0.55)
	for key, value in props or {} do
		(b :: any)[key] = value
	end
	b.Activated:Connect(onClick)
	b.Parent = parent
	return b
end

function Theme.List(parent: Instance, padding: number, horizontal: boolean?): UIListLayout
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, padding)
	l.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = parent
	return l
end

function Theme.Padding(parent: Instance, px: number)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, px)
	p.PaddingBottom = UDim.new(0, px)
	p.PaddingLeft = UDim.new(0, px)
	p.PaddingRight = UDim.new(0, px)
	p.Parent = parent
end

function Theme.Corner(parent: GuiObject, radius: number)
	corner(parent, radius)
end

function Theme.Stroke(parent: GuiObject, color: Color3, thickness: number, transparency: number?)
	stroke(parent, color, thickness, transparency)
end

-- Re-apply text sizes after the Large Text setting changes.
function Theme.ApplyTextScale(root: Instance, scale: number)
	Theme.TextScale = scale
	for _, d in root:GetDescendants() do
		local base = d:GetAttribute("BaseTextSize")
		if type(base) == "number" and (d:IsA("TextLabel") or d:IsA("TextButton")) then
			d.TextSize = math.floor(base * scale)
		end
	end
end

return Theme
