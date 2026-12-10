--[[
	NOXXHUB - Ikon & Fitur (Tema Ungu)
	Cara pakai:
	1. Roblox Studio > StarterPlayer > StarterPlayerScripts
	2. Insert Object > LocalScript, tempel kode ini, lalu Play

	Kontrol:
	- Klik ikon ungu melayang untuk buka/tutup menu (ikon bisa diseret)
	- RightShift juga untuk buka/tutup
	- Seret bagian atas jendela untuk memindahkan
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

------------------------------------------------------------------
-- TEMA UNGU
------------------------------------------------------------------
local Theme = {
	Background   = Color3.fromRGB(16, 11, 26),
	Sidebar      = Color3.fromRGB(22, 15, 36),
	Element      = Color3.fromRGB(32, 22, 52),
	ElementHover = Color3.fromRGB(45, 30, 72),
	IconBox      = Color3.fromRGB(58, 34, 98),
	Border       = Color3.fromRGB(60, 40, 95),
	Text         = Color3.fromRGB(240, 232, 255),
	SubText      = Color3.fromRGB(165, 145, 200),
	Accent1      = Color3.fromRGB(200, 110, 255),
	Accent2      = Color3.fromRGB(115, 45, 230),
	Off          = Color3.fromRGB(55, 40, 80),
	Font         = Enum.Font.GothamBold,
	FontMedium   = Enum.Font.GothamMedium,
	FontRegular  = Enum.Font.Gotham,
}

------------------------------------------------------------------
-- LOGO (foto "N" ungu di atas hitam)
-- Kalau gambarnya sudah kamu upload ke Roblox (Create > Decals),
-- isi ID-nya di sini, contoh: "rbxassetid://1234567890".
-- Kalau dikosongkan, logo digambar ulang dengan huruf N ungu di kotak hitam.
------------------------------------------------------------------
local LOGO_IMAGE = ""
local LOGO_PURPLE = Color3.fromRGB(113, 18, 212)
local LOGO_BLACK = Color3.fromRGB(0, 0, 0)

------------------------------------------------------------------
-- HELPER
------------------------------------------------------------------
local function create(className, props, children)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function tween(obj, time, goal, style, direction)
	local t = TweenService:Create(
		obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out),
		goal
	)
	t:Play()
	return t
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) })
end

local function stroke(color, thickness)
	return create("UIStroke", {
		Color = color or Theme.Border,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function accentGradient(rotation)
	return create("UIGradient", {
		Color = ColorSequence.new(Theme.Accent1, Theme.Accent2),
		Rotation = rotation or 0,
	})
end

-- Isi logo ke dalam sebuah frame/tombol
local function fillLogo(parent, textSize)
	parent.BackgroundColor3 = LOGO_BLACK
	if LOGO_IMAGE ~= "" then
		create("ImageLabel", {
			Image = LOGO_IMAGE,
			ScaleType = Enum.ScaleType.Crop,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Parent = parent,
		}, { corner(parent:FindFirstChildOfClass("UICorner") and parent:FindFirstChildOfClass("UICorner").CornerRadius.Offset or 8) })
	else
		create("TextLabel", {
			Text = "N",
			Font = Enum.Font.GothamBlack,
			TextSize = textSize,
			TextColor3 = LOGO_PURPLE,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Parent = parent,
		})
	end
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

-- Kotak ikon ungu di sebelah kiri setiap elemen
local function iconBox(parent, icon)
	local box = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.IconBox,
		Parent = parent,
	}, { corner(7) })
	create("TextLabel", {
		Text = icon,
		TextSize = 15,
		Font = Theme.Font,
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = box,
	})
	return box
end

------------------------------------------------------------------
-- SCREEN GUI
------------------------------------------------------------------
local old = playerGui:FindFirstChild("NexusUI") or playerGui:FindFirstChild("NOXXHUB")
if old then
	old:Destroy()
end

local screenGui = create("ScreenGui", {
	Name = "NOXXHUB",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = playerGui,
})

------------------------------------------------------------------
-- JENDELA UTAMA
------------------------------------------------------------------
local WINDOW_SIZE = Vector2.new(540, 340)
local SIDEBAR_W = 150

local main = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WINDOW_SIZE.X, WINDOW_SIZE.Y),
	BackgroundColor3 = Theme.Background,
	ClipsDescendants = true,
	Parent = screenGui,
}, { corner(12) })

local mainScale = create("UIScale", { Scale = 1, Parent = main })

local glowStroke = create("UIStroke", {
	Thickness = 2,
	Color = Color3.new(1, 1, 1),
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Parent = main,
})
local strokeGradient = create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Accent1),
		ColorSequenceKeypoint.new(0.5, Theme.Accent2),
		ColorSequenceKeypoint.new(1, Theme.Accent1),
	}),
	Parent = glowStroke,
})

------------------------------------------------------------------
-- SIDEBAR
------------------------------------------------------------------
local sidebar = create("Frame", {
	Size = UDim2.new(0, SIDEBAR_W, 1, 0),
	BackgroundColor3 = Theme.Sidebar,
	BorderSizePixel = 0,
	Parent = main,
}, { corner(12) })

create("Frame", {
	Size = UDim2.new(0, 12, 1, 0),
	Position = UDim2.new(1, -12, 0, 0),
	BackgroundColor3 = Theme.Sidebar,
	BorderSizePixel = 0,
	Parent = sidebar,
})
create("Frame", {
	Size = UDim2.new(0, 1, 1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	BackgroundColor3 = Theme.Border,
	BorderSizePixel = 0,
	Parent = sidebar,
})

-- Logo ikon + nama
local logoIcon = create("Frame", {
	Position = UDim2.fromOffset(14, 16),
	Size = UDim2.fromOffset(32, 32),
	ClipsDescendants = true,
	Parent = sidebar,
}, { corner(9), stroke(LOGO_PURPLE, 1) })
fillLogo(logoIcon, 20)
create("TextLabel", {
	Text = "NOXXHUB",
	Font = Theme.Font,
	TextSize = 17,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(54, 15),
	Size = UDim2.new(1, -60, 0, 20),
	Parent = sidebar,
}, { accentGradient(0) })
create("TextLabel", {
	Text = "v1.0  •  Auto Buy",
	Font = Theme.FontRegular,
	TextSize = 10,
	TextColor3 = Theme.SubText,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(54, 34),
	Size = UDim2.new(1, -60, 0, 14),
	Parent = sidebar,
})

local tabList = create("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 70),
	Size = UDim2.new(1, -20, 1, -80),
	Parent = sidebar,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})

------------------------------------------------------------------
-- HEADER
------------------------------------------------------------------
local header = create("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(SIDEBAR_W, 0),
	Size = UDim2.new(1, -SIDEBAR_W, 0, 50),
	Parent = main,
})

local pageTitle = create("TextLabel", {
	Text = "",
	Font = Theme.Font,
	TextSize = 18,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 0),
	Size = UDim2.new(1, -110, 1, 0),
	Parent = header,
})

local function windowButton(text, offsetX, hoverColor)
	local b = create("TextButton", {
		Text = text,
		Font = Theme.Font,
		TextSize = 14,
		TextColor3 = Theme.SubText,
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Element,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, offsetX, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		Parent = header,
	}, { corner(14) })
	b.MouseEnter:Connect(function()
		tween(b, 0.2, { BackgroundColor3 = hoverColor, TextColor3 = Color3.new(1, 1, 1) })
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.2, { BackgroundColor3 = Theme.Element, TextColor3 = Theme.SubText })
	end)
	return b
end

local closeBtn = windowButton("X", -14, Color3.fromRGB(220, 60, 120))
local minBtn = windowButton("-", -48, Theme.Accent2)

local content = create("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(SIDEBAR_W, 50),
	Size = UDim2.new(1, -SIDEBAR_W, 1, -50),
	Parent = main,
})

-- Drag jendela
do
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if isPointer(input) then
			dragging, dragStart, startPos = true, input.Position, main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

------------------------------------------------------------------
-- NOTIFIKASI
------------------------------------------------------------------
local notificationsEnabled = true
local notifCount = 0

local notifHolder = create("Frame", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -20, 1, -20),
	Size = UDim2.fromOffset(270, 400),
	BackgroundTransparency = 1,
	Parent = screenGui,
}, {
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

local function notify(icon, title, text, duration)
	if not notificationsEnabled then return end
	duration = duration or 3
	notifCount += 1

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 62),
		LayoutOrder = notifCount,
		Parent = notifHolder,
	})
	local card = create("Frame", {
		BackgroundColor3 = Theme.Background,
		Position = UDim2.new(1, 30, 0, 0),
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		Parent = wrap,
	}, { corner(10), stroke(Theme.Border) })

	iconBox(card, icon).Position = UDim2.new(0, 12, 0.5, 0)

	create("TextLabel", {
		Text = title,
		Font = Theme.Font,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(50, 10),
		Size = UDim2.new(1, -60, 0, 18),
		Parent = card,
	})
	create("TextLabel", {
		Text = text,
		Font = Theme.FontRegular,
		TextSize = 12,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(50, 29),
		Size = UDim2.new(1, -60, 0, 28),
		Parent = card,
	})
	local progress = create("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		Parent = card,
	}, { accentGradient(0) })

	tween(card, 0.4, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Back)
	tween(progress, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

	task.delay(duration, function()
		local out = tween(card, 0.3, { Position = UDim2.new(1, 30, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		out.Completed:Wait()
		wrap:Destroy()
	end)
end

------------------------------------------------------------------
-- TAB
------------------------------------------------------------------
local tabs = {}
local currentTab

local function selectTab(tab)
	if currentTab == tab then return end
	for _, t in ipairs(tabs) do
		local active = (t == tab)
		t.page.Visible = active
		tween(t.button, 0.25, { BackgroundTransparency = active and 0 or 1 })
		tween(t.label, 0.25, { TextColor3 = active and Theme.Text or Theme.SubText })
		tween(t.indicator, 0.25, { Size = UDim2.fromOffset(3, active and 18 or 0) })
	end
	pageTitle.Text = tab.icon .. "  " .. tab.name
	tab.page.Position = UDim2.fromOffset(0, 14)
	tween(tab.page, 0.35, { Position = UDim2.fromOffset(0, 0) })
	currentTab = tab
end

local function createTab(name, icon)
	local button = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = #tabs + 1,
		Parent = tabList,
	}, { corner(8) })

	local indicator = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = button,
	}, { corner(2), accentGradient(90) })

	create("TextLabel", {
		Text = icon,
		TextSize = 15,
		Font = Theme.Font,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(0, 22, 1, 0),
		Parent = button,
	})

	local label = create("TextLabel", {
		Text = name,
		Font = Theme.FontMedium,
		TextSize = 13,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Parent = button,
	})

	local page = create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Accent1,
		Visible = false,
		Parent = content,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 16),
		}),
	})

	local tab = { name = name, icon = icon, button = button, label = label, indicator = indicator, page = page, order = 0 }

	button.MouseEnter:Connect(function()
		if currentTab ~= tab then tween(label, 0.2, { TextColor3 = Theme.Text }) end
	end)
	button.MouseLeave:Connect(function()
		if currentTab ~= tab then tween(label, 0.2, { TextColor3 = Theme.SubText }) end
	end)
	button.MouseButton1Click:Connect(function()
		selectTab(tab)
	end)

	table.insert(tabs, tab)
	if not currentTab then selectTab(tab) end
	return tab
end

local function nextOrder(tab)
	tab.order += 1
	return tab.order
end

------------------------------------------------------------------
-- KOMPONEN (semua dengan ikon)
------------------------------------------------------------------
local function addSection(tab, text)
	create("TextLabel", {
		Text = string.upper(text),
		Font = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.Accent1,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = nextOrder(tab),
		Parent = tab.page,
	})
end

local function elementLabel(parent, text, desc)
	create("TextLabel", {
		Text = text,
		Font = Theme.FontMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(46, desc and 6 or 0),
		Size = UDim2.new(1, -110, 0, desc and 20 or 44),
		Parent = parent,
	})
	if desc then
		create("TextLabel", {
			Text = desc,
			Font = Theme.FontRegular,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(46, 24),
			Size = UDim2.new(1, -110, 0, 14),
			Parent = parent,
		})
	end
end

local function addButton(tab, icon, text, desc, callback)
	local btn = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Element,
		Size = UDim2.new(1, 0, 0, 44),
		ClipsDescendants = true,
		LayoutOrder = nextOrder(tab),
		Parent = tab.page,
	}, { corner(8), stroke() })

	iconBox(btn, icon)
	elementLabel(btn, text, desc)

	local arrow = create("TextLabel", {
		Text = ">",
		Font = Theme.Font,
		TextSize = 16,
		TextColor3 = Theme.Accent1,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		Parent = btn,
	})

	btn.MouseEnter:Connect(function()
		tween(btn, 0.2, { BackgroundColor3 = Theme.ElementHover })
		tween(arrow, 0.2, { Position = UDim2.new(1, -10, 0.5, 0) })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, 0.2, { BackgroundColor3 = Theme.Element })
		tween(arrow, 0.2, { Position = UDim2.new(1, -14, 0.5, 0) })
	end)

	btn.MouseButton1Click:Connect(function()
		local rel = UserInputService:GetMouseLocation() - btn.AbsolutePosition
		local ripple = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(rel.X, rel.Y),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Theme.Accent1,
			BackgroundTransparency = 0.6,
			Parent = btn,
		}, { corner(999) })
		local size = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.2
		tween(ripple, 0.5, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 })
		task.delay(0.5, function() ripple:Destroy() end)
		if callback then task.spawn(callback) end
	end)
end

local function addToggle(tab, icon, text, desc, default, callback)
	local state = default and true or false

	local holder = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Element,
		Size = UDim2.new(1, 0, 0, 44),
		LayoutOrder = nextOrder(tab),
		Parent = tab.page,
	}, { corner(8), stroke() })

	iconBox(holder, icon)
	elementLabel(holder, text, desc)

	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = Theme.Off,
		Parent = holder,
	}, { corner(11) })
	local trackGradient = accentGradient(0)
	trackGradient.Parent = track

	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = track,
	}, { corner(8) })

	local function render(time)
		trackGradient.Enabled = state
		track.BackgroundColor3 = state and Color3.new(1, 1, 1) or Theme.Off
		tween(knob, time, {
			Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		}, Enum.EasingStyle.Back)
	end
	render(0)

	holder.MouseEnter:Connect(function() tween(holder, 0.2, { BackgroundColor3 = Theme.ElementHover }) end)
	holder.MouseLeave:Connect(function() tween(holder, 0.2, { BackgroundColor3 = Theme.Element }) end)
	holder.MouseButton1Click:Connect(function()
		state = not state
		render(0.3)
		if callback then task.spawn(callback, state) end
	end)

	if callback and state then task.spawn(callback, state) end

	return function(v)
		if state == v then return end
		state = v
		render(0.3)
	end
end

local function addSlider(tab, icon, text, min, max, default, callback)
	local value = math.clamp(default, min, max)

	local holder = create("Frame", {
		BackgroundColor3 = Theme.Element,
		Size = UDim2.new(1, 0, 0, 62),
		LayoutOrder = nextOrder(tab),
		Parent = tab.page,
	}, { corner(8), stroke() })

	iconBox(holder, icon).Position = UDim2.new(0, 8, 0, 22)

	create("TextLabel", {
		Text = text,
		Font = Theme.FontMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(46, 10),
		Size = UDim2.new(1, -120, 0, 20),
		Parent = holder,
	})

	local valueLabel = create("TextLabel", {
		Text = tostring(value),
		Font = Theme.Font,
		TextSize = 13,
		TextColor3 = Theme.Accent1,
		TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 10),
		Size = UDim2.fromOffset(60, 20),
		Parent = holder,
	})

	local track = create("Frame", {
		Position = UDim2.new(0, 46, 0, 42),
		Size = UDim2.new(1, -60, 0, 6),
		BackgroundColor3 = Theme.Off,
		Parent = holder,
	}, { corner(3) })

	local ratio = (value - min) / (max - min)
	local fill = create("Frame", {
		Size = UDim2.fromScale(ratio, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = track,
	}, { corner(3), accentGradient(0) })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(ratio, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 2,
		Parent = track,
	}, { corner(7), stroke(Theme.Accent1, 2) })
	local hitbox = create("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, -6, 0.5, -12),
		Size = UDim2.new(1, 12, 0, 24),
		ZIndex = 3,
		Parent = track,
	})

	local dragging = false
	local function update(x)
		local r = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local newValue = math.floor(min + (max - min) * r + 0.5)
		if newValue == value then return end
		value = newValue
		r = (value - min) / (max - min)
		tween(fill, 0.1, { Size = UDim2.fromScale(r, 1) })
		tween(knob, 0.1, { Position = UDim2.new(r, 0, 0.5, 0) })
		valueLabel.Text = tostring(value)
		if callback then task.spawn(callback, value) end
	end

	hitbox.InputBegan:Connect(function(input)
		if isPointer(input) then
			dragging = true
			tween(knob, 0.15, { Size = UDim2.fromOffset(18, 18) })
			update(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then update(input.Position.X) end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragging and isPointer(input) then
			dragging = false
			tween(knob, 0.15, { Size = UDim2.fromOffset(14, 14) })
		end
	end)
end

------------------------------------------------------------------
-- PANEL INFO (FPS / Ping / Jam) di kanan atas
------------------------------------------------------------------
local statPanel = create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -20, 0, 60),
	Size = UDim2.fromOffset(130, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Parent = screenGui,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})

local function statChip(icon, order)
	local chip = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.1,
		LayoutOrder = order,
		Visible = false,
		Parent = statPanel,
	}, { corner(8), stroke(Theme.Accent2) })
	create("TextLabel", {
		Text = icon,
		TextSize = 14,
		Font = Theme.Font,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(0, 22, 1, 0),
		Parent = chip,
	})
	local text = create("TextLabel", {
		Text = "--",
		Font = Theme.Font,
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Parent = chip,
	})
	return chip, text
end

local fpsChip, fpsText = statChip("📊", 1)
local pingChip, pingText = statChip("📶", 2)
local clockChip, clockText = statChip("🕒", 3)

local function getPing()
	local ok, value = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and value then return math.floor(value + 0.5) end
	local ok2, p = pcall(function() return player:GetNetworkPing() end)
	if ok2 and p then return math.floor(p * 1000 + 0.5) end
	return 0
end

------------------------------------------------------------------
-- LOOP ANIMASI & UPDATE
------------------------------------------------------------------
local borderAnimated = true
do
	local frames, elapsed = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		if borderAnimated then
			strokeGradient.Rotation = (strokeGradient.Rotation + dt * 70) % 360
		end

		frames += 1
		elapsed += dt
		if elapsed >= 0.5 then
			if fpsChip.Visible then
				fpsText.Text = "FPS: " .. math.floor(frames / elapsed + 0.5)
			end
			if pingChip.Visible then
				pingText.Text = "Ping: " .. getPing() .. " ms"
			end
			if clockChip.Visible then
				clockText.Text = os.date("%H:%M:%S")
			end
			frames, elapsed = 0, 0
		end
	end)
end

------------------------------------------------------------------
-- FULLBRIGHT
------------------------------------------------------------------
local savedLighting
local function setFullbright(on)
	if on then
		savedLighting = {
			Brightness = Lighting.Brightness,
			ClockTime = Lighting.ClockTime,
			FogEnd = Lighting.FogEnd,
			GlobalShadows = Lighting.GlobalShadows,
			Ambient = Lighting.Ambient,
		}
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(178, 178, 178)
	elseif savedLighting then
		for k, v in pairs(savedLighting) do
			Lighting[k] = v
		end
		savedLighting = nil
	end
end

------------------------------------------------------------------
-- IKON MELAYANG + BUKA/TUTUP
------------------------------------------------------------------
local isOpen = true
local minimized = false

local floatIcon = create("TextButton", {
	Text = "",
	AutoButtonColor = false,
	Position = UDim2.fromOffset(20, 80),
	Size = UDim2.fromOffset(56, 56),
	ClipsDescendants = true,
	Parent = screenGui,
}, { corner(14) })
fillLogo(floatIcon, 34)

-- border ungu berputar di ikon
local floatStroke = create("UIStroke", {
	Thickness = 2,
	Color = Color3.new(1, 1, 1),
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Parent = floatIcon,
})
local floatStrokeGradient = create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Accent1),
		ColorSequenceKeypoint.new(0.5, LOGO_PURPLE),
		ColorSequenceKeypoint.new(1, Theme.Accent1),
	}),
	Parent = floatStroke,
})
RunService.RenderStepped:Connect(function(dt)
	floatStrokeGradient.Rotation = (floatStrokeGradient.Rotation + dt * 90) % 360
end)

local iconScale = create("UIScale", { Scale = 1, Parent = floatIcon })

local function setOpen(open)
	isOpen = open
	if open then
		main.Visible = true
		mainScale.Scale = 0.8
		tween(mainScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	else
		local t = tween(mainScale, 0.25, { Scale = 0.8 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		t.Completed:Connect(function()
			if not isOpen then main.Visible = false end
		end)
	end
	-- ikon "denyut" saat ditekan
	iconScale.Scale = 0.85
	tween(iconScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- ikon bisa diseret; klik singkat = buka/tutup
do
	local dragging, dragStart, startPos, moved
	floatIcon.InputBegan:Connect(function(input)
		if isPointer(input) then
			dragging, moved = true, false
			dragStart, startPos = input.Position, floatIcon.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved then setOpen(not isOpen) end
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			if d.Magnitude > 6 then moved = true end
			if moved then
				floatIcon.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end
	end)
end

closeBtn.MouseButton1Click:Connect(function()
	setOpen(false)
	notify("💜", "Menu disembunyikan", "Klik ikon ungu atau tekan RightShift.", 3)
end)

minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	tween(main, 0.35, { Size = UDim2.fromOffset(WINDOW_SIZE.X, minimized and 50 or WINDOW_SIZE.Y) })
	minBtn.Text = minimized and "+" or "-"
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not isOpen)
	end
end)

------------------------------------------------------------------
-- ISI MENU & FITUR
------------------------------------------------------------------
local tabInfo = createTab("Info Layar", "📊")
local tabBuy = createTab("Auto Buy", "🍀")
local tabWorld = createTab("Dunia", "🌍")
local tabSetting = createTab("Pengaturan", "⚙️")

-- Info Layar
addSection(tabInfo, "Statistik")
addToggle(tabInfo, "📊", "Tampilkan FPS", "Frame per detik", false, function(on)
	fpsChip.Visible = on
end)
addToggle(tabInfo, "📶", "Tampilkan Ping", "Latensi ke server", false, function(on)
	pingChip.Visible = on
end)
addToggle(tabInfo, "🕒", "Tampilkan Jam", "Waktu perangkat kamu", false, function(on)
	clockChip.Visible = on
end)

-- Dunia
addSection(tabWorld, "Kamera & Cahaya")
addToggle(tabWorld, "☀️", "Fullbright", "Map selalu terang", false, function(on)
	setFullbright(on)
	notify("☀️", "Fullbright", on and "Aktif" or "Nonaktif", 2)
end)
addSlider(tabWorld, "🎥", "Field of View", 50, 120, 70, function(v)
	local cam = workspace.CurrentCamera
	if cam then cam.FieldOfView = v end
end)
addButton(tabWorld, "🔄", "Reset Kamera", "FOV kembali ke 70", function()
	local cam = workspace.CurrentCamera
	if cam then cam.FieldOfView = 70 end
	notify("🎥", "Kamera", "Field of View dikembalikan ke 70.", 2.5)
end)

-- Auto Buy
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local buyRemote

local function getBuyRemote()
	if buyRemote then return buyRemote end
	local ok, rf = pcall(function()
		return ReplicatedStorage:WaitForChild("Packages", 5)
			:WaitForChild("Net", 5)
			:WaitForChild("RF_BuyPotion", 5)
	end)
	if ok and rf then buyRemote = rf end
	return buyRemote
end

local maxBuy = 10
local buyDelay = 0.5
local stopAllBuys = {}

addSection(tabBuy, "Pengaturan Beli")
addSlider(tabBuy, "🔢", "Jumlah Beli (per potion)", 1, 50, maxBuy, function(v)
	maxBuy = v
end)
addSlider(tabBuy, "⏱️", "Jeda (x0.1 detik)", 1, 30, buyDelay * 10, function(v)
	buyDelay = v / 10
end)
addButton(tabBuy, "⛔", "Matikan Semua Auto Buy", "Hentikan semua pembelian", function()
	for _, stop in ipairs(stopAllBuys) do stop() end
	notify("⛔", "Auto Buy", "Semua auto buy dimatikan.", 2.5)
end)

addSection(tabBuy, "Auto Buy Potion")

local function addAutoBuy(luck, potionName)
	local on = false
	local runId = 0
	local setToggle

	setToggle = addToggle(tabBuy, "🍀", luck .. " Luck", potionName .. " • otomatis", false, function(state)
		on = state
		if not on then
			notify("🍀", "Auto Buy OFF", "Berhenti beli " .. potionName, 2)
			return
		end

		local rf = getBuyRemote()
		if not rf then
			notify("⚠️", "Gagal", "RF_BuyPotion tidak ditemukan di game ini.", 3)
			on = false
			setToggle(false)
			return
		end

		runId += 1
		local myRun = runId
		local target = maxBuy
		local count = 0
		notify("🍀", "Auto Buy ON", "Mulai beli " .. potionName .. " (max " .. target .. "x)", 2)

		while on and myRun == runId and count < target do
			local ok = pcall(function()
				rf:InvokeServer(potionName)
			end)
			if not ok then
				notify("⚠️", "Gagal", "Gagal beli " .. potionName, 2.5)
				break
			end
			count += 1
			notify("🛒", "Berhasil beli", potionName .. ": " .. count .. " / " .. target, 1.5)
			task.wait(buyDelay)
		end

		if on and myRun == runId then
			if count >= target then
				notify("✅", "Selesai!", "Sudah beli " .. count .. "x " .. potionName, 3)
			end
			on = false
			setToggle(false)
		end
	end)

	table.insert(stopAllBuys, function()
		if on then
			on = false
			setToggle(false)
		end
	end)
end

-- Daftar potion (nama tampilan, nama item di game)
local potions = {
	{ "50", "Clover50Xmas" },
	{ "45", "Clover45" },
	{ "40", "Clover40" },
	{ "35", "Clover35" },
	{ "30", "Clover30" },
	{ "25", "Clover25" },
	{ "20", "Clover20" },
	{ "15", "Clover15" },
	{ "12", "Clover12" },
	{ "10", "Clover10" },
	{ "8", "Clover8" },
	{ "6", "Clover6" },
	{ "4", "Clover4" },
	{ "2", "Clover2" },
}

for _, p in ipairs(potions) do
	addAutoBuy(p[1], p[2])
end

-- Pengaturan
addSection(tabSetting, "Tampilan")
addToggle(tabSetting, "✨", "Border Neon Berputar", "Animasi tepi jendela", true, function(on)
	borderAnimated = on
end)
addToggle(tabSetting, "🔔", "Notifikasi", "Pop-up di kanan bawah", true, function(on)
	notificationsEnabled = on
end)
addButton(tabSetting, "🔔", "Tes Notifikasi", "Coba pop-up ungu", function()
	notify("💜", "Notifikasi", "Tombol berhasil diklik!", 3)
end)

------------------------------------------------------------------
-- INTRO
------------------------------------------------------------------
setOpen(true)
task.delay(0.5, function()
	notify("💜", "NOXXHUB", "Halo " .. player.DisplayName .. ", menu siap!", 3.5)
end)
