ão (0 = a direito para fora, 90 = vertical para cima)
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
local settled = false -- true quando a palhinha j