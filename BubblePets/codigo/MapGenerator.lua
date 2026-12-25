--!nonstrict
-- =====================================================================
-- Bubble Pets — MapGenerator (PROTÓTIPO)
-- Praça Frutiger Aero verde: "Praça das Bolhas"
--
-- COMO USAR: colar na Command Bar do Roblox Studio (modo Edit) e correr.
-- Cria a pasta Workspace.AeroLobby_Proto. NÃO apaga nada existente.
-- Se correres outra vez, apaga a pasta AeroLobby_Proto antiga primeiro.
-- NÃO correr no jogo em produção sem backup (duplica o .rbxl para DEV).
-- =====================================================================

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "AeroLobby_Proto"
if Workspace:FindFirstChild(FOLDER_NAME) then
	Workspace[FOLDER_NAME]:Destroy()
end

local root = Instance.new("Folder")
root.Name = FOLDER_NAME
root.Parent = Workspace

-- ===== Paleta Frutiger Aero =====
local LEAF   = Color3.fromRGB(96, 214, 150)
local MINT   = Color3.fromRGB(170, 240, 200)
local TEAL   = Color3.fromRGB(70, 200, 200)
local SKY    = Color3.fromRGB(130, 210, 255)
local AQUA   = Color3.fromRGB(180, 235, 245)
local WHITE  = Color3.fromRGB(255, 255, 252)
local CREAM  = Color3.fromRGB(247, 236, 208)
local SUN    = Color3.fromRGB(255, 232, 150)
local CORAL  = Color3.fromRGB(255, 150, 130)
local PINK   = Color3.fromRGB(255, 170, 210)
local VIOLET = Color3.fromRGB(190, 160, 255)

local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or root
	return f
end

local function part(parent, props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Color = WHITE
	p.Size = Vector3.new(4, 1, 4)
	p.Position = Vector3.new(0, 0, 0)
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = parent
	return p
end

local function disc(parent, name, pos, radius, height, color, material, transparency)
	return part(parent, {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height or 1, radius * 2, radius * 2),
		Position = pos,
		Orientation = Vector3.new(0, 0, 90),
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		Transparency = transparency or 0,
	})
end

local function ball(parent, name, pos, diameter, color, material, transparency, reflectance)
	return part(parent, {
		Name = name,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(diameter, diameter, diameter),
		Position = pos,
		Color = color,
		Material = material or Enum.Material.Glass,
		Transparency = transparency or 0.4,
		Reflectance = reflectance or 0.1,
		CanCollide = material ~= Enum.Material.Glass,
	})
end

local function cylinderPost(parent, name, pos, height, diameter, color, material)
	return part(parent, {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, diameter, diameter),
		Position = pos,
		Orientation = Vector3.new(0, 0, 90),
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
	})
end

-- ===== Iluminação suave (só se ainda não houver os efeitos BubbleSoft) =====
if not Lighting:FindFirstChild("BubbleSoftAtmosphere") and not Lighting:FindFirstChild("AeroProtoAtmosphere") then
	local atmo = Instance.new("Atmosphere")
	atmo.Name = "AeroProtoAtmosphere"
	atmo.Density = 0.25
	atmo.Offset = 0.15
	atmo.Color = Color3.fromRGB(210, 240, 250)
	atmo.Decay = Color3.fromRGB(100, 160, 200)
	atmo.Glare = 0.4
	atmo.Haze = 1.2
	atmo.Parent = Lighting
end

-- =====================================================================
-- CHÃO DA PRAÇA
-- =====================================================================
local ground = folder("Ground")

disc(ground, "Ilha_Relva", Vector3.new(0, -1.6, 0), 120, 2, LEAF, Enum.Material.Grass)
disc(ground, "Praia_Creme", Vector3.new(0, -1.8, 0), 128, 2, CREAM, Enum.Material.Sand)
disc(ground, "Passeio_Aqua", Vector3.new(0, -0.4, 0), 58, 2, AQUA, Enum.Material.SmoothPlastic)
disc(ground, "Praca_Branca", Vector3.new(0, -0.1, 0), 50, 2, WHITE, Enum.Material.SmoothPlastic)
disc(ground, "Anel_Teal", Vector3.new(0, 0.02, 0), 56, 0.15, TEAL, Enum.Material.Neon, 0.2)
disc(ground, "Anel_Mint", Vector3.new(0, 0.05, 0), 34, 0.12, MINT, Enum.Material.Neon, 0.35)

-- Caminho principal para o portal (norte) e para o spawn (sul)
local pathNorth = part(ground, {
	Name = "Caminho_Portal",
	Size = Vector3.new(12, 0.3, 44),
	Position = Vector3.new(0, 0.05, -72),
	Color = CREAM,
})
local pathSouth = part(ground, {
	Name = "Caminho_Spawn",
	Size = Vector3.new(10, 0.3, 14),
	Position = Vector3.new(0, 0.05, 54),
	Color = CREAM,
})

-- =====================================================================
-- CENTRO: PISCINA + CÚPULA DE VIDRO + FONTE DE BOLHAS
-- =====================================================================
local center = folder("Centro")
disc(center, "Piscina", Vector3.new(0, 0.35, 0), 16, 0.6, SKY, Enum.Material.Glass, 0.35).CanCollide = false
disc(center, "Piscina_Aro_Neon", Vector3.new(0, 0.45, 0), 16.6, 0.25, TEAL, Enum.Material.Neon, 0.1).CanCollide = false
disc(center, "Piscina_Fundo", Vector3.new(0, 0.1, 0), 15.8, 0.2, SKY, Enum.Material.SmoothPlastic)

local dome = ball(center, "Cupula_Vidro", Vector3.new(0, 12, 0), 26, AQUA, Enum.Material.Glass, 0.55, 0.25)
dome.CanCollide = false
disc(center, "Cupula_Base_Neon", Vector3.new(0, 1.0, 0), 13.4, 0.3, TEAL, Enum.Material.Neon, 0.05).CanCollide = false

local domeLight = Instance.new("PointLight")
domeLight.Color = TEAL
domeLight.Range = 60
domeLight.Brightness = 2
domeLight.Parent = dome

-- Bolhas dentro da fonte
for i = 1, 10 do
	local a = (i / 10) * math.pi * 2
	local r = 2 + (i % 3) * 2.2
	local b = ball(center, "Fonte_Bolha" .. i, Vector3.new(math.cos(a) * r, 2 + (i % 4) * 1.8, math.sin(a) * r), 1.2 + (i % 3) * 0.6, i % 2 == 0 and WHITE or MINT, Enum.Material.Glass, 0.3, 0.3)
	b.CanCollide = false
end

-- =====================================================================
-- SPAWN (SUL)
-- =====================================================================
local spawnFolder = folder("Spawn")
disc(spawnFolder, "Deck_Madeira", Vector3.new(0, 0.15, 46), 9, 0.5, CREAM, Enum.Material.WoodPlanks)
disc(spawnFolder, "Deck_Anel", Vector3.new(0, 0.42, 46), 9.3, 0.2, TEAL, Enum.Material.Neon, 0.25)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Spawn_Principal"
spawn.Anchored = true
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(0, 0.9, 46)
spawn.Color = WHITE
spawn.Material = Enum.Material.SmoothPlastic
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.Duration = 0
spawn.Parent = spawnFolder
spawn:SetAttribute("NorthFacing", true)

-- =====================================================================
-- QUIOSQUES (5 lojas em arco a norte)
-- =====================================================================
local shops = folder("Lojas")
local SHOP_DEFS = {
	{ name = "Varinhas & Melhorias", subtitle = "Upgrades da varinha", color = TEAL,   angle = 210 },
	{ name = "Varinhas dos Pets",    subtitle = "16 varinhas tematicas", color = MINT,  angle = 240 },
	{ name = "Protecoes da Casa",    subtitle = "Escudo, alarme, fechadura", color = CORAL, angle = 270 },
	{ name = "Loja da Casa",         subtitle = "Expansoes e decoracao", color = SUN,  angle = 300 },
	{ name = "Mercado de Bolhas",    subtitle = "Vender pets", color = VIOLET, angle = 330 },
}

local SHOP_RADIUS = 44

local function makeShop(def, index)
	local a = math.rad(def.angle)
	local pos = Vector3.new(math.cos(a) * SHOP_RADIUS, 0, math.sin(a) * SHOP_RADIUS)
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0)) -- frente (-Z) virada para o centro
	local model = Instance.new("Model")
	model.Name = "Loja_" .. index .. "_" .. def.name:gsub("[^%w]+", "_")
	model.Parent = shops

	local function localPart(name, size, offset, color, material, opts)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = cf * CFrame.new(offset)
		if opts then
			for k, v in pairs(opts) do p[k] = v end
		end
		p.Parent = model
		return p
	end

	-- base circular + tapete colorido
	local base = localPart("Base", Vector3.new(1, 15, 15), Vector3.new(0, 0.5, 0), WHITE, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Orientation = Vector3.new(0, 0, 90) })
	local floor = localPart("Piso", Vector3.new(0.12, 12, 12), Vector3.new(0, 1.1, 0), def.color, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Orientation = Vector3.new(0, 0, 90) })
	floor.CanCollide = false

	-- 4 postes
	for _, off in ipairs({ Vector3.new(-4.6, 5, -4.6), Vector3.new(4.6, 5, -4.6), Vector3.new(-4.6, 5, 4.6), Vector3.new(4.6, 5, 4.6) }) do
		localPart("Poste", Vector3.new(0.8, 8, 0.8), off, WHITE, Enum.Material.SmoothPlastic)
	end

	-- balcão (à frente, virado ao centro = -Z local)
	localPart("Balcao", Vector3.new(8.5, 2.2, 1.6), Vector3.new(0, 2.2, -4.0), CREAM, Enum.Material.SmoothPlastic)
	localPart("Balcao_Topo", Vector3.new(9.0, 0.35, 2.0), Vector3.new(0, 3.4, -4.0), def.color, Enum.Material.SmoothPlastic)

	-- cúpula de vidro
	local domeP = localPart("Cupula", Vector3.new(11, 11, 11), Vector3.new(0, 9.0, 0), AQUA, Enum.Material.Glass, { Shape = Enum.PartType.Ball, Transparency = 0.55, Reflectance = 0.25, CanCollide = false })

	-- anel neon no topo
	local ring = localPart("Anel_Neon", Vector3.new(0.4, 13, 13), Vector3.new(0, 8.6, 0), def.color, Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, Orientation = Vector3.new(0, 0, 90), Transparency = 0.15, CanCollide = false })

	-- placa com nome (Front = -Z local, virada ao centro)
	local sign = localPart("Placa", Vector3.new(10, 2.6, 0.4), Vector3.new(0, 14.6, -2.8), WHITE, Enum.Material.SmoothPlastic)

	local sg = Instance.new("SurfaceGui")
	sg.Name = "PlacaGui"
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(500, 130)
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	sg.Parent = sign

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = def.color
	bg.BackgroundTransparency = 0.08
	bg.BorderSizePixel = 0
	bg.Parent = sg
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 26)
	corner.Parent = bg

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromScale(0, 0.06)
	title.Size = UDim2.fromScale(1, 0.56)
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(30, 80, 90)
	title.Text = def.name
	title.Parent = bg
	local lim = Instance.new("UITextSizeConstraint")
	lim.MaxTextSize = 30
	lim.Parent = title

	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromScale(0, 0.6)
	sub.Size = UDim2.fromScale(1, 0.32)
	sub.Font = Enum.Font.FredokaOne
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(60, 110, 120)
	sub.Text = def.subtitle
	sub.Parent = bg
	local lim2 = Instance.new("UITextSizeConstraint")
	lim2.MaxTextSize = 15
	lim2.Parent = sub

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Abrir"
	prompt.ObjectText = def.name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.Parent = sign

	local light = Instance.new("PointLight")
	light.Color = def.color
	light.Range = 18
	light.Brightness = 1.2
	light.Parent = domeP

	return model
end

for i, def in ipairs(SHOP_DEFS) do
	makeShop(def, i)
end

-- =====================================================================
-- JARDIM DE BOLHAS (árvores-bolha, bancos, lâmpadas)
-- =====================================================================
local garden = folder("Jardim")

local function bubbleTree(pos, scale, hue)
	scale = scale or 1
	local model = Instance.new("Model")
	model.Name = "Arvore_Bolha"
	model.Parent = garden

	local trunk = cylinderPost(model, "Tronco", pos + Vector3.new(0, 4 * scale, 0), 8 * scale, 1.6 * scale, WHITE, Enum.Material.SmoothPlastic)
	trunk.Parent = model

	local palette = hue or { MINT, LEAF, TEAL, AQUA }
	for i = 1, 4 do
		local a = (i / 4) * math.pi * 2
		local r = (i == 4) and 0 or 2.2 * scale
		local p = pos + Vector3.new(math.cos(a) * r, (8 + (i % 2) * 2) * scale, math.sin(a) * r)
		ball(model, "Copa" .. i, p, (5.4 - (i == 4 and 0 or 0.6)) * scale, palette[((i - 1) % #palette) + 1], i % 2 == 0 and Enum.Material.Neon or Enum.Material.Glass, i % 2 == 0 and 0.25 or 0.4, 0.2).CanCollide = false
	end
	return model
end

local TREE_SPOTS = {
	{ Vector3.new(-64, 0.2, -14), 1.25 }, { Vector3.new(64, 0.2, -14), 1.25 },
	{ Vector3.new(-72, 0.2, 30), 1.1 },  { Vector3.new(72, 0.2, 30), 1.1 },
	{ Vector3.new(-52, 0.2, 66), 1.0 },  { Vector3.new(52, 0.2, 66), 1.0 },
	{ Vector3.new(-86, 0.2, -50), 1.35 }, { Vector3.new(86, 0.2, -50), 1.35 },
	{ Vector3.new(-30, 0.2, 82), 0.95 }, { Vector3.new(30, 0.2, 82), 0.95 },
	{ Vector3.new(-78, 0.2, 58), 1.15 }, { Vector3.new(78, 0.2, 58), 1.15 },
}
for i, spot in ipairs(TREE_SPOTS) do
	bubbleTree(spot[1], spot[2], i % 2 == 0 and { MINT, AQUA, SKY, LEAF } or { LEAF, MINT, TEAL, AQUA })
end

-- Bancos curvos simples
local function bench(pos, yaw)
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	local m = Instance.new("Model")
	m.Name = "Banco"
	m.Parent = garden
	local seat = Instance.new("Part")
	seat.Name = "Assento"
	seat.Anchored = true
	seat.Size = Vector3.new(6, 0.5, 2)
	seat.Color = CREAM
	seat.Material = Enum.Material.SmoothPlastic
	seat.CFrame = cf * CFrame.new(0, 1.2, 0)
	seat.Parent = m
	local back = Instance.new("Part")
	back.Name = "Encosto"
	back.Anchored = true
	back.Size = Vector3.new(6, 1.6, 0.4)
	back.Color = MINT
	back.Material = Enum.Material.SmoothPlastic
	back.CFrame = cf * CFrame.new(0, 2.2, 0.8) * CFrame.Angles(math.rad(-12), 0, 0)
	back.Parent = m
end

for _, p in ipairs({
	{ Vector3.new(-22, 0.1, 30), 20 }, { Vector3.new(22, 0.1, 30), -20 },
	{ Vector3.new(-30, 0.1, -20), 60 }, { Vector3.new(30, 0.1, -20), -60 },
}) do
	bench(p[1], p[2])
end

-- Lâmpadas poste ao longo dos caminhos
local function lamp(pos)
	local m = Instance.new("Model")
	m.Name = "Lampara"
	m.Parent = garden
	cylinderPost(m, "Poste", pos + Vector3.new(0, 3.5, 0), 7, 0.5, WHITE, Enum.Material.SmoothPlastic)
	local bulb = ball(m, "Luz", pos + Vector3.new(0, 7.6, 0), 1.5, SUN, Enum.Material.Neon, 0.05, 0)
	bulb.CanCollide = false
	local l = Instance.new("PointLight")
	l.Color = SUN
	l.Range = 22
	l.Brightness = 2.2
	l.Parent = bulb
end

for _, p in ipairs({
	Vector3.new(-7.5, 0.1, -64), Vector3.new(7.5, 0.1, -64),
	Vector3.new(-7, 0.1, -86), Vector3.new(7, 0.1, -86),
	Vector3.new(-6.5, 0.1, 52), Vector3.new(6.5, 0.1, 52),
}) do
	lamp(p)
end

-- =====================================================================
-- ESTAÇÃO DA VILA (PORTAL, NORTE)
-- =====================================================================
local portal = folder("PortalVila")
local portalPos = Vector3.new(0, 0, -94)
disc(portal, "Tapete_Teleporte", portalPos + Vector3.new(0, 0.35, 0), 7, 0.5, TEAL, Enum.Material.Neon, 0.25)
disc(portal, "Tapete_Centro", portalPos + Vector3.new(0, 0.5, 0), 5.5, 0.3, AQUA, Enum.Material.Glass, 0.3).CanCollide = false
cylinderPost(portal, "Arco_Esquerdo", portalPos + Vector3.new(-6.5, 6, 0), 12, 1.2, WHITE, Enum.Material.SmoothPlastic)
cylinderPost(portal, "Arco_Direito", portalPos + Vector3.new(6.5, 6, 0), 12, 1.2, WHITE, Enum.Material.SmoothPlastic)
local arch = ball(portal, "Arco_Topo", portalPos + Vector3.new(0, 12.5, 0), 10, AQUA, Enum.Material.Glass, 0.5, 0.25)
arch.CanCollide = false
local archGlow = ball(portal, "Arco_Neon", portalPos + Vector3.new(0, 12.5, 0), 3.5, TEAL, Enum.Material.Neon, 0.1, 0)
archGlow.CanCollide = false

local portalSign = part(portal, {
	Name = "Placa_Portal",
	Size = Vector3.new(14, 3.2, 0.4),
	CFrame = CFrame.lookAt(portalPos + Vector3.new(0, 15.5, 1.5), portalPos + Vector3.new(0, 15.5, 30)),
	Color = WHITE,
})
local psg = Instance.new("SurfaceGui")
psg.Face = Enum.NormalId.Front
psg.CanvasSize = Vector2.new(700, 160)
psg.PixelsPerStud = 50
psg.Parent = portalSign
local ptitle = Instance.new("TextLabel")
ptitle.BackgroundTransparency = 1
ptitle.Size = UDim2.fromScale(1, 1)
ptitle.Font = Enum.Font.FredokaOne
ptitle.TextScaled = true
ptitle.TextColor3 = Color3.fromRGB(30, 90, 100)
ptitle.Text = "VILA DAS BOLHAS  →"
ptitle.Parent = psg
local pLim = Instance.new("UITextSizeConstraint")
pLim.MaxTextSize = 48
pLim.Parent = ptitle

local portalPrompt = Instance.new("ProximityPrompt")
portalPrompt.ActionText = "Viajar para a Vila"
portalPrompt.ObjectText = "Portal da Vila"
portalPrompt.HoldDuration = 0.6
portalPrompt.MaxActivationDistance = 10
portalPrompt.Parent = portalSign

-- =====================================================================
-- BOLHAS AMBIENTE (animadas por um Script simples)
-- =====================================================================
local ambient = folder("AmbientBubbles")
local ambientScript = Instance.new("Script")
ambientScript.Name = "AnimarBolhas"
ambientScript.Parent = ambient
ambientScript.Source = [[
local RunService = game:GetService("RunService")
local folder = script.Parent
local bubbles = {}
local rng = Random.new()
for _, b in ipairs(folder:GetChildren()) do
	if b:IsA("BasePart") then
		table.insert(bubbles, { part = b, base = b.Position, speed = rng:NextNumber(0.5, 1.2), phase = rng:NextNumber(0, math.pi * 2), sway = rng:NextNumber(0.5, 2.5) })
	end
end
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for _, b in ipairs(bubbles) do
		local bob = math.sin(t * b.speed + b.phase) * 2.5
		local sx = math.sin(t * b.speed * 0.7 + b.phase) * b.sway
		b.part.Position = b.base + Vector3.new(sx, bob, 0)
	end
end)
]]

for i = 1, 22 do
	local a = (i / 22) * math.pi * 2
	local r = 20 + (i % 5) * 16
	local h = 8 + (i % 6) * 5
	local d = 1.4 + (i % 4) * 1.1
	local p = ball(ambient, "Bolha_Ambiente" .. i, Vector3.new(math.cos(a) * r, h, math.sin(a) * r), d, i % 3 == 0 and MINT or WHITE, Enum.Material.Glass, 0.7, 0.2)
	p.CanCollide = false
	p.CastShadow = false
end

print("[AeroLobby_Proto] Praça gerada: " .. #root:GetDescendants() .. " instâncias em Workspace." .. FOLDER_NAME)
