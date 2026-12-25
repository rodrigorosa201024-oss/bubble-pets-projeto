émio nunca se perde: a qualidade mexe no streak e nas moedas
	local prize = {
		petName = session.petName,
		rarityName = session.rarityName,
		tier = 0,
		coins = session.coins,
	}

	if quality == "miss" then
		-- largou fora da zona (ou demasiado depressa): o streak reinicia
		resetStreak(player)
	else
		local s = bumpStreak(player, os.clock())
		prize.tier = s.tier
		if quality == "perfect" then
			prize.coins = session.coins * BlowConfig.PERFECT_COIN_MULT
		end
	end

	grantReward(player, prize)
	return { quality = quality }
end

releaseFunction.OnServerInvoke = function(player, elapsed)
	return resolveRelease(player, elapsed)
end

-- sess