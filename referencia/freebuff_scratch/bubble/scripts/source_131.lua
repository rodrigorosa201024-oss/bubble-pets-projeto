ónus de raridade nos pets.

local function streakTier(count)
	return math.min(math.floor(count / BlowConfig.STREAK_STEP), BlowConfig.MAX_TIER)
end

local function publishStreak(player)
	local s = streaks[player]
	if not s then return end

	-- pr