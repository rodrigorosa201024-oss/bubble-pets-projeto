ão tem melhorias acelera mais)
--   zoneBonus  = largura extra da zona verde (0 = sem melhorias)
function PrecisionConfig.difficulty(streak, upgrades)
	upgrades = upgrades or {}
	local speedScale = upgrades.speedScale or 1
	local zoneBonus = upgrades.zoneBonus or 0

	local fives = math.floor(streak / PrecisionConfig.STREAK_STEP)
	local tens = math.floor(streak / 10)

	local speed = math.min(
		(PrecisionConfig.BASE_SPEED + fives * PrecisionConfig.SPEED_STEP_5 + tens * PrecisionConfig.SPEED_STEP_10) * speedScale,
		PrecisionConfig.MAX_SPEED
	)
	local zoneHalf = math.max(
		PrecisionConfig.BASE_ZONE_HALF + zoneBonus - fives * PrecisionConfig.ZONE_SHRINK_PER_5,
		PrecisionConfig.MIN_ZONE_HALF
	)
	return speed, zoneHalf
end

-- Chance extra (+0.2% por cada 10 de streak) para TODAS as raridades acima de
-- Common. A chance de Common desce proporcionalmente (o total soma sempre 100%).
function PrecisionConfig.rarityBonus(streak)
	if streak < PrecisionConfig.RARITY_BONUS_STREAK then
		return 0
	end
	local tens = math.floor(streak / 10)
	return math.min(tens * PrecisionConfig.RARITY_BONUS_PER_10, PrecisionConfig.RARITY_BONUS_MAX)
end

return PrecisionConfigz