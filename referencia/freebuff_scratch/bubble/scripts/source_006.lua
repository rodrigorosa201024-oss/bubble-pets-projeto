ó no teu pet)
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

-- fa