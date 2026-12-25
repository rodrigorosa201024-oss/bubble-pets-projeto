local TweenService = game:GetService("TweenService")

local UIStyle = {}

UIStyle.Font = Enum.Font.FredokaOne

UIStyle.Colors = {
	Aqua = Color3.fromRGB(95, 220, 255),
	Blue = Color3.fromRGB(45, 140, 255),
	Ocean = Color3.fromRGB(28, 88, 215),
	Deep = Color3.fromRGB(16, 40, 105),   -- contorno do texto
	Foam = Color3.fromRGB(255, 255, 255),
	Pink = Color3.fromRGB(255, 120, 205),
	Violet = Color3.fromRGB(150, 110, 255),
	Sun = Color3.fromRGB(255, 214, 64),
	Orange = Color3.fromRGB(255, 160, 50),
	Mint = Color3.fromRGB(55, 215, 150),
	Coral = Color3.fromRGB(255, 95, 115),
}
local C = UIStyle.Colors

function UIStyle.lighten(color, amount)
	return color:Lerp(C.Foam, amount)
end

function UIStyle.darken(color, amount)
	return color:Lerp(C.Deep, amount)
end

-- radius: UDim ou n