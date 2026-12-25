ó para quem soprou (efeitos locais).
function BubbleFX.playPop(position, rarityName, isOwner)
	local style = getStyle(rarityName)

	if isOwner then
		BubbleFX.lastPop = { position = position, time = os.clock() }
	end

	local anchor = Instance.new("Part")
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Position = position
	anchor.Parent = workspace
	Debris:AddItem(anchor, 3)

	-- sons: o dono ouve todas as notas, os outros s