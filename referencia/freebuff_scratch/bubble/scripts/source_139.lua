ó moedas
	local visual = rarityName or "Common"

	local speed, zoneHalf = BlowConfig.difficulty(s.count)
	local zoneCenter = rng:NextNumber(BlowConfig.ZONE_CENTER_MIN, BlowConfig.ZONE_CENTER_MAX)

	sessions[player] = {
		startedAt = now,
		speed = speed,
		zoneCenter = zoneCenter,
		zoneHalf = zoneHalf,
		petName = petName,
		rarityName = rarityName,
		coins = BlowConfig.BASE_COINS,
	}

	-- mostra a bolha aos jogadores que est