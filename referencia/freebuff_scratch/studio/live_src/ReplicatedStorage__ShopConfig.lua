-- Coin-priced permanent upgrades for the bubble-blowing game.
-- Costs are intentionally reachable for an economy that awards only a few coins per blow.
local ShopConfig = {}

ShopConfig.Upgrades = {
	Luck = {
		name = "Bubble Luck",
		icon = "🍀",
		description = "+0.1% chance to find a pet per level.",
		maxLevel = 3,
		costs = { 100, 300, 1000 },
	},
	PerfectZone = {
		name = "Wider Target",
		icon = "🎯",
		description = "Makes the Perfect zone a bit wider.",
		maxLevel = 5,
		costs = { 100, 300, 1000, 2500, 5000 },
	},
	CoinBoost = {
		name = "Coin Boost",
		icon = "🪙",
		description = "+10% coins from bubble rewards per level.",
		maxLevel = 5,
		costs = { 100, 300, 1000, 2500, 5000 },
	},
	StreakPatience = {
		name = "Streak Patience",
		icon = "⏱️",
		description = "+2 seconds before your streak resets per level.",
		maxLevel = 5,
		costs = { 100, 300, 1000, 2500, 5000 },
	},
}

-- Configure IDs after creating the Developer Products and Game Passes for this experience.
-- Keep IDs as 0 until real assets exist; the client will show these offers as unavailable.
ShopConfig.Robux = {
	Products = {
		SmallPack = { name = "Small Pack", coins = 2500, productId = 0 },
		MediumPack = { name = "Medium Pack", coins = 7000, productId = 0 },
		LargePack = { name = "Large Pack", coins = 18000, productId = 0 },
	},
	Gamepasses = {
		VIP = { name = "VIP", gamePassId = 0 },
		MoreSpace = { name = "More Space", gamePassId = 0 },
	},
}

return ShopConfig