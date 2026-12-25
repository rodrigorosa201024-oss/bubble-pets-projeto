último: o HUD atualiza com este
end

local function getStreak(player)
	local s = streaks[player]
	if not s then
		s = { count = 0, tier = 0, last = 0 }
		streaks[player] = s
	end
	return s
end

local function resetStreak(player)
	local s = getStreak(player)
	s.count = 0
	s.tier = 0
	publishStreak(player)
end

local function bumpStreak(player, now)
	local s = getStreak(player)
	if s.count > 0 and now - s.last > BlowConfig.IDLE_TIMEOUT then
		s.count = 0
	end
	s.count += 1
	s.last = now
	s.tier = streakTier(s.count)
	publishStreak(player)
	return s
end

task.spawn(function()
	while true do
		task.wait(1)
		local now = os.clock()
		for player, s in pairs(streaks) do
			if s.count > 0 and now - s.last > BlowConfig.IDLE_TIMEOUT then
				s.count = 0
				s.tier = 0
				publishStreak(player)
			end
		end
	end
end)

-- ===== Bolhinhas douradas =====

local function grantCoinBubbles(player, tier)
	local count = BlowConfig.COIN_BUBBLES_BY_TIER[tier] or BlowConfig.COIN_BUBBLES_BY_TIER[#BlowConfig.COIN_BUBBLES_BY_TIER]
	local value = BlowConfig.COIN_VALUE_BY_TIER[tier] or BlowConfig.COIN_VALUE_BY_TIER[#BlowConfig.COIN_VALUE_BY_TIER]
	local now = os.clock()

	local pool = coinPools[player]
	if not pool or pool.left <= 0 or now > pool.expires then
		pool = { left = 0, coins = 0, expires = 0 }
		coinPools[player] = pool
	end
	pool.left += count
	pool.coins += count * value
	pool.expires = now + BlowConfig.COIN_POOL_LIFETIME

	coinBubblesEvent:FireClient(player, count, value)
end

-- cada bolhinha apanhada paga uma parte da reserva; nunca paga mais do que foi dado
collectEvent.OnServerEvent:Connect(function(player)
	local pool = coinPools[player]
	if not pool or pool.left <= 0 then return end
	if os.clock() > pool.expires then
		coinPools[player] = nil
		return
	end

	local amount
	if pool.left == 1 then
		amount = pool.coins
	else
		amount = math.floor(pool.coins / pool.left)
	end
	pool.left -= 1
	pool.coins -= amount

	if amount > 0 then
		PlayerData.addCoins(player, amount)
	end
end)

-- ===== Sopro (segurar para encher, largar para rebentar) =====

local sessions = {} -- [player] = { startedAt, speed, zoneCenter, zoneHalf, petName, rarityName, coins }
local lastBlow = {} -- [player] = os.clock() do fim da 