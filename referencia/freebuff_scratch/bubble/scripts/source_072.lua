á o efeito de "notas")
local STYLES = {
	Common    = { color = Color3.fromRGB(235, 245, 255), size = 1.2, inside = 0,  sparkle = false, burst = 6,  flash = 0,   screenFlash = 0,    fov = 0,  arp = { 1 } },
	Uncommon  = { color = Color3.fromRGB(80, 160, 255),  size = 1.35, inside = 2, sparkle = false, burst = 9,  flash = 0,   screenFlash = 0,    fov = 0,  arp = { 1.12 } },
	Rare      = { color = Color3.fromRGB(150, 80, 255),  size = 1.5, inside = 4,  sparkle = false, burst = 12, flash = 1.5, screenFlash = 0.15, fov = 0,  arp = { 1, 1.25 } },
	Epic      = { color = Color3.fromRGB(255, 80, 200),  size = 1.7, inside = 6,  sparkle = true,  burst = 15, flash = 2.5, screenFlash = 0.25, fov = 0,  arp = { 1, 1.25, 1.5 } },
	Legendary = { color = Color3.fromRGB(255, 200, 40),  size = 1.9, inside = 8,  sparkle = true,  burst = 19, flash = 4,   screenFlash = 0.4,  fov = 6,  arp = { 1, 1.25, 1.5, 2 } },
	Mythic    = { color = Color3.fromRGB(255, 255, 255), size = 2.2, inside = 10, sparkle = true,  burst = 24, flash = 6,   screenFlash = 0.55, fov = 10, arp = { 0.8, 1, 1.25, 1.5, 2 }, rainbow = true },
}

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 70)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 230, 130)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 160, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 100, 255)),
})

local function getStyle(rarityName)
	return STYLES[rarityName] or STYLES.Common
end

local function hueColor(speed, offset)
	return Color3.fromHSV((os.clock() * speed + (offset or 0)) % 1, 0.5, 1)
end

local function colorFor(style)
	if style.rainbow then
		return hueColor(0.7)
	end
	return style.color
end

local function sequenceFor(style)
	return style.rainbow and RAINBOW or ColorSequence.new(style.color)
end

local function newBall(size, color, transparency, material)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Material = material or Enum.Material.Glass
	p.Size = Vector3.new(size, size, size)
	p.Color = color
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

-- ===== Bolha grande =====
-- Cria a bolha presa 