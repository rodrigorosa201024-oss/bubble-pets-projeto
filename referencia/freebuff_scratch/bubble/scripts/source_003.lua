local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PetUtil = require(ReplicatedStorage:WaitForChild("PetUtil"))
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")

local localPlayer = Players.LocalPlayer

-- X = lado, Y = altura, Z = para tr