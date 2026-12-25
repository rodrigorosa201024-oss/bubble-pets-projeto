-- BlowConfig: TODOS os valores da mecânica de soprar, partilhados entre
-- cliente e servidor. Nada de números repetidos noutros scripts:
-- mexe aqui para equilibrar zona, velocidade, streaks, bónus e recompensas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))

local BlowConfig = {}

-- ===== Bolha (segurar para encher, largar para rebentar) =====
BlowConfig.GROW_TIME = BubbleFX.GROW_TIME -- segundos até a bolha chegar ao máximo (rebenta sozinha)
BlowConfig.MIN_HOLD = 0.25      -- largar antes disto conta como "miss" (anti-spam)
BlowConfig.BLOW_COOLDOWN = 0.25  -- pausa mínima entre bolhas
BlowConfig.SESSION_TIMEOUT = 8  -- sessão abandonada (sem largar): o servidor resolve sozinho

-- ===== Zona de precisão =====
BlowConfig.BASE_ZONE_HALF = 0.11     -- metade da largura da zona (0-1) com streak 0
BlowConfig.MIN_ZONE_HALF = 0.045     -- a zona nunca encolhe mais do que isto
BlowConfig.ZONE_SHRINK_PER_5 = 0.011  -- quanto a zona encolhe a cada 5 de streak
BlowConfig.PERFECT_RATIO = 0.35       -- fração central da zona que conta como "perfect"

-- ===== Velocidade do marcador =====
-- speed = travessias da barra por segundo (uma ida completa demora 1/speed)
BlowConfig.BASE_SPEED = 0.75
BlowConfig.SPEED_STEP_5 = 0.09       -- mais rápido a cada 5 de streak
BlowConfig.SPEED_STEP_10 = 0.13      -- aceleração extra a cada 10 de streak
BlowConfig.MAX_SPEED = 2.0          -- teto para continuar humano

-- ===== Zona na barra =====
BlowConfig.ZONE_CENTER_MIN = 0.18     -- a zona surge em ponto aleatório da barra
BlowConfig.ZONE_CENTER_MAX = 0.82

-- ===== Streak =====
BlowConfig.STREAK_STEP = 5           -- marco de streak (zona/velocidade/nível)
BlowConfig.MAX_TIER = 5
BlowConfig.IDLE_TIMEOUT = 10         -- segundos sem soprar até o streak voltar a 0

-- ===== Recompensas =====
BlowConfig.PET_CHANCE = 0.20         -- chance de cada bolha dar um pet
BlowConfig.PET_PITY = 8              -- à 8.ª bolha seguida sem pet, sai um pet garantido
BlowConfig.BASE_COINS = 2            -- moedas de uma bolha sem pet
BlowConfig.PERFECT_COIN_MULT = 2     -- "perfect" paga o dobro das moedas
BlowConfig.RARITY_BONUS_STREAK = 10   -- a partir daqui os pets saem mais raros
BlowConfig.RARITY_BONUS_PER_10 = 0.002 -- +0.2% de chance a CADA raridade acima de Common, por cada 10 de streak
BlowConfig.RARITY_BONUS_MAX = 0.10     -- limite do bónus: +10% por raridade

-- ===== Bolhinhas douradas (prémio de streak) =====
BlowConfig.COIN_BUBBLES_BY_TIER = { 3, 4, 5, 6, 8 } -- bolhinhas por bolha, em cada nível
BlowConfig.COIN_VALUE_BY_TIER = { 1, 1, 1, 2, 2 }   -- moedas por bolhinha, em cada nível
BlowConfig.COIN_POOL_LIFETIME = 12  -- segundos para apanhar as bolhinhas douradas

-- ===== Troca de pets (aba cheia) =====
BlowConfig.SWAP_TIMEOUT = 300       -- segundos até um pet pendente ser vendido sozinho

-- ===== Social =====
BlowConfig.SHOW_DISTANCE = 200     -- só mostra a bolha a quem está perto

-- Posição do marcador (0-1) no instante t: ping-pong determinístico.
-- TEM de dar o mesmo resultado no cliente e no servidor (o servidor é quem decide).
function BlowConfig.markerPos(t, speed)
	local phase = (t * speed) % 2
	return 1 - math.abs(1 - phase)
end

-- Velocidade e tamanho da zona para um dado streak.
-- upgrades (RESERVADO para melhorias futuras — ainda não são usadas, passar nil):
--   speedScale = fator que reduz o aumento de velocidade dado pelos streaks
--               (1 = sem melhorias; quem não tem melhorias acelera mais)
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