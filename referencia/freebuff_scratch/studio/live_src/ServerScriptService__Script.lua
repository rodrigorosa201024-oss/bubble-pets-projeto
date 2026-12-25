-- GenerateLobby: constrói a praça central estilo Frutiger Aero
-- Corre uma vez. Para reconstruir, apaga a pasta "GeneratedLobby" em Workspace primeiro.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

if Workspace:FindFirstChild("GeneratedLobby") then
	warn("GeneratedLobby já existe — apaga-o primeiro se quiseres reconstruir.")
	return
end

local root = Instance.new("Folder")
root.Name = "GeneratedLobby"
root.Parent = Workspace

local CENTER = Vector3.new(0, 0, 0)

-- ===== Cores Frutiger Aero =====
local TEAL = Color3.fromRGB(70, 200, 200)
local SKY_BLUE = Color3.fromRGB(130, 210, 255)
local LEAF_GREEN = Color3.fromRGB(140, 220, 150)
local WHITE = Color3.fromRGB(255, 255, 255)
local GLASS_BLUE = Color3.fromRGB(180, 235, 245)

-- ===== Iluminação e atmosfera =====
Lighting.Ambient = Color3.fromRGB(180, 220, 230)
Lighting.OutdoorAmbient = Color3.fromRGB(190, 225, 235)
Lighting.Brightness = 2.5
Lighting.ClockTime = 13
Lighting.FogColor = Color3.fromRGB(200, 235, 245)
Lighting.FogStart = 300
Lighting.FogEnd = 1200

local atmosphere = Instance.new("Atmosphere")
atmosphere.Density = 0.25
atmosphere.Offset = 0.15
atmosphere.Color = Color3.fromRGB(210, 240, 250)
atmosphere.Decay = Color3.fromRGB(100, 160, 200)
atmosphere.Glare = 0.4
atmosphere.Haze = 1.2
atmosphere.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.8
bloom.Size = 24
bloom.Threshold = 1.3
bloom.Parent = Lighting

local colorCorrection = Instance.new("ColorCorrectionEffect")
colorCorrection.Brightness = 0.05
colorCorrection.Contrast = 0.1
colorCorrection.Saturation = 0.25
colorCorrection.TintColor = Color3.fromRGB(235, 250, 255)
colorCorrection.Parent = Lighting

local sky = Instance.new("Sky")
sky.SkyboxBk = "rbxasset://sky/sky512_bk.tex"
sky.SkyboxDn = "rbxasset://sky/sky512_dn.tex"
sky.SkyboxFt = "rbxasset://sky/sky512_ft.tex"
sky.SkyboxLf = "rbxasset://sky/sky512_lf.tex"
sky.SkyboxRt = "rbxasset://sky/sky512_rt.tex"
sky.SkyboxUp = "rbxasset://sky/sky512_up.tex"
sky.CelestialBodiesShown = false
sky.StarCount = 0
sky.Parent = Lighting

-- ===== Helper para criar uma Part rapidamente =====
local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = root
	return p
end

-- ===== Chão da praça (disco grande) =====
local plazaFloor = part({
	Name = "PlazaFloor",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(4, 120, 120),
	Position = CENTER,
	Orientation = Vector3.new(0, 0, 90),
	Material = Enum.Material.SmoothPlastic,
	Color = WHITE,
})

-- anel decorativo verde à volta da borda do chão
local ring = part({
	Name = "PlazaRing",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(4.2, 124, 124),
	Position = CENTER,
	Orientation = Vector3.new(0, 0, 90),
	Material = Enum.Material.Neon,
	Color = LEAF_GREEN,
	Transparency = 0.3,
})
ring.CanCollide= false

-- ===== Piscina central =====
local poolRadius = 22
local pool = part({
	Name = "CentralPool",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(2, poolRadius * 2, poolRadius * 2),
	Position = CENTER + Vector3.new(0, 2.5, 0),
	Orientation = Vector3.new(0, 0, 90),
	Material = Enum.Material.Glass,
	Color = SKY_BLUE,
	Transparency = 0.35,
})
pool.CanCollide = false

-- ===== Cúpula de vidro grande no centro =====
local dome = part({
	Name = "GlassDome",
	Shape = Enum.PartType.Ball,
	Size = Vector3.new(40, 40, 40),
	Position = CENTER + Vector3.new(0, 20, 0),
	Material = Enum.Material.Glass,
	Color = GLASS_BLUE,
	Transparency = 0.6,
	Reflectance = 0.2,
})
dome.CanCollide = false

-- anel de luz à volta da base da cúpula
local domeGlow = part({
	Name = "DomeGlow",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(1, 42, 42),
	Position = CENTER + Vector3.new(0, 3, 0),
	Orientation = Vector3.new(0, 0, 90),
	Material = Enum.Material.Neon,
	Color = TEAL,
	Transparency = 0.1,
})
domeGlow.CanCollide = false

local domeLight = Instance.new("PointLight")
domeLight.Color = TEAL
domeLight.Range = 60
domeLight.Brightness = 2
domeLight.Parent = dome

-- ===== Pilares brancos à volta da praça =====
local PILLAR_COUNT = 8
local PILLAR_RADIUS = 45
for i = 1, PILLAR_COUNT do
	local angle = (i / PILLAR_COUNT) * math.pi * 2
	local pos = CENTER + Vector3.new(math.cos(angle) * PILLAR_RADIUS, 15, math.sin(angle) * PILLAR_RADIUS)

	local pillar = part({
		Name = "Pillar" .. i,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(30, 6, 6),
		Position = pos,
		Orientation = Vector3.new(0, 0, 90),
		Material = Enum.Material.SmoothPlastic,
		Color = WHITE,
	})

	-- capitel arredondado no topo do pilar, com brilho
	part({
		Name = "PillarCap" .. i,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(8, 8, 8),
		Position = pos + Vector3.new(0, 15, 0),
		Material = Enum.Material.Neon,
		Color = TEAL,
		Transparency = 0.2,
	})
end

-- ===== Caminho a sair da praça (um exemplo, para ligares a outras zonas) =====
local pathPart = part({
	Name = "MainPath",
	Size = Vector3.new(16, 1, 80),
	Position = CENTER + Vector3.new(0, 2.6, 85),
	Material = Enum.Material.SmoothPlastic,
	Color = Color3.fromRGB(230, 245, 250),
})

-- ===== Bolhas decorativas a flutuar pelo mapa =====
local RunService = game:GetService("RunService")
local bubbleFolder = Instance.new("Folder")
bubbleFolder.Name = "AmbientBubbles"
bubbleFolder.Parent = root

local bubbles = {}
for i = 1, 40 do
	local size = math.random(2, 6)
	local b = part({
		Name = "AmbientBubble" .. i,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(size, size, size),
		Position = CENTER + Vector3.new(
			math.random(-80, 80),
			math.random(5, 50),
			math.random(-80, 80)
		),
		Material = Enum.Material.Glass,
		Color = WHITE,
		Transparency = 0.75,
		CanCollide = false,
	})
	b.Anchored = true
	b.Parent = bubbleFolder

	table.insert(bubbles, {
		part = b,
		basePos = b.Position,
		speed = math.random(50, 150) / 100,
		phase = math.random() * math.pi * 2,
	})
end

RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for _, b in ipairs(bubbles) do
		local bob = math.sin(t * b.speed + b.phase) * 3
		b.part.Position = b.basePos + Vector3.new(0, bob, 0)
	end
end)

print("GeneratedLobby criado com sucesso!")