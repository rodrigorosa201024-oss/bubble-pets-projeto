local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local store = DataStoreService:GetDataStore("PlayerData_v2")

local MAX_PER_RARITY = 5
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

	local profile = { pets = {}, nextId = 1, coins = 0, canSave = success }

	if success and type(data) == "table" then
		profile.nextId = data.nextId or 1
		profile.coins = tonumber(data.coins) or 0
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

	local payload = { nextId = profile.nextId, coins = profile.coins, pets = profile.pets }
	local ok, err = pcall(function()
		store:SetAsync(keyFor(player), payload)
	end)
	if not ok then
		warn("[PlayerData] Failed to save " .. player.Name .. ": " .. tostring(err))
	end
end

-- ===== API =====

function PlayerData.waitForProfile(player)
	while not profiles[player] do
		if not player.Parent then return false end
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
	if count >= MAX_PER_RARITY then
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

function PlayerData.getCoins(player)
	local profile = profiles[player]
	return profile and profile.coins or 0
end

function PlayerData.addCoins(player, amount)
	local profile = profiles[player]
	if not profile then return false end
	profile.coins = math.max(0, profile.coins + math.floor(amount))
	publish(player)
	return true, profile.coins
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