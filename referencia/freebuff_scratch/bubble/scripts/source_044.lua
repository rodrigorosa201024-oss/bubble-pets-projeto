local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local UIStyle = require(ReplicatedStorage:WaitForChild("UIStyle"))
local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))
local coinBubblesEvent = ReplicatedStorage:WaitForChild("CoinBubbles")
local collectEvent = ReplicatedStorage:WaitForChild("CollectCoinBubble")
local coinEvent = ReplicatedStorage:WaitForChild("CoinReward")

local C = UIStyle.Colors
local WHITE = Color3.new(1, 1, 1)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local rng = Random.new()
local COLLECT_SOUND = "rbxassetid://1289263994"
local MAX_ACTIVE = 40 -- m