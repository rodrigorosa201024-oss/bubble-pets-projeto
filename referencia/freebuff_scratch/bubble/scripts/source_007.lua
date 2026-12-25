à volta do pet, conforme a raridade
local function addAura(model, rarityName, isLocal)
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
		warn("[PetClient] Modelo n