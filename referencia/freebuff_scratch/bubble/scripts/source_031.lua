ão normal =====
local function showCard()
	if not card.Visible then
		card.Visible = true
		cardScale.Scale = 0.8
	end
	TweenService:Create(cardScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function hideCard()
	if not card.Visible then return end
	TweenService:Create(cardScale, TweenInfo.new(0.1), { Scale = 0.85 }):Play()
	task.delay(0.1, function()
		if selectedId == nil then
			card.Visible = false
		end
	end)
end

-- ===== Cart