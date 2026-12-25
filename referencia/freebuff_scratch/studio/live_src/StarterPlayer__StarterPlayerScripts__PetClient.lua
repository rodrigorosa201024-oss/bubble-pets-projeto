local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PetUtil = require(ReplicatedStorage:WaitForChild("PetUtil"))
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")

local localPlayer = Players.LocalPlayer

-- X = lado, Y = altura, Z = para trás (valores maiores = mais atrás)
local BASE_OFFSET = CFrame.new(1.8, 2.6, 3.4)
local FLOAT_HEIGHT = 0.45  -- quanto sobe e desce
local FLOAT_SPEED = 1.8    -- velocidade do balanço
local SWAY = 0.25          -- balanço lateral
local TILT = 0.06          -- inclinação em radianos
local FOLLOW_SPEED = 10    -- menor = mais "preguiçosa" a seguir

-- aura por raridade: rate = faíscas por segundo | light = brilho de luz (só no teu pet)
local AURA = {
	Rare      = { rate = 3,  light = 0 },
	Epic      = { rate = 6,  light = 0.6 },
	Legendary = { rate = 12, light = 1.1 },
	Mythic    = { rate = 18, light = 1.4, rainbow = true },
}

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 70)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 230, 130)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 160, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 100, 255)),
})

local container = workspace:FindFirstChild("ClientPets")
if not container then
	container = Instance.new("Folder")
	container.Name = "ClientPets"
	container.Parent = workspace
end

local active = {}   -- [player] = model
local smoothed = {} -- [player] = CFrame suavizado

-- Aro dourado permanente do VIP, construído em segmentos para ficar bem visível
-- em qualquer pet equipado, independentemente da raridade.
local function addVipRing(model)
	local boxCF, boxSize = model:GetBoundingBox()
	local diameter = math.max(boxSize.X, boxSize.Z, 0.5)
	local radius = diameter * 0.62
	local y = boxCF.Position.Y + boxSize.Y * 0.12
	local beadSize = math.clamp(diameter * 0.085, 0.11, 0.28)
	local gold = Color3.fromRGB(255, 190, 45)

	for i = 1, 20 do
		local angle = (i / 20) * math.pi * 2
		local bead = Instance.new("Part")
		bead.Name = "VIPGoldenRingSegment"
		bead.Shape = Enum.PartType.Ball
		bead.Size = Vector3.new(beadSize, beadSize, beadSize)
		bead.CFrame = CFrame.new(boxCF.Position.X + math.cos(angle) * radius, y, boxCF.Position.Z + math.sin(angle) * radius)
		bead.Color = gold
		bead.Material = Enum.Material.Neon
		bead.Anchored = true
		bead.CanCollide = false
		bead.CanQuery = false
		bead.CanTouch = false
		bead.CastShadow = false
		bead.Parent = model
		if i == 1 then
			local light = Instance.new("PointLight")
			light.Color = gold
			light.Brightness = 0.65
			light.Range = math.clamp(diameter * 1.5, 5, 12)
			light.Shadows = false
			light.Parent = bead
		end
	end
end

-- faíscas e luz à volta do pet, conforme a raridade
local function addAura(model, rarityName, isLocal, hasVip)
	if hasVip then
		addVipRing(model)
	end
	local fx = AURA[rarityName]
	if not fx then return end

	local info = PetConfig.getRarityInfo(rarityName)
	local color = info and info.color or Color3.new(1, 1, 1)

	local _, boxSize = model:GetBoundingBox()
	local boxCF = model:GetBoundingBox()
	local diameter = math.max(boxSize.X, boxSize.Y, boxSize.Z)

	local aura = Instance.new("Part")
	aura.Name = "Aura"
	aura.Shape = Enum.PartType.Ball
	aura.Size = Vector3.new(diameter, diameter, diameter)
	aura.CFrame = boxCF
	aura.Transparency = 1
	aura.Anchored = true
	aura.CanCollide = false
	aura.CanQuery = false
	aura.CanTouch = false
	aura.CastShadow = false
	aura.Parent = model

	local dot = math.clamp(diameter * 0.12, 0.2, 0.8)

	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = isLocal and fx.rate or math.max(fx.rate * 0.5, 1)
	emitter.Lifetime = NumberRange.new(1, 1.6)
	emitter.Speed = NumberRange.new(0.2, 1)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Shape = Enum.ParticleEmitterShape.Sphere
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, dot),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.2),
		NumberSequenceKeypoint.new(0.8, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.LightEmission = 1
	emitter.Color = fx.rainbow and RAINBOW or ColorSequence.new(color)
	emitter.Parent = aura

	if isLocal and fx.light > 0 then
		local light = Instance.new("PointLight")
		light.Color = color
		light.Brightness = fx.light
		light.Range = math.clamp(diameter * 2.5, 8, 16)
		light.Shadows = false
		light.Parent = aura
	end
end

local function removePet(player)
	local model = active[player]
	if model then
		model:Destroy()
		active[player] = nil
	end
	smoothed[player] = nil
end

local function refreshPet(player)
	removePet(player)

	local petName = player:GetAttribute("EquippedPet")
	if typeof(petName) ~= "string" then return end

	local template = petModelsFolder:FindFirstChild(petName)
	if not template or not template:IsA("Model") then
		warn("[PetClient] Modelo não encontrado: " .. petName)
		return
	end

	local model = PetUtil.clonePet(template)
	if not model then
		warn("[PetClient] clonePet falhou para: " .. petName)
		return
	end

	model.Name = "PetBubble_" .. player.Name
	addAura(model, PetConfig.getRarity(petName), player == localPlayer, player:GetAttribute("VIPOwned") == true)
	model.Parent = container
	active[player] = model
end

local function track(player)
	refreshPet(player)
	player:GetAttributeChangedSignal("EquippedPet"):Connect(function()
		refreshPet(player)
	end)
	player:GetAttributeChangedSignal("VIPOwned"):Connect(function()
		refreshPet(player)
	end)
end

Players.PlayerAdded:Connect(track)
for _, p in ipairs(Players:GetPlayers()) do
	track(p)
end

Players.PlayerRemoving:Connect(removePet)

RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	local alpha = 1 - math.exp(-FOLLOW_SPEED * dt)

	for player, model in pairs(active) do
		local character = player.Character
		local root = character and (
			character:FindFirstChild("HumanoidRootPart")
				or character:FindFirstChild("UpperTorso")
				or character:FindFirstChild("Torso")
		)
		if root then
			-- alvo: atrás do jogador (sem o balanço)
			local target = root.CFrame * BASE_OFFSET

			-- suaviza o seguimento
			local current = smoothed[player]
			if not current then
				current = target
			else
				current = current:Lerp(target, alpha)
			end
			smoothed[player] = current

			-- balanço por cima do seguimento
			local bob = math.sin(t * FLOAT_SPEED) * FLOAT_HEIGHT
			local sway = math.sin(t * FLOAT_SPEED * 0.7) * SWAY
			local tilt = math.sin(t * FLOAT_SPEED * 1.3) * TILT

			model:PivotTo(current * CFrame.new(sway, bob, 0) * CFrame.Angles(0, 0, tilt))
		end
	end
end)