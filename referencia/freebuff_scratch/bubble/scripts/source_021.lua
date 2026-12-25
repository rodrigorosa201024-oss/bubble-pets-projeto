ão
local arenaClick = Instance.new("TextButton")
arenaClick.Size = UDim2.fromScale(1, 1)
arenaClick.BackgroundTransparency = 1
arenaClick.Text = ""
arenaClick.AutoButtonColor = false
arenaClick.ZIndex = 1
arenaClick.Parent = arena

local emptyLabel = UIStyle.label(arena, {
	Size = UDim2.fromScale(1, 1), TextSize = 18, TextWrapped = true, ZIndex = 3, Text = "",
})

-- aviso do modo de troca (topo da 