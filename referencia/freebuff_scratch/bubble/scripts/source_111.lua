local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local store = DataStoreService:GetDataStore("PlayerData_v2")

local MAX_PER_RARITY = 5
local AUTOSAVE_INTERVAL = 60

local PlayerData = {}
local profiles = {} -- [player] = { pets = {{id=, name=}}, nextId = n, coins = n, canSave = bool }

local function keyFor(player)
	return "Player_" .. player.UserId
end

-- Publica os dados no jogador (o cliente s