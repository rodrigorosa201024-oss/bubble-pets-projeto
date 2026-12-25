úmero de sopros
local badge = UIStyle.panel(streakCard, {
	top = C.Sun, bottom = C.Orange, radius = 26, border = 3,
	position = UDim2.fromOffset(7, 7), size = UDim2.fromOffset(52, 52),
})
UIStyle.gloss(badge)
local badgeLabel = UIStyle.label(badge, { Size = UDim2.fromScale(1, 1), TextSize = 24, Text = "0", ZIndex = 3 })

local title = UIStyle.label(streakCard, {
	Position = UDim2.fromOffset(68, 6), Size = UDim2.new(1, -76, 0, 22),
	TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
})

local barTrack = Instance.new("Frame")
barTrack.Position = UDim2.fromOffset(68, 32)
barTrack.Size = UDim2.new(1, -78, 0, 16)
barTrack.BackgroundColor3 = C.Deep
barTrack.BackgroundTransparency = 0.45
barTrack.BorderSizePixel = 0
barTrack.Parent = streakCard
UIStyle.corner(barTrack, UDim.new(0.5, 0))

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = WHITE
fill.BorderSizePixel = 0
fill.Parent = barTrack
UIStyle.corner(fill, UDim.new(0.5, 0))
UIStyle.gradient(fill, UIStyle.lighten(C.Sun, 0.3), C.Sun, 90)

local barText = UIStyle.label(barTrack, { Size = UDim2.fromScale(1, 1), TextSize = 12, Text = "", ZIndex = 3 })

-- tempo que falta antes de o streak acabar
local timerTrack = Instance.new("Frame")
timerTrack.Position = UDim2.fromOffset(68, 53)
timerTrack.Size = UDim2.new(1, -78, 0, 5)
timerTrack.BackgroundColor3 = C.Deep
timerTrack.BackgroundTransparency = 0.5
timerTrack.BorderSizePixel = 0
timerTrack.Parent = streakCard
UIStyle.corner(timerTrack, UDim.new(0.5, 0))

local timerFill = Instance.new("Frame")
timerFill.Size = UDim2.fromScale(1, 1)
timerFill.BackgroundColor3 = C.Mint
timerFill.BorderSizePixel = 0
timerFill.Parent = timerTrack
UIStyle.corner(timerFill, UDim.new(0.5, 0))

-- aviso grande de n