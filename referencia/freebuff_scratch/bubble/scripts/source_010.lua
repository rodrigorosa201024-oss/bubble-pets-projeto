local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local UIStyle = require(ReplicatedStorage:WaitForChild("UIStyle"))
local PetUtil = require(ReplicatedStorage:WaitForChild("PetUtil"))
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local equipEvent = ReplicatedStorage:WaitForChild("EquipPet")
local unequipEvent = ReplicatedStorage:WaitForChild("UnequipPet")
local rewardEvent = ReplicatedStorage:WaitForChild("PetReward")
local sellEvent = ReplicatedStorage:WaitForChild("SellPet")
local resolveSwapEvent = ReplicatedStorage:WaitForChild("ResolveSwap")
local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")

local C = UIStyle.Colors
local WHITE = Color3.new(1, 1, 1)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local PER_TAB = 5
local BUBBLE = 96
local SPEED_MIN, SPEED_MAX = 22, 48
local CARD_RESERVE = 136   -- espa