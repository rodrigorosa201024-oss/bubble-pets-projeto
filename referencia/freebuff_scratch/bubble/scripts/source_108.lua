ónus e recompensas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))

local BlowConfig = {}

-- ===== Bolha (segurar para encher, largar para rebentar) =====
BlowConfig.GROW_TIME = BubbleFX.GROW_TIME -- segundos at