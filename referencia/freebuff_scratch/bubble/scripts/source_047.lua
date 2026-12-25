ível
local banner = UIStyle.label(gui, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.3),
	Size = UDim2.fromOffset(460, 76),
	Font = Enum.Font.FredokaOne,
	TextSize = 52,
	TextTransparency = 1,
	Visible = false,
})
local bannerStroke = banner:FindFirstChildOfClass("UIStroke")
bannerStroke.Thickness = 4
bannerStroke.Transparency = 1
local bannerScale = Instance.new("UIScale")
bannerScale.Parent = banner

local bannerToken = 0
local function showBanner(text, color)
	bannerToken += 1
	local token = bannerToken
	task.spawn(function()
		banner.Text = text
		banner.TextColor3 = color
		banner.Visible = true
		banner.TextTransparency = 0
		bannerStroke.Transparency = 0
		bannerScale.Scale = 0.4
		TweenService:Create(bannerScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.1 }):Play()
		task.wait(0.25)
		if token ~= bannerToken then return end
		TweenService:Create(bannerScale, TweenInfo.new(0.15), { Scale = 1 }):Play()
		task.wait(1)
		if token ~= bannerToken then return end
		TweenService:Create(banner, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		TweenService:Create(bannerStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
		task.wait(0.4)
		if token == bannerToken then
			banner.Visible = false
		end
	end)
end

-- ===== Streak =====
local function refresh()
	local count = player:GetAttribute("Streak") or 0
	local tier = player:GetAttribute("StreakTier") or 0
	local goal = math.max(player:GetAttribute("StreakGoal") or 8, 1)

	if count <= 0 then
		streakCard.Visible = false
		return
	end

	streakCard.Visible = true
	local color = TIER_COLORS[tier + 1] or C.Sun
	UIStyle.recolor(badge, color)
	UIStyle.recolor(fill, color)
	fill.Size = UDim2.fromScale(math.clamp(count / goal, 0, 1), 1)
	badgeLabel.Text = tostring(count)

	if tier == 0 then
		title.Text = "Build your streak!"
		barText.Text = count .. " / " .. goal
	elseif count >= goal then
		title.Text = "