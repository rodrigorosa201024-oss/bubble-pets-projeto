ão centralizados no BlowConfig (ReplicatedStorage).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local HttpService = game:GetService("HttpService")

local PlayerData = require(ServerScriptService:WaitForChild("PlayerData"))
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local BlowConfig = require(ReplicatedStorage:WaitForChild("BlowConfig"))

local equipEvent = ReplicatedStorage:WaitForChild("EquipPet")
local unequipEvent = ReplicatedStorage:WaitForChild("UnequipPet")
local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")

-- Todos os ajustes de equil