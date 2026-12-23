-- LocalScript: put in StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local ACCENT = Color3.fromRGB(71, 150, 200)
local BG, BOX, LINE = Color3.fromRGB(20, 20, 20), Color3.fromRGB(24, 24, 24), Color3.fromRGB(45, 45, 45)
local DEFAULT = { Vector2.new(0, 0), Vector2.new(0.5, 0.45), Vector2.new(1, 1) }
local TYPES = { "Smooth", "Linear", "Step" }

local points, typeIndex, enabled, dragging = table.clone(DEFAULT), 1, false, nil

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end

local gui = make("ScreenGui", { Name = "SpeedCurve", ResetOnSpawn = false }, Players.LocalPlayer:WaitForChild("PlayerGui"))
local window = make("Frame", { Size = UDim2.fromOffset(524, 300), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = BG, BorderColor3 = ACCENT }, gui)
local view = workspace.CurrentCamera.ViewportSize
local scale = make("UIScale", { Scale = math.min(1, (view.X - 16) / 524, (view.Y - 16) / 300) }, window)

local function ui(class, parent, x, y, w, h, str)
	local o = make(class, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = BOX, BorderColor3 = LINE }, parent)
	if class ~= "Frame" then
		o.Text, o.Font, o.TextSize, o.TextColor3 = str, Enum.Font.RobotoMono, 14, Color3.new(1, 1, 1)
	end
	return o
end

local title = ui("TextButton", window, 0, 0, 524, 24, "My Game  |  Settings")
title.AutoButtonColor = false
local pages, tabs = {}, {}
for i, name in { "Main", "Interface" } do
	pages[i] = make("Frame", { Position = UDim2.fromOffset(8, 56), Size = UDim2.fromOffset(508, 236), BackgroundTransparency = 1, Visible = i == 1 }, window)
	tabs[i] = ui("TextButton", window, 8 + (i - 1) * 256, 28, 252, 22, name)
	tabs[i].TextColor3 = if i == 1 then ACCENT else Color3.new(1, 1, 1)
	tabs[i].Activated:Connect(function()
		for j, page in pages do
			page.Visible = j == i
			tabs[j].TextColor3 = if j == i then ACCENT else Color3.new(1, 1, 1)
		end
	end)
end
local panel = ui("Frame", pages[1], 0, 0, 250, 232)
make("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, panel)

local function text(class, str, y, h, props)
	local o = make(class, { Text = str, Position = UDim2.fromOffset(8, y), Size = UDim2.new(1, -16, 0, h), Font = Enum.Font.RobotoMono, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left }, panel)
	for k, v in props or {} do o[k] = v end
	return o
end

local button = { BackgroundTransparency = 0, BackgroundColor3 = BOX, BorderColor3 = LINE }
text("TextLabel", "Speed Curve", 6, 16)
local check = text("TextButton", "", 26, 16, button)
check.Size = UDim2.fromOffset(16, 16)
text("TextLabel", "Use Curve", 26, 16, { Position = UDim2.fromOffset(32, 26) })
text("TextLabel", "Speed / Distance", 46, 16)
local count = text("TextLabel", "", 46, 16, { TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(150, 150, 150) })
local graph = text("TextButton", "", 64, 92, button)
text("TextLabel", "Curve Type", 162, 16)
local typeButton = text("TextButton", "", 180, 20, button)
local reset = text("TextButton", "Reset Curve", 206, 20, button)
reset.TextXAlignment = Enum.TextXAlignment.Center

for i = 1, 3 do
	make("Frame", { Position = UDim2.fromScale(i / 4, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = LINE, BorderSizePixel = 0 }, graph)
end
local plot = make("Frame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1 }, graph)

-- x = distance (0..1), returns speed (0..1)
local function evaluate(x)
	x = math.clamp(x, 0, 1)
	local i = 1
	while i < #points - 1 and x > points[i + 1].X do i += 1 end
	local a, b = points[i], points[i + 1]
	local t = math.clamp((x - a.X) / math.max(b.X - a.X, 0.001), 0, 1)
	local kind = TYPES[typeIndex]
	if kind == "Step" then return if x >= b.X then b.Y else a.Y end
	if kind == "Linear" then return a.Y + (b.Y - a.Y) * t end
	local p0, p3 = points[i - 1] or a, points[i + 2] or b
	local t2, t3 = t * t, t * t * t
	local y = 0.5 * (2 * a.Y + (b.Y - p0.Y) * t + (2 * p0.Y - 5 * a.Y + 4 * b.Y - p3.Y) * t2 + (3 * a.Y - p0.Y - 3 * b.Y + p3.Y) * t3)
	return math.clamp(y, 0, 1)
end

local function draw()
	plot:ClearAllChildren()
	local size, last = plot.AbsoluteSize / scale.Scale, nil
	for s = 0, 60 do
		local p = Vector2.new(s / 60 * size.X, (1 - evaluate(s / 60)) * size.Y)
		if last then
			local d, m = p - last, (p + last) / 2
			make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(m.X, m.Y), Size = UDim2.fromOffset(d.Magnitude + 1, 2), Rotation = math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, plot)
		end
		last = p
	end
	for _, p in points do
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p.X, 1 - p.Y), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, plot)
	end
	count.Text = #points .. " pts"
	check.BackgroundColor3 = if enabled then ACCENT else BOX
	typeButton.Text = " " .. TYPES[typeIndex] .. "  +"
end

local function toPoint(pos)
	local r = (Vector2.new(pos.X, pos.Y) - plot.AbsolutePosition) / plot.AbsoluteSize
	return Vector2.new(math.clamp(r.X, 0, 1), math.clamp(1 - r.Y, 0, 1))
end

local function nearest(pos)
	for i, p in points do
		local screen = plot.AbsolutePosition + Vector2.new(p.X, 1 - p.Y) * plot.AbsoluteSize
		if (screen - Vector2.new(pos.X, pos.Y)).Magnitude < 12 then return i end
	end
	return nil
end

graph.InputBegan:Connect(function(input)
	local kind, i = input.UserInputType, nearest(input.Position)
	if kind == Enum.UserInputType.MouseButton2 then
		if i and i > 1 and i < #points then table.remove(points, i) end
	elseif kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
		if not i then
			local new = toPoint(input.Position)
			i = 2
			while i < #points and points[i].X < new.X do i += 1 end
			table.insert(points, i, new)
		end
		dragging = i
	end
	draw()
end)

UIS.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local p, i = toPoint(input.Position), dragging
	local x = if i == 1 then 0 elseif i == #points then 1 else math.clamp(p.X, points[i - 1].X, points[i + 1].X)
	points[i] = Vector2.new(x, p.Y)
	draw()
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = nil end
end)

check.Activated:Connect(function() enabled = not enabled draw() end)
typeButton.Activated:Connect(function() typeIndex = typeIndex % #TYPES + 1 draw() end)
reset.Activated:Connect(function() points = table.clone(DEFAULT) draw() end)
plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
draw()

-- Other LocalScripts: script.GetSpeed:Invoke(distance01) returns 0..1 (1 when the curve is off)
make("BindableFunction", { Name = "GetSpeed", OnInvoke = function(x) return if enabled then evaluate(x) else 1 end }, script)

-- Group boxes, toggles and sliders
local function group(page, x, name)
	local box = ui("Frame", page, x, 0, 250, 232)
	make("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, box)
	ui("TextLabel", box, 8, 6, 234, 18, name).BackgroundTransparency = 1
	return box
end

local function toggle(box, y, name, value, callback)
	local b = ui("TextButton", box, 8, y, 234, 22, "")
	local function show() b.Text = name .. (if value then ":  On" else ":  Off") b.TextColor3 = if value then ACCENT else Color3.new(1, 1, 1) end
	b.Activated:Connect(function() value = not value show() callback(value) end)
	show()
end

local function slider(box, y, name, min, max, value, callback)
	local bar = ui("TextButton", box, 8, y, 234, 22, "")
	local fill = make("Frame", { BackgroundColor3 = ACCENT, BackgroundTransparency = 0.5, BorderSizePixel = 0 }, bar)
	local label = make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.RobotoMono, TextSize = 14, TextColor3 = Color3.new(1, 1, 1) }, bar)
	local held = false
	local function set(v)
		fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
		label.Text = name .. ": " .. v
		callback(v)
	end
	local function move(input) set(math.round(min + (max - min) * math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))) end
	local function isPress(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch end
	bar.InputBegan:Connect(function(input) if isPress(input) then held = true move(input) end end)
	UIS.InputChanged:Connect(function(input)
		if held and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then move(input) end
	end)
	UIS.InputEnded:Connect(function(input) if isPress(input) then held = false end end)
	set(value)
end

local camera = workspace.CurrentCamera
local view1 = group(pages[1], 258, "View")
slider(view1, 30, "Field of view", 50, 110, 70, function(v) camera.FieldOfView = v end)
toggle(view1, 58, "Global shadows", game.Lighting.GlobalShadows, function(v) game.Lighting.GlobalShadows = v end)

local look = group(pages[2], 0, "Window")
slider(look, 30, "Transparency", 0, 60, 0, function(v) window.BackgroundTransparency = v / 100 end)

-- Drag by the title bar
local from, origin
title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		from, origin = input.Position, window.Position
		input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then from = nil end end)
	end
end)
UIS.InputChanged:Connect(function(input)
	if from and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - from
		window.Position = origin + UDim2.fromOffset(d.X, d.Y)
	end
end)

-- Open and close: Right Shift, or the Menu button on touch screens
local menu = ui("TextButton", gui, 12, 60, 60, 28, "Menu")
menu.Activated:Connect(function() window.Visible = not window.Visible end)
UIS.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.RightShift then window.Visible = not window.Visible end
end)
