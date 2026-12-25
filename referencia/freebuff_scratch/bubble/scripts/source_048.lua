🔥 Streak x" .. tier
		barText.Text = count .. " / " .. goal
	end

	-- pequeno pulso a cada sopro
	cardScale.Scale = 1.08
	TweenService:Create(cardScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local lastTier = 0
player:GetAttributeChangedSignal("StreakTier"):Connect(function()
	local tier = player:GetAttribute("StreakTier") or 0
	if tier > lastTier and tier > 0 then
		local text = (tier == 1) and "STREAK!" or ("STREAK x" .. tier .. "!")
		showBanner(text, TIER_COLORS[tier + 1] or C.Sun)
	end
	lastTier = tier
end)
player:GetAttributeChangedSignal("Streak"):Connect(refresh)
refresh()

-- ===== "+N moedas" =====
local gain = 0
local flushScheduled = false

local function showGainPopup(amount)
	local label = UIStyle.label(gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.62),
		Size = UDim2.fromOffset(220, 44),
		TextSize = 30,
		TextColor3 = C.Sun,
		Text = "+" .. amount .. " 