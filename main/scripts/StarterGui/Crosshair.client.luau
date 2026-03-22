local player = game.Players.LocalPlayer
local Mouse = game.Players.LocalPlayer:GetMouse()
Mouse.Icon = "rbxassetid://117431027"

local function hookCharacter(char)
	local hum = char:WaitForChild("Humanoid")

	hum.Died:Connect(function()
		Mouse.Icon = "" -- hide crosshair
	end)
end

if player.Character then
	hookCharacter(player.Character)
end

player.CharacterAdded:Connect(function(char)
	Mouse.Icon = "rbxassetid://117431027" -- restore on respawn
	hookCharacter(char)
end)