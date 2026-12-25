-- PrecisionConfig: valores da mecânica de precisão, partilhados entre cliente e servidor.
-- Mexe aqui para equilibrar: zona, velocidade, streaks e bónus.

local PrecisionConfig = {}

-- ===== Zona de precisão =====
PrecisionConfig.BASE_ZONE_HALF = 0.11     -- metade da largura da zona (0-1) com streak 0
PrecisionConfig.MIN_ZONE_HALF = 0.045     -- a zona nunca encolhe mais do que isto
PrecisionConfig.ZONE_SHRINK_PER_5 = 0.011  -- quanto a zona encolhe a cada 5 de streak
PrecisionConfig.PERFECT_RATIO = 0.35       -- fração central da zona que conta como "perfect"

-- ===== Velocidade do marcador =====
-- speed = travessias da barra por segundo (uma ida completa demora 1/speed)
PrecisionConfig.BASE_SPEED = 0.75
PrecisionConfig.SPEED_STEP_5 = 0.09       -- mais rápido a cada 5 de streak
PrecisionConfig.SPEED_STEP_10 = 0.13      -- aceleração extra a cada 10 de streak
PrecisionConfig.MAX_SPEED = 2.0          -- teto para continuar humano

-- ===== Sessão =====
PrecisionConfig.SESSION_TIMEOUT = 5       -- segundos até a barra fechar sem toque
PrecisionConfig.MIN_TAP_DELAY = 0.15      -- toques instantâneos não contam (anti-bot)
PrecisionConfig.ZONE_CENTER_MIN = 0.18     -- a zona surge em ponto aleatório da barra
PrecisionConfig.ZONE_CENTER_MAX = 0.82

-- ===== Streak e recompensas =====
PrecisionConfig.STREAK_STEP = 5           -- marco de streak (zona/velocidade/nível)
PrecisionConfig.MAX_TIER = 5
PrecisionConfig.PERFECT_COIN_MULT = 2     -- "perfect" paga o dobro das moedas
PrecisionConfig.RARITY_BONUS_STREAK = 10   -- a partir daqui os pets saem mais raros
PrecisionConfig.RARITY_BONUS_PER_10 = 0.002 -- +0.2% de chance a CADA raridade acima de Common, por cada 10 de streak
PrecisionConfig.RARITY_BONUS_MAX = 0.10     -- limite do bónus: +10% por raridade

-- Posição do marcador (0-1) no instante t: ping-pong determinístico.
-- TEM de dar o mesmo resultado no cliente e no servidor (o servidor é quem decide).
function PrecisionConfig.markerPos(t, speed)
	local phase = (t * speed) % 2
	return 1 - math.abs(1 - phase)
end

-- Velocidade e tamanho da zona para um dado streak.
-- upgrades (RESERVADO para melhorias futuras — ainda não são usadas, passar nil):
--   speedScale = fator que reduz o aumento de velocidade dado pelos streaks
--               (1 = sem melhorias; quem não tem melhorias acelera mais)
--   zoneBonus  = largura extra da zona verde (0 = sem melhorias)
function PrecisionConfig.difficulty(streak, upgrades)
	upgrades = upgrades or {}
	local speedScale = upgrades.speedScale or 1
	local zoneBonus = upgrades.zoneBonus or 0

	local fives = math.floor(streak / PrecisionConfig.STREAK_STEP)
	local tens = math.floor(streak / 10)

	local speed = math.min(
		(PrecisionConfig.BASE_SPEED + fives * PrecisionConfig.SPEED_STEP_5 + tens * PrecisionConfig.SPEED_STEP_10) * speedScale,
		PrecisionConfig.MAX_SPEED
	)
	local zoneHalf = math.max(
		PrecisionConfig.BASE_ZONE_HALF + zoneBonus - fives * PrecisionConfig.ZONE_SHRINK_PER_5,
		PrecisionConfig.MIN_ZONE_HALF
	)
	return speed, zoneHalf
end

-- Chance extra (+0.2% por cada 10 de streak) para TODAS as raridades acima de
-- Common. A chance de Common desce proporcionalmente (o total soma sempre 100%).
function PrecisionConfig.rarityBonus(streak)
	if streak < PrecisionConfig.RARITY_BONUS_STREAK then
		return 0
	end
	local tens = math.floor(streak / 10)
	return math.min(tens * PrecisionConfig.RARITY_BONUS_PER_10, PrecisionConfig.RARITY_BONUS_MAX)
end

return PrecisionConfig