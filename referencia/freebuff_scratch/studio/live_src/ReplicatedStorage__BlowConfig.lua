-- BlowConfig: TODOS os valores da mecânica de soprar, partilhados entre
-- cliente e servidor. Nada de números repetidos noutros scripts:
-- mexe aqui para equilibrar zona, velocidade, streaks, bónus e recompensas.

local BlowConfig = {}

-- ===== Bolha (cresce e encolhe até o jogador largar) =====
BlowConfig.GROW_TIME = 1.2 -- duração de cada fase de crescimento/encolhimento
BlowConfig.MIN_HOLD = 0.08       -- toques acidentais muito curtos são cancelados
BlowConfig.BLOW_COOLDOWN = 0     -- sem espera entre bolhas
BlowConfig.SESSION_TIMEOUT = 8   -- sessão abandonada: o servidor resolve sozinho
BlowConfig.CLIENT_TIME_TOLERANCE = 0.12 -- tolerância de sincronização do relógio partilhado

-- ===== Zona de precisão (progresso do enchimento, 0..1) =====
BlowConfig.BASE_ZONE_HALF = 0.11     -- metade da tolerância good com streak 0
BlowConfig.MIN_ZONE_HALF = 0.045     -- a tolerância nunca encolhe mais do que isto
BlowConfig.ZONE_SHRINK_PER_5 = 0.011 -- quanto a zona encolhe a cada 5 de streak
BlowConfig.PERFECT_RATIO = 0.35      -- fração central da zona que conta como "perfect"
BlowConfig.SCORE_EPSILON = 0 -- sem margem adicional: a classificação coincide com o último pixel do contorno

-- ===== Velocidade de enchimento =====
-- speed = progresso 0..1 por segundo; a base enche em GROW_TIME.
BlowConfig.BASE_SPEED = 1 / BlowConfig.GROW_TIME
BlowConfig.SPEED_STEP_5 = 0.09       -- acelera a cada 5 de streak
BlowConfig.SPEED_STEP_10 = 0.13      -- aceleração extra a cada 10 de streak
BlowConfig.MAX_SPEED = 1.55          -- mantém o alvo mínimo alcançável acima de MIN_HOLD

-- ===== Posição do aro-alvo no progresso =====
BlowConfig.ZONE_CENTER_MIN = 0.18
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
BlowConfig.SWAP_TIMEOUT = 300       -- segundos até um pet pendente ser vendidosozinho

-- ===== Social =====
BlowConfig.SHOW_DISTANCE = 200     -- só mostra a bolha a quem está perto

-- Progresso triangular (0..1), partilhado pela apresentação e avaliação.
-- Cresce até 1 e depois encolhe até 0; o ciclo repete enquanto se segura.
function BlowConfig.fillProgress(t, speed)
	if typeof(t) ~= "number" or typeof(speed) ~= "number" or speed <= 0 then
		return 0
	end
	local phase = (math.max(t, 0) * speed) % 2
	if phase <= 1 then
		return phase
	end
	return 2 - phase
end

-- Limites partilhados pela apresentação dos aros e pela avaliação no servidor.
function BlowConfig.getScoreThresholds(zoneHalf)
	local epsilon = BlowConfig.SCORE_EPSILON
	local perfectHalf = zoneHalf * BlowConfig.PERFECT_RATIO + epsilon
	local goodHalf = zoneHalf + epsilon
	return perfectHalf, goodHalf
end

function BlowConfig.classifyProgress(progress, zoneCenter, zoneHalf, rimProgressOffset)
	local perfectHalf, goodHalf = BlowConfig.getScoreThresholds(zoneHalf)
	-- progress is the filled diameter; score where the outside edge of the black
	-- rim is drawn. UIStroke Outer adds its thickness outside the bubble on both sides.
	rimProgressOffset = if typeof(rimProgressOffset) == "number"
		and rimProgressOffset == rimProgressOffset
		and rimProgressOffset >= 0
		and rimProgressOffset <= 0.25
		then rimProgressOffset
		else 0
	local distance = math.abs((progress + rimProgressOffset) - zoneCenter)
	-- Só neutraliza erro de arredondamento IEEE-754 na fronteira exata; não é
	-- margem de jogo nem aumenta visivelmente a zona (SCORE_EPSILON continua 0).
	local numericGuard = 1e-7
	if distance <= perfectHalf + numericGuard then
		return "perfect"
	elseif distance <= goodHalf + numericGuard then
		return "good"
	end
	return "miss"
end

-- Velocidade do enchimento e largura da zona para um dado streak.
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