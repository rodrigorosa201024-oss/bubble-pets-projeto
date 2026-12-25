-- PetServer: equip/unequip/sell + sorteio antecipado + streak de precisão + bolhinhas de moedas + troca de pets.
-- Fluxo do sopro (segurar para encher, largar para rebentar):
--   1) premir: BubblePrepare -> o servidor sorteia JÁ o prémio e abre a sessão
--      (a bolha começa a crescer no próprio instante em que se premiu)
--   2) largar: BubbleRelease -> o servidor mede a precisão (posição do
--      enchimento no instante em que se largou) e entrega o prémio de imediato
--   3) se a aba da raridade estiver cheia, o pet fica "pendente" até o jogador trocar ou vender
-- Attributes do jogador: EquippedPetId, EquippedPet, Streak*, PendingPet.
-- Todos os valores de equilíbrio estão centralizados no BlowConfig (ReplicatedStorage).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local HttpService = game:GetService("HttpService")

local PlayerData = require(ServerScriptService:WaitForChild("PlayerData"))
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local BlowConfig = require(ReplicatedStorage:WaitForChild("BlowConfig"))

local equipEvent = ReplicatedStorage:WaitForChild("EquipPet")
local unequipEvent = ReplicatedStorage:WaitForChild("UnequipPet")
local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")

-- Todos os ajustes de equilíbrio estão centralizados no BlowConfig.
local REQUEST_COOLDOWN = 0.25 -- pausa entre pedidos de UI (equip/sell/troca)

local function getOrCreate(className, name)
	local obj = ReplicatedStorage:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = ReplicatedStorage
	end
	return obj
end

local prepareFunction = getOrCreate("RemoteFunction", "BubblePrepare") -- cliente -> servidor: "premi" (sorteio já!)
local releaseFunction = getOrCreate("RemoteFunction", "BubbleRelease") -- cliente -> servidor: "larguei agora"
local showEvent = getOrCreate("RemoteEvent", "BubbleShow")             -- servidor -> outros: "está a soprar"
local rewardEvent = getOrCreate("RemoteEvent", "PetReward")            -- servidor -> cliente: resultado do pet
local sellEvent = getOrCreate("RemoteEvent", "SellPet")                -- cliente -> servidor: quick sell
local sellAllEvent = getOrCreate("RemoteEvent", "SellAllPets")          -- cliente -> servidor: vende a categoria ativa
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

	-- só paga se o pet foi mesmo removido (evita pagar duas vezes)
	if PlayerData.removePet(player, petId) then
		PlayerData.addCoins(player, price)
	end
end)

sellAllEvent.OnServerEvent:Connect(function(player, rarityName)
	if typeof(rarityName) ~= "string" then return end
	if not PetConfig.getRarityInfo(rarityName) then return end
	if pendingSwap[player] then return end
	if not allowRequest(player) then return end

	local removedPets = PlayerData.removePetsByRarity(player, rarityName)
	if #removedPets == 0 then return end

	local total = 0
	local equippedId = player:GetAttribute("EquippedPetId")
	for _, pet in ipairs(removedPets) do
		total += math.max(sellPriceOf(pet.name), 0)
		if pet.id == equippedId then
			clearEquipped(player)
			equippedId = nil
		end
	end

	if total > 0 then
		PlayerData.addCoins(player, total)
		coinEvent:FireClient(player, total)
	end
end)

-- ===== Troca de pet (aba cheia) =====

local function openSwap(player, petName, rarityName)
	pendingSwap[player] = { petName = petName, rarityName = rarityName, createdAt = os.clock() }
	player:SetAttribute("PendingPet", HttpService:JSONEncode({ name = petName, rarity = rarityName }))
end

local function closeSwap(player)
	pendingSwap[player] = nil
	player:SetAttribute("PendingPet", nil)
end

resolveSwapEvent.OnServerEvent:Connect(function(player, action, oldPetId)
	local sw = pendingSwap[player]
	if not sw then return end
	if not allowRequest(player) then return end

	if action == "sell" then
		-- vende o pet novo e fica tudo como estava
		local price = sellPriceOf(sw.petName)
		closeSwap(player)
		if price > 0 then
			PlayerData.addCoins(player, price)
			coinEvent:FireClient(player, price)
		end

	elseif action == "replace" then
		if typeof(oldPetId) ~= "string" then return end
		local old = PlayerData.getPet(player, oldPetId)
		if not old then return end
		if PetConfig.getRarity(old.name) ~= sw.rarityName then return end

		local oldPrice = sellPriceOf(old.name)
		if player:GetAttribute("EquippedPetId") == oldPetId then
			clearEquipped(player)
		end

		if PlayerData.removePet(player, oldPetId) then
			if oldPrice > 0 then
				PlayerData.addCoins(player, oldPrice)
				coinEvent:FireClient(player, oldPrice)
			end
			local ok = PlayerData.addPet(player, sw.petName)
			if ok then
				rewardEvent:FireClient(player, true, sw.petName, sw.rarityName)
			else
				-- não devia acontecer; não deixa o jogador sem nada
				local newPrice = sellPriceOf(sw.petName)
				if newPrice > 0 then
					PlayerData.addCoins(player, newPrice)
					coinEvent:FireClient(player, newPrice)
				end
			end
			closeSwap(player)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(5)
		local now = os.clock()
		for player, sw in pairs(pendingSwap) do
			if now - sw.createdAt > BlowConfig.SWAP_TIMEOUT then
				local price = sellPriceOf(sw.petName)
				closeSwap(player)
				if price > 0 then
					PlayerData.addCoins(player, price)
					coinEvent:FireClient(player, price)
				end
			end
		end
	end
end)

-- ===== Sorteio de pets =====

-- bonus > 0 soma chance extra (+0.2% por cada 10 de streak) a TODAS as
-- raridades acima de Common; a chance de Common desce o equivalente
-- (o total continua a somar 100%).
local function pickRarityIndex(bonus)
	local weights = {}
	local added = 0
	for i, r in ipairs(PetConfig.Rarities) do
		local w = r.chance
		if i > 1 and bonus > 0 then
			w += bonus
			added += bonus
		end
		weights[i] = w
	end
	-- Common perde o que as outras raridades ganharam
	weights[1] = math.max(weights[1] - added, 0)

	local total = 0
	for _, w in ipairs(weights) do
		total += w
	end

	local roll = rng:NextNumber() * total
	local acc = 0
	for i, w in ipairs(weights) do
		acc += w
		if roll < acc then
			return i
		end
	end
	return 1
end

local function petsOfRarity(rarityName)
	local list = {}
	for petName, rarity in pairs(PetConfig.Pets) do
		if rarity == rarityName and petModelsFolder:FindFirstChild(petName) then
			table.insert(list, petName)
		end
	end
	return list
end

-- Se a raridade sorteada ainda não tem modelos, desce; se nenhuma abaixo tem, sobe.
local function rollPet(bonus)
	local index = pickRarityIndex(bonus)
	local count = #PetConfig.Rarities

	local order = {}
	for i = index, 1, -1 do table.insert(order, i) end
	for i = index + 1, count do table.insert(order, i) end

	for _, i in ipairs(order) do
		local rarityName = PetConfig.Rarities[i].name
		local list = petsOfRarity(rarityName)
		if #list > 0 then
			return list[rng:NextInteger(1, #list)], rarityName
		end
	end
	return nil
end

-- ===== Streak (sopros de precisão consecutivos) =====
-- Cada 5 acertos: a zona encolhe, o enchimento acelera e o nível sobe.
-- Cada 10 acertos: aceleração extra + bónus de raridade nos pets.

local function streakTier(count)
	return math.min(math.floor(count / BlowConfig.STREAK_STEP), BlowConfig.MAX_TIER)
end

local function getUpgradeLevel(player, upgradeId)
	return PlayerData.getUpgradeLevel(player, upgradeId)
end

local function streakIdleTimeout(player)
	return BlowConfig.IDLE_TIMEOUT + getUpgradeLevel(player, "StreakPatience") * 2
end

local function publishStreak(player)
	local s = streaks[player]
	if not s then return end

	-- próximo marco (no nível máximo a barra fica cheia)
	local goal = s.count
	if s.tier < BlowConfig.MAX_TIER then
		goal = (s.tier + 1) * BlowConfig.STREAK_STEP
	end

	local idleTimeout = streakIdleTimeout(player)
	player:SetAttribute("StreakWindow", idleTimeout)
	player:SetAttribute("StreakGoal", goal)
	player:SetAttribute("StreakTier", s.tier)
	player:SetAttribute("StreakExpires", workspace:GetServerTimeNow() + idleTimeout)
	player:SetAttribute("Streak", s.count) -- por último: o HUD atualiza com este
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
	if s.count > 0 and now - s.last > streakIdleTimeout(player) then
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
			if s.count > 0 and now - s.last > streakIdleTimeout(player) then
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
	local coinMultiplier = 1 + getUpgradeLevel(player, "CoinBoost") * 0.1
	pool.coins += math.floor(count * value * coinMultiplier)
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

local sessions = {} -- [player] = { startedAt, speed, zoneCenter, zoneHalf, sinceBefore, petName, rarityName, coins }

-- Entrega o prémio de uma bolha (pet, moedas, bolhinhas douradas)
local function grantReward(player, prize)
	if prize.petName then
		local ok, result, rarity = PlayerData.addPet(player, prize.petName)
		if ok then
			rewardEvent:FireClient(player, true, prize.petName, prize.rarityName)
		elseif result == "inventory full" then
			-- aba cheia: o pet fica pendente e o jogador escolhe o que fazer
			openSwap(player, prize.petName, rarity or prize.rarityName)
		else
			rewardEvent:FireClient(player, false, result, rarity)
		end
	else
		local coins = prize.coins or BlowConfig.BASE_COINS
		PlayerData.addCoins(player, coins)
		coinEvent:FireClient(player, coins)
	end

	if prize.tier > 0 then
		grantCoinBubbles(player, prize.tier)
	end
end

-- 1) premir: sorteio antecipado + sessão. A bolha nasce JÁ.
prepareFunction.OnServerInvoke = function(player)
	-- uma sessão de cada vez; nenhuma pausa após o release
	local now = os.clock()
	if sessions[player] then return nil end

	-- enquanto há uma troca por decidir, não se sopra
	if pendingSwap[player] then return nil end

	local character = player.Character
	if not character or not character:FindFirstChildWhichIsA("Tool") then return nil end

	-- streak expirado por inatividade volta a 0 antes de criar a sessão
	local s = getStreak(player)
	if s.count > 0 and now - s.last > streakIdleTimeout(player) then
		s.count = 0
		s.tier = 0
		publishStreak(player)
	end

	-- sorteio ANTECIPADO (com o bónus de raridade do streak atual)
	-- jogadores novos: o primeiro pet sai, no máximo, ao 3.º sopro
	local since = blowsSincePet[player]
	if since == nil then since = BlowConfig.PET_PITY - 3 end

	local luckLevel = getUpgradeLevel(player, "Luck")
	local petChance = math.min(BlowConfig.PET_CHANCE + luckLevel * 0.001, 0.75)
	local wantsPet = (since + 1 >= BlowConfig.PET_PITY) or (rng:NextNumber() < petChance)
	local petName, rarityName
	if wantsPet then
		petName, rarityName = rollPet(BlowConfig.rarityBonus(s.count))
	end
	blowsSincePet[player] = petName and 0 or (since + 1)

	-- aspeto da bolha: a cor da raridade se for pet; branca se for só moedas
	local visual = rarityName or "Common"

	local perfectZoneLevel = getUpgradeLevel(player, "PerfectZone")
	local speed, zoneHalf = BlowConfig.difficulty(s.count, { zoneBonus = perfectZoneLevel * 0.008 })
	local zoneCenter = rng:NextNumber(BlowConfig.ZONE_CENTER_MIN, BlowConfig.ZONE_CENTER_MAX)

	sessions[player] = {
		startedAt = now, -- os.clock(), usado pelo timeout local do servidor
		startedServerTime = workspace:GetServerTimeNow(),
		speed = speed,
		zoneCenter = zoneCenter,
		zoneHalf = zoneHalf,
		sinceBefore = since, -- devolve o pity se o sopro falhar
		petName = petName,
		rarityName = rarityName,
		coins = BlowConfig.BASE_COINS + getUpgradeLevel(player, "CoinBoost"),
	}

	-- mostra a bolha aos jogadores que estão perto
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
				if otherRoot and (otherRoot.Position - root.Position).Magnitude <= BlowConfig.SHOW_DISTANCE then
					showEvent:FireClient(other, player, visual)
				end
			end
		end
	end

	return {
		speed = speed,
		zoneCenter = zoneCenter,
		zoneHalf = zoneHalf,
		visual = visual,
		startedAt = sessions[player].startedServerTime,
	}
end

-- 2) largar: mede a precisão e entrega o prémio.
-- elapsed usa o relógio de servidor partilhado; o progresso mostrado e a
-- validação usam o mesmo instante e a mesma curva triangular.
local function resolveRelease(player, elapsed, rimProgressOffset)
	local session = sessions[player]
	if not session then return nil end
	sessions[player] = nil

	-- valores impossíveis (NaN, negativos, no futuro): usa o relógio do servidor
	local serverElapsed = workspace:GetServerTimeNow() - session.startedServerTime
	if typeof(elapsed) ~= "number"
		or elapsed ~= elapsed
		or elapsed < 0
		or elapsed > serverElapsed + BlowConfig.CLIENT_TIME_TOLERANCE then
		elapsed = serverElapsed
	end

	-- Qualidade: progresso da bolha (a crescer ou a encolher) no instante em que largou.
	local pos = BlowConfig.fillProgress(elapsed, session.speed)

	local quality
	if elapsed < BlowConfig.MIN_HOLD then
		-- largou demasiado depressa (toque acidental): cancela sem consequências
		quality = "cancel"
	else
		-- Usa a mesma classificação e os mesmos limites que desenham os aros.
		quality = BlowConfig.classifyProgress(pos, session.zoneCenter, session.zoneHalf, rimProgressOffset)
	end

	if quality == "cancel" then
		-- bolha demasiado pequena: não dá nem tira nada (o pity não foi gasto)
		blowsSincePet[player] = session.sinceBefore
		return { quality = "cancel" }
	end

	if quality == "miss" then
		-- rebentou fora da zona: sem prémio nenhum e o streak reinicia
		blowsSincePet[player] = session.sinceBefore
		resetStreak(player)
		return { quality = "miss" }
	end

	-- "good" / "perfect": entrega o prémio
	local prize = {
		petName = session.petName,
		rarityName = session.rarityName,
		tier = 0,
		coins = session.coins,
	}

	local s = bumpStreak(player, os.clock())
	prize.tier = s.tier
	if quality == "perfect" then
		prize.coins = session.coins * BlowConfig.PERFECT_COIN_MULT
	end

	grantReward(player, prize)
	return { quality = quality }
end

releaseFunction.OnServerInvoke = function(player, elapsed, rimProgressOffset)
	return resolveRelease(player, elapsed, rimProgressOffset)
end

-- sessão abandonada (largou a palhinha a meio, caiu a ligação): o servidor
-- resolve sozinho para o prémio não se perder
task.spawn(function()
	while true do
		task.wait(1)
		for player, session in pairs(sessions) do
			if os.clock() - session.startedAt > BlowConfig.SESSION_TIMEOUT then
				resolveRelease(player, nil)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastRequest[player] = nil
	sessions[player] = nil
	pendingSwap[player] = nil
	streaks[player] = nil
	coinPools[player] = nil
	blowsSincePet[player] = nil
end)