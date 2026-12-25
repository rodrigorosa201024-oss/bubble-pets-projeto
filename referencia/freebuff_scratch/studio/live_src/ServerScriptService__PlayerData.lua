local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local store = DataStoreService:GetDataStore("PlayerData_v2")

local MAX_PER_RARITY = 5
local MORE_SPACE_LIMIT = 8
local AUTOSAVE_INTERVAL = 60

local PlayerData = {}
local profiles = {} -- [player] = { pets = {{id=, name=}}, nextId = n, coins = n, canSave = bool }

local function keyFor(player)
	return "Player_" .. player.UserId
end

-- Publica os dados no jogador (o cliente só lê estes Attributes)
local function publish(player)
	local profile = profiles[player]
	if not profile then return end
	player:SetAttribute("OwnedPets", HttpService:JSONEncode(profile.pets))
	player:SetAttribute("Coins", profile.coins)
	player:SetAttribute("Upgrades", HttpService:JSONEncode(profile.upgrades))
end

local function load(player)
	local success, data
	for attempt = 1, 3 do
		success, data = pcall(function()
			return store:GetAsync(keyFor(player))
		end)
		if success then break end
		warn("[PlayerData] Failed to load (attempt " .. attempt .. "): " .. tostring(data))
		task.wait(2)
	end

	local profile = { pets = {}, nextId = 1, coins = 0, upgrades = {}, processedReceipts = {}, canSave = success }

	if success and type(data) == "table" then
		profile.nextId = data.nextId or 1
		profile.coins = tonumber(data.coins) or 0
		if type(data.upgrades) == "table" then
			for upgradeId, level in pairs(data.upgrades) do
				if type(upgradeId) == "string" and type(level) == "number" and level >= 0 then
					profile.upgrades[upgradeId] = math.floor(level)
				end
			end
		end
		if type(data.processedReceipts) == "table" then
			for receiptId, processed in pairs(data.processedReceipts) do
				if type(receiptId) == "string" and processed == true then
					profile.processedReceipts[receiptId] = true
				end
			end
		end
		for _, pet in ipairs(data.pets or {}) do
			if pet.id and pet.name and petModelsFolder:FindFirstChild(pet.name) then
				table.insert(profile.pets, { id = pet.id, name = pet.name })
			end
		end
	end

	if not success then
		warn("[PlayerData] Using temporary data for " .. player.Name .. " (won't save, to avoid overwriting real progress).")
	end

	if not player.Parent then return end
	profiles[player] = profile
	publish(player)
end

local function save(player)
	local profile = profiles[player]
	if not profile or not profile.canSave then return end

	local payload = { nextId = profile.nextId, coins = profile.coins, pets = profile.pets, upgrades = profile.upgrades, processedReceipts = profile.processedReceipts }
	local ok, err = pcall(function()
		store:SetAsync(keyFor(player), payload)
	end)
	if not ok then
		warn("[PlayerData] Failed to save " .. player.Name .. ": " .. tostring(err))
	end
	return ok
end

-- ===== API =====

function PlayerData.waitForProfile(player, timeout)
	local deadline = timeout and (os.clock() + timeout) or nil
	while not profiles[player] do
		if not player.Parent then return false end
		if deadline and os.clock() >= deadline then return false end
		task.wait(0.1)
	end
	return true
end

function PlayerData.getPets(player)
	local profile = profiles[player]
	return profile and profile.pets or {}
end

function PlayerData.getPet(player, petId)
	for _, pet in ipairs(PlayerData.getPets(player)) do
		if pet.id == petId then
			return pet
		end
	end
	return nil
end

-- Devolve (true, pet) ou (false, motivo, raridade)
function PlayerData.addPet(player, petName)
	local profile = profiles[player]
	if not profile then return false, "no data" end
	if not petModelsFolder:FindFirstChild(petName) then return false, "pet not found" end

	local rarity = PetConfig.getRarity(petName)
	if not rarity then return false, "no rarity" end

	local count = 0
	for _, p in ipairs(profile.pets) do
		if PetConfig.getRarity(p.name) == rarity then
			count += 1
		end
	end
	local capacity = player:GetAttribute("MoreSpaceOwned") and MORE_SPACE_LIMIT or MAX_PER_RARITY
	if count >= capacity then
		return false, "inventory full", rarity
	end

	local pet = { id = "p" .. profile.nextId, name = petName }
	profile.nextId += 1
	table.insert(profile.pets, pet)
	publish(player)
	return true, pet
end

function PlayerData.removePet(player, petId)
	local profile = profiles[player]
	if not profile then return false end
	for i, pet in ipairs(profile.pets) do
		if pet.id == petId then
			table.remove(profile.pets, i)
			publish(player)
			return true
		end
	end
	return false
end

-- Remove all pets of one validated rarity and publish the inventory once.
function PlayerData.removePetsByRarity(player, rarityName)
	local profile = profiles[player]
	if not profile or not PetConfig.getRarityInfo(rarityName) then return {} end

	local removed = {}
	for i = #profile.pets, 1, -1 do
		local pet = profile.pets[i]
		if PetConfig.getRarity(pet.name) == rarityName then
			table.insert(removed, pet)
			table.remove(profile.pets, i)
		end
	end

	if #removed > 0 then
		publish(player)
	end
	return removed
end

function PlayerData.getCoins(player)
	local profile = profiles[player]
	return profile and profile.coins or 0
end

-- Receipt-aware grant: only acknowledge the Marketplace receipt after the coins
-- and receipt ID have both been persisted, so Roblox can safely retry failures.
function PlayerData.grantProductCoins(player, purchaseId, amount)
	local profile = profiles[player]
	if not profile or not profile.canSave then return false end
	if type(purchaseId) ~= "string" or type(amount) ~= "number" or amount <= 0 then return false end
	if profile.processedReceipts[purchaseId] then return true end

	local previousCoins = profile.coins
	profile.coins += math.floor(amount)
	profile.processedReceipts[purchaseId] = true
	if save(player) then
		publish(player)
		return true
	end

	profile.coins = previousCoins
	profile.processedReceipts[purchaseId] = nil
	return false
end

function PlayerData.addCoins(player, amount)
	local profile = profiles[player]
	if not profile or type(amount) ~= "number" then return false end
	profile.coins = math.max(0, profile.coins + math.floor(amount))
	publish(player)
	return true, profile.coins
end

function PlayerData.getUpgradeLevel(player, upgradeId)
	local profile = profiles[player]
	return profile and profile.upgrades[upgradeId] or 0
end

function PlayerData.getUpgrades(player)
	local profile = profiles[player]
	local result = {}
	if profile then
		for upgradeId, level in pairs(profile.upgrades) do
			result[upgradeId] = level
		end
	end
	return result
end

-- Server-only atomic purchase: validate, debit, increment, and publish together.
function PlayerData.purchaseUpgrade(player, upgradeId, maxLevel, cost)
	local profile = profiles[player]
	if not profile then return false, "data not ready", 0, 0 end
	if type(upgradeId) ~= "string" or type(maxLevel) ~= "number" or type(cost) ~= "number" then
		return false, "invalid purchase", profile.coins, 0
	end
	local level = profile.upgrades[upgradeId] or 0
	if level >= maxLevel then return false, "max level", profile.coins, level end
	if cost < 0 or profile.coins < cost then return false, "not enough coins", profile.coins, level end
	profile.coins -= math.floor(cost)
	profile.upgrades[upgradeId] = level + 1
	publish(player)
	return true, "purchased", profile.coins, level + 1
end

-- ===== Ciclo de vida =====

Players.PlayerAdded:Connect(function(player)
	task.spawn(load, player)
end)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(load, player)
end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	profiles[player] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		save(player)
	end
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_INTERVAL)
		for _, player in ipairs(Players:GetPlayers()) do
			save(player)
		end
	end
end)

return PlayerData