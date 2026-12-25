-- Secure server-side validation and purchase flow for permanent shop upgrades.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local MarketplaceService = game:GetService("MarketplaceService")

local PlayerData = require(ServerScriptService:WaitForChild("PlayerData"))
local ShopConfig = require(ReplicatedStorage:WaitForChild("ShopConfig"))

local purchaseEvent = ReplicatedStorage:FindFirstChild("BuyUpgrade")
if not purchaseEvent then
	purchaseEvent = Instance.new("RemoteEvent")
	purchaseEvent.Name = "BuyUpgrade"
	purchaseEvent.Parent = ReplicatedStorage
end

local resultEvent = ReplicatedStorage:FindFirstChild("UpgradePurchaseResult")
if not resultEvent then
	resultEvent = Instance.new("RemoteEvent")
	resultEvent.Name = "UpgradePurchaseResult"
	resultEvent.Parent = ReplicatedStorage
end

local lastPurchase = {}
local COOLDOWN = 0.3

purchaseEvent.OnServerEvent:Connect(function(player, upgradeId)
	if typeof(upgradeId) ~= "string" then return end
	local now = os.clock()
	if lastPurchase[player] and now - lastPurchase[player] < COOLDOWN then return end
	lastPurchase[player] = now

	local upgrade = ShopConfig.Upgrades[upgradeId]
	if not upgrade then
		resultEvent:FireClient(player, false, "Unknown upgrade")
		return
	end
	if not PlayerData.waitForProfile(player, 8) then
		resultEvent:FireClient(player, false, "data not ready", upgradeId)
		return
	end

	local level = PlayerData.getUpgradeLevel(player, upgradeId)
	if level >= upgrade.maxLevel then
		resultEvent:FireClient(player, false, "Already max level", upgradeId, level)
		return
	end

	local cost = upgrade.costs[level + 1]
	local ok, message, coins, newLevel = PlayerData.purchaseUpgrade(player, upgradeId, upgrade.maxLevel, cost)
	resultEvent:FireClient(player, ok, message, upgradeId, newLevel, coins)
end)

Players.PlayerRemoving:Connect(function(player)
	lastPurchase[player] = nil
end)

-- Developer Product grants must be handled on the server through ProcessReceipt.
local productById = {}
local passKeyById = {}
local robuxConfig = ShopConfig.Robux or {}

for _, offer in pairs(robuxConfig.Products or {}) do
	local productId = tonumber(offer.productId) or 0
	if productId > 0 then
		productById[productId] = offer
	end
end

for passKey, offer in pairs(robuxConfig.Gamepasses or {}) do
	local gamePassId = tonumber(offer.gamePassId) or 0
	if gamePassId > 0 then
		passKeyById[gamePassId] = passKey
	end
end

MarketplaceService.ProcessReceipt = function(receiptInfo)
	local offer = productById[receiptInfo.ProductId]
	if not offer then
		warn("[ShopServer] Unconfigured Developer Product receipt: " .. tostring(receiptInfo.ProductId))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player or not PlayerData.waitForProfile(player, 15) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	localgranted = PlayerData.grantProductCoins(player, tostring(receiptInfo.PurchaseId), tonumber(offer.coins) or 0)
	if granted then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

local passChecksStarted = {}
local function refreshPassOwnership(player)
	if passChecksStarted[player] then return end
	passChecksStarted[player] = true

	for passKey, offer in pairs(robuxConfig.Gamepasses or {}) do
		local gamePassId = tonumber(offer.gamePassId) or 0
		local attributeName = passKey .. "Owned"
		if player:GetAttribute(attributeName) == nil then
			player:SetAttribute(attributeName, false)
		end
		if gamePassId > 0 then
			local ok, ownsPass = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
			end)
			if player.Parent and ok then
				-- Never overwrite a purchase-finished confirmation with a stale false result.
				if ownsPass == true then
					player:SetAttribute(attributeName, true)
				end
			elseif not ok then
				warn("[ShopServer] Could not check " .. passKey .. " ownership for " .. player.Name)
			end
		end
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamePassId, wasPurchased)
	if not wasPurchased or not player then return end
	local passKey = passKeyById[gamePassId]
	if passKey then
		player:SetAttribute(passKey .. "Owned", true)
	end
end)

Players.PlayerAdded:Connect(function(player)
	task.spawn(refreshPassOwnership, player)
end)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(refreshPassOwnership, player)
end

Players.PlayerRemoving:Connect(function(player)
	passChecksStarted[player] = nil
end)
