ó com o painel aberto) =====
RunService.RenderStepped:Connect(function(dt)
	if not panel.Visible then return end
	dt = math.min(dt, 1 / 20)

	local size = arena.AbsoluteSize
	if size.X < 20 or size.Y < 20 then return end
	local r = BUBBLE / 2
	local t = os.clock()

	-- zona livre para as bolhas (n