local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local BubbleFX = {}

BubbleFX.GROW_TIME = 1.2 -- segundos que a bolha demora a crescer (cliente e servidor usam este valor)
BubbleFX.lastPop = nil   -- { position, time } do 