água" onde as bolhas flutuam
local arena = Instance.new("Frame")
arena.Position = UDim2.fromOffset(10, 88)
arena.Size = UDim2.new(1, -20, 1, -98)
arena.BackgroundColor3 = WHITE
arena.BorderSizePixel = 0
arena.ClipsDescendants = true
arena.Parent = panel
UIStyle.corner(arena, 20)
UIStyle.gradient(arena, Color3.fromRGB(70, 175, 255), Color3.fromRGB(28, 88, 215), 90)
UIStyle.stroke(arena, WHITE, 3, 0.4)

-- tocar no fundo vazio tira a sele