local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))
local showEvent = ReplicatedStorage:WaitForChild("BubbleShow")

showEvent.OnClientEvent:Connect(function(otherPlayer, visual)
	if typeof(otherPlayer) ~= "Instance" or not otherPlayer:IsA("Player") then return end
	if typeof(visual) ~= "string" then return end

	local character = otherPlayer.Character
	local tool = character and character:FindFirstChildWhichIsA("Tool")
	local handle = tool and tool:FindFirstChild("Handle")
	local tip = handle and handle:FindFirstChild("BubbleTip")
	if not tip then return end

	-- versão leve da bolha; os outros só ouvem um POP baixinho, sem efeitos
	BubbleFX.spawnBubble(tip, visual, BubbleFX.GROW_TIME, function(position)
		BubbleFX.playPop(position, visual, false)
	end, nil, true)
end)