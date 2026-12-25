áximo a barra fica cheia)
	local goal = s.count
	if s.tier < BlowConfig.MAX_TIER then
		goal = (s.tier + 1) * BlowConfig.STREAK_STEP
	end

	player:SetAttribute("StreakWindow", BlowConfig.IDLE_TIMEOUT)
	player:SetAttribute("StreakGoal", goal)
	player:SetAttribute("StreakTier", s.tier)
	player:SetAttribute("StreakExpires", workspace:GetServerTimeNow() + BlowConfig.IDLE_TIMEOUT)
	player:SetAttribute("Streak", s.count) -- por 