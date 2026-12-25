local tool = script.Parent
local handle = tool:WaitForChild("Handle")
local tip = handle:WaitForChild("BubbleTip")

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))
local BlowConfig = require(ReplicatedStorage:WaitForChild("BlowConfig"))
local PrecisionUI = require(ReplicatedStorage:WaitForChild("PrecisionUI"))
local prepareFunction = ReplicatedStorage:WaitForChild("BubblePrepare")
local releaseFunction = ReplicatedStorage:WaitForChild("BubbleRelease")

-- ID da anima