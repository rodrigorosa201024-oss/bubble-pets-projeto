ão
	local s = getStreak(player)
	if s.count > 0 and now - s.last > BlowConfig.IDLE_TIMEOUT then
		s.count = 0
		s.tier = 0
		publishStreak(player)
	end

	-- sorteio ANTECIPADO (com o b