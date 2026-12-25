ógio do servidor
	local serverElapsed = os.clock() - session.startedAt
	if typeof(elapsed) ~= "number"
		or elapsed ~= elapsed
		or elapsed < 0
		or elapsed > serverElapsed + 0.35 then
		elapsed = serverElapsed
	end

	-- qualidade: onde estava o marcador no instante em que largou
	local quality
	if elapsed < BlowConfig.MIN_HOLD then
		quality = "miss" -- largou demasiado depressa
	else
		local pos = BlowConfig.markerPos(math.min(elapsed, BlowConfig.GROW_TIME), session.speed)
		local dist = math.abs(pos - session.zoneCenter)
		if dist <= session.zoneHalf * BlowConfig.PERFECT_RATIO then
			quality = "perfect"
		elseif dist <= session.zoneHalf then
			quality = "good"
		else
			quality = "miss"
		end
	end

	-- o pr