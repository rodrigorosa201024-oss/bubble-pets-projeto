á equipada:
-- show() ao equipar, hide() ao largar, beginSession(config) ao PREMIR
-- (a bolha cresce enquanto se segura), endSession() ao LARGAR,
-- showResult(quality) para o feedback depois do servidor responder.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UIStyle = require(script.Parent:WaitForChild("UIStyle"))
local BlowConfig = require(script.Parent:WaitForChild("BlowConfig"))

local C = UIStyle.Colors
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local PrecisionUI = {}

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "PrecisionBar"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local card = UIStyle.panel(gui, {
	top = C.Aqua, bottom = C.Blue, radius = 24, border = 4,
	anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -96), size = UDim2.fromOffset(500, 96),
})
card.Visible = false
UIStyle.gloss(card)

local hint = UIStyle.label(card, {
	Position = UDim2.new(0, 14, 0, 4), Size = UDim2.new(1, -124, 0, 22),
	TextSize = 16, Text = "Hold to blow, release in the zone!",
	TextXAlignment = Enum.TextXAlignment.Left,
})

-- p