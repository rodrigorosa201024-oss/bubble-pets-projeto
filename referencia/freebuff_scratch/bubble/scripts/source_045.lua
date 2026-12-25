ível (0 = ainda sem streak)
local TIER_COLORS = {
	Color3.fromRGB(200, 230, 255),
	C.Sun,
	C.Orange,
	C.Coral,
	C.Pink,
	C.Violet,
}

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "StreakHUD"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = playerGui

local streakCard = UIStyle.panel(gui, {
	top = UIStyle.lighten(C.Aqua, 0.2), bottom = C.Blue, radius = 33, border = 3,
	anchor = Vector2.new(0, 0.5), position = UDim2.new(0, 14, 0.33, 0), size = UDim2.fromOffset(232, 66),
})
streakCard.Visible = false
UIStyle.gloss(streakCard)

local cardScale = Instance.new("UIScale")
cardScale.Parent = streakCard

-- bolha com o n