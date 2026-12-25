ão (aba cheia)
local states = {}            -- [petId] = { pos, vel, phase }
local bubbles = {}           -- bolhas da aba atual
local tabButtons = {}
local currentSellPrice = 0
local swapNewPrice = 0
local swapHasSelection = false

-- bot