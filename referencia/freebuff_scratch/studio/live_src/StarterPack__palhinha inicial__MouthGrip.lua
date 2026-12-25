-- Script (NÃO LocalScript) dentro da Tool "palhinha inicial".
-- 1) Enquanto o braço sobe, a palhinha fica na mão.
-- 2) Passado MouthDelay segundos, desliza para a boca (em MouthBlend segundos).
-- 3) Na boca: uma ponta fica nos lábios e a outra aponta para cima.
--
-- Afina com o jogo a correr: Tool -> Properties -> Attributes (no fundo da lista).
--   StrawAxis   : "Auto", "X", "Y" ou "Z" = o lado do Handle que é o comprimento da palhinha
--   FlipEnd     : se a ponta errada estiver na boca, marca/desmarca esta caixa
--   MouthDelay  : segundos até a palhinha sair da mão (0 = já começa na boca)
--   MouthBlend  : duração da passagem da mão para a boca
--   MouthOffset : posição da boca (X = lado, Y = cima/baixo, Z = frente/trás)
--   MouthPitch  : inclinação (0 = a direito para fora, 90 = vertical para cima)
--   MouthYaw    : rodar para o lado (normalmente deixa a 0)

local RunService = game:GetService("RunService")

local tool = script.Parent
local handle = tool:WaitForChild("Handle")

-- >>> Quando achares os valores certos, escreve-os aqui <<<
local DEFAULT_AXIS = "X"
local DEFAULT_OFFSET = Vector3.new(0, -0.4, -0.4)
local DEFAULT_PITCH = 90
local DEFAULT_YAW = 0
local DEFAULT_FLIP = true
local DEFAULT_DELAY = 0.5
local DEFAULT_BLEND = 0.2

tool:SetAttribute("StrawAxis", DEFAULT_AXIS)
tool:SetAttribute("MouthOffset", DEFAULT_OFFSET)
tool:SetAttribute("MouthPitch", DEFAULT_PITCH)
tool:SetAttribute("MouthYaw", DEFAULT_YAW)
tool:SetAttribute("FlipEnd", DEFAULT_FLIP)
tool:SetAttribute("MouthDelay", DEFAULT_DELAY)
tool:SetAttribute("MouthBlend", DEFAULT_BLEND)

handle.CanCollide = false
handle.Massless = true

local weld = nil
local weldHead = nil
local settled = false -- true quando a palhinha já está na boca
local equipToken = 0

local function num(name, default)
	local v = tool:GetAttribute(name)
	return typeof(v) == "number" and v or default
end

-- eixo do Handle que é o comprimento da palhinha
local function getAxis()
	local s = handle.Size
	local mode = tool:GetAttribute("StrawAxis")
	if typeof(mode) == "string" then
		mode = string.upper(mode)
		if mode == "X" then return Vector3.new(1, 0, 0), s.X end
		if mode == "Y" then return Vector3.new(0, 1, 0), s.Y end
		if mode == "Z" then return Vector3.new(0, 0, 1), s.Z end
	end
	-- Auto: o lado mais comprido
	if s.X >= s.Y and s.X >= s.Z then
		return Vector3.new(1, 0, 0), s.X
	elseif s.Y >= s.Z then
		return Vector3.new(0, 1, 0), s.Y
	else
		return Vector3.new(0, 0, 1), s.Z
	end
end

local function rotLook(dir)
	local up = Vector3.new(0, 1, 0)
	if math.abs(dir.Unit.Y) > 0.99 then
		up = Vector3.new(0, 0, 1)
	end
	return CFrame.lookAt(Vector3.zero, dir, up)
end

-- posição final do Handle em relação à cabeça
local function computeTarget(head)
	local offset = tool:GetAttribute("MouthOffset")
	if typeof(offset) ~= "Vector3" then offset = DEFAULT_OFFSET end
	local pitch = num("MouthPitch", DEFAULT_PITCH)
	local yaw = num("MouthYaw", DEFAULT_YAW)
	local flip = tool:GetAttribute("FlipEnd")
	if typeof(flip) ~= "boolean" then flip = DEFAULT_FLIP end

	local face = head:FindFirstChild("FaceFrontAttachment")
	local basePos = face and face.Position or Vector3.new(0, 0, -head.Size.Z / 2)
	local mouthPoint = basePos + offset

	-- direção da palhinha a partir da boca (pitch positivo = para cima e para fora)
	local D = (CFrame.Angles(math.rad(pitch), math.rad(yaw), 0) * Vector3.new(0, 0, -1)).Unit

	local axis, length = getAxis()
	local sign = flip and -1 or 1
	local tipLocal = axis * (length / 2) * sign
	local u = -axis * sign -- da ponta da boca para a outra ponta (espaço do Handle)

	local rot = rotLook(D) * rotLook(u):Inverse()
	return CFrame.new(mouthPoint) * rot * CFrame.new(-tipLocal)
end

local function update()
	if settled and weld and weld.Parent and weldHead then
		weld.C0 = computeTarget(weldHead)
		weld.C1 = CFrame.new()
	end
end

local function removeWeld()
	settled = false
	weldHead = nil
	if weld then
		weld:Destroy()
		weld = nil
	end
end

tool.Equipped:Connect(function()
	equipToken += 1
	local myToken = equipToken
	removeWeld()

	local character = tool.Parent
	if not character then return end
	local head = character:FindFirstChild("Head")
	if not head then return end

	-- a palhinha fica na mão enquanto o braço sobe
	local delay = num("MouthDelay", DEFAULT_DELAY)
	if delay > 0 then
		task.wait(delay)
	end
	if myToken ~= equipToken or tool.Parent ~= character then return end

	-- espera pela pega da mão que o Roblox cria ao equipar
	local grip
	for _ = 1, 20 do
		grip = character:FindFirstChild("RightGrip", true)
		if grip then break end
		task.wait(0.05)
	end
	if myToken ~= equipToken or tool.Parent ~= character then return end

	-- troca: a pega da mão sai e a soldadura à cabeça entra, na posição onde a palhinha está agora
	local startRel = head.CFrame:ToObjectSpace(handle.CFrame)
	if grip then grip:Destroy() end

	weld = Instance.new("Weld")
	weld.Name = "MouthWeld"
	weld.Part0 = head
	weld.Part1 = handle
	weld.C0 = startRel
	weld.C1 = CFrame.new()
	weld.Parent = handle
	weldHead = head

	-- desliza da mão para a boca
	local blend = math.max(num("MouthBlend", DEFAULT_BLEND), 0.01)
	local t0 = os.clock()
	while true do
		if myToken ~= equipToken or not weld or not weld.Parent then return end
		local a = math.clamp((os.clock() - t0) / blend, 0, 1)
		a = a * a * (3 - 2 * a)
		weld.C0 = startRel:Lerp(computeTarget(head), a)
		if a >= 1 then break end
		RunService.Heartbeat:Wait()
	end

	settled = true
	update()
end)

tool.Unequipped:Connect(function()
	equipToken += 1
	removeWeld()
end)

for _, name in ipairs({ "StrawAxis", "MouthOffset", "MouthPitch", "MouthYaw", "FlipEnd" }) do
	tool:GetAttributeChangedSignal(name):Connect(update)
end