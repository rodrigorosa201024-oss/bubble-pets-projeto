ário)
local zone = Instance.new("Frame")
zone.Size = UDim2.fromScale(1, 1)
zone.BorderSizePixel = 0
zone.Parent = track
UIStyle.corner(zone, 14)
UIStyle.gradient(zone, UIStyle.lighten(C.Mint, 0.3), C.Mint)
UIStyle.stroke(zone, C.Foam, 2, 0.2)

-- centro da zona: "perfect"
local perfectZone = Instance.new("Frame")
perfectZone.AnchorPoint = Vector2.new(0.5, 0)
perfectZone.Position = UDim2.fromScale(0.5, 0)
perfectZone.Size = UDim2.fromScale(BlowConfig.PERFECT_RATIO, 1)
perfectZone.BorderSizePixel = 0
perfectZone.ZIndex = 2
perfectZone.Parent = zone
UIStyle.corner(perfectZone, 12)
UIStyle.gradient(perfectZone, UIStyle.lighten(C.Sun, 0.35), C.Sun)
UIStyle.stroke(perfectZone, C.Foam, 2, 0.25)

-- marcador que vai e volta
local marker = Instance.new("Frame")
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Position = UDim2.fromScale(0, 0.5)
marker.Size = UDim2.new(0, 9, 1, -8)
marker.BackgroundColor3 = C.Foam
marker.BorderSizePixel = 0
marker.ZIndex = 4
marker.Parent = track
UIStyle.corner(marker, UDim.new(1, 0))
UIStyle.stroke(marker, C.Ocean, 2)

-- aviso do resultado (PERFECT / GOOD / MISS)
local resultLabel = UIStyle.label(gui, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -200),
	Size = UDim2.fromOffset(400, 54),
	Font = Enum.Font.FredokaOne,
	TextSize = 44,
	Visible = false,
})

-- ===== streak da p