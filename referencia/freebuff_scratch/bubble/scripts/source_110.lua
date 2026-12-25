ão tem melhorias acelera mais)
--   zoneBonus  = largura extra da zona verde (0 = sem melhorias)
function BlowConfig.difficulty(streak, upgrades)
	upgrades = upgrades or {}
	local speedScale = upgrades.speedScale or 1
	local zoneBonus = upgrades.zoneBonus or 0

	local fives = math.floor(streak / BlowConfig.STREAK_STEP)
	local tens = math.floor(streak / 10)

	local speed = math.min(
		(BlowConfig.BASE_SPEED + fives * BlowConfig.SPEED_STEP_5 + tens * BlowConfig.SPEED_STEP_10) * speedScale,
		BlowConfig.MAX_SPEED
	)
	local zoneHalf = math.max(
		BlowConfig.BASE_ZONE_HALF + zoneBonus - fives * BlowConfig.ZONE_SHRINK_PER_5,
		BlowConfig.MIN_ZONE_HALF
	)
	return speed, zoneHalf
end

-- Chance extra (+0.2% por cada 10 de streak) para TODAS as raridades acima de
-- Common. A chance de Common desce proporcionalmente (o total soma sempre 100%).
function BlowConfig.rarityBonus(streak)
	if streak < BlowConfig.RARITY_BONUS_STREAK then
		return 0
	end
	local tens = math.floor(streak / BlowConfig.RARITY_BONUS_STREAK)
	return math.min(tens * BlowConfig.RARITY_BONUS_PER_10, BlowConfig.RARITY_BONUS_MAX)
end

return BlowConfig