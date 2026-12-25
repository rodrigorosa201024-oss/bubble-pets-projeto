ão mais leve).
function BubbleFX.spawnBubble(tip, rarityName, growTime, onDone, onCancel, isViewer)
	local style = getStyle(rarityName)
	local handle = tip.Parent
	local camera = workspace.CurrentCamera

	local container = Instance.new("Folder")
	container.Name = "BubbleVisual"
	container.Parent = workspace

	-- casca de vidro
	local shell = newBall(0.05, colorFor(style), 0.72, Enum.Material.Glass)
	shell.Reflectance = 0.1
	shell.Parent = container

	-- pel