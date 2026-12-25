á a soprar"
local rewardEvent = getOrCreate("RemoteEvent", "PetReward")            -- servidor -> cliente: resultado do pet
local sellEvent = getOrCreate("RemoteEvent", "SellPet")                -- cliente -> servidor: quick sell
local coinEvent = getOrCreate("RemoteEvent", "CoinReward")             -- servidor -> cliente: moedas diretas
local coinBubblesEvent = getOrCreate("RemoteEvent", "CoinBubbles")     -- servidor -> cliente: bolhinhas douradas
local collectEvent = getOrCreate("RemoteEvent", "CollectCoinBubble")   -- cliente -> servidor: apanhei uma
local resolveSwapEvent = getOrCreate("RemoteEvent", "ResolveSwap")     -- cliente -> servidor: trocar/vender pet pendente

local lastRequest = {}
local pendingSwap = {}   -- [player] = { petName, rarityName, createdAt }
local streaks = {}       -- [player] = { count, tier, last, start, step, runsDone }
local coinPools = {}     -- [player] = { left, coins, expires }
local blowsSincePet = {} -- [player] = n
local rng = Random.new()

local function allowRequest(player)
	local now = os.clock()
	local last = lastRequest[player]
	if last and now - last < REQUEST_COOLDOWN then
		return false
	end
	lastRequest[player] = now
	return true
end

local function sellPriceOf(petName)
	local fn = PetConfig.getSellPrice
	return (fn and fn(petName)) or 0
end

local function clearEquipped(player)
	player:SetAttribute("EquippedPetId", nil)
	player:SetAttribute("EquippedPet", nil)
end

-- ===== Equip / Unequip =====

equipEvent.OnServerEvent:Connect(function(player, petId)
	if typeof(petId) ~= "string" then return end
	if not allowRequest(player) then return end

	local pet = PlayerData.getPet(player, petId)
	if not pet then
		warn("[PetServer] " .. player.Name .. " tried to equip a pet they don't own: " .. petId)
		return
	end

	player:SetAttribute("EquippedPetId", pet.id)
	player:SetAttribute("EquippedPet", pet.name)
end)

unequipEvent.OnServerEvent:Connect(function(player)
	if not allowRequest(player) then return end
	clearEquipped(player)
end)

-- ===== Quick sell =====

sellEvent.OnServerEvent:Connect(function(player, petId)
	if typeof(petId) ~= "string" then return end
	if not allowRequest(player) then return end

	local pet = PlayerData.getPet(player, petId)
	if not pet then return end

	local price = sellPriceOf(pet.name)
	if price <= 0 then
		warn("[PetServer] No sell price for: " .. pet.name .. " (confirma o PetConfig)")
		return
	end

	if player:GetAttribute("EquippedPetId") == petId then
		clearEquipped(player)
	end

	-- s