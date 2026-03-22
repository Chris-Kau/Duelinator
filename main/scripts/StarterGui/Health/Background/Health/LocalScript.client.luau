local player = game.Players.LocalPlayer
local healthBar = script.Parent
local TS = game:GetService("TweenService")
local textRef = healthBar.Parent:WaitForChild("TextLabel")

local function CharacterRespawned(Character)	
	local Humanoid = Character:WaitForChild("Humanoid")
	local oldHealth = Humanoid.Health
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential)
	textRef.Text = math.floor(Humanoid.Health) .. " / " .. math.floor(Humanoid.MaxHealth)
	Humanoid.HealthChanged:Connect(function(newHealth)
		local healthDifference = newHealth - oldHealth
		local goalSize = UDim2.new(newHealth / 100, 0, 1, 0)
		local tween = TS:Create(healthBar, tweenInfo, {Size = goalSize})
		tween:Play()
		textRef.Text = math.floor(newHealth) .. " / " .. math.floor(Humanoid.MaxHealth)
		oldHealth = newHealth
	end)
end

if player.Character then
	CharacterRespawned(player.Character)
end

player.CharacterAdded:Connect(CharacterRespawned)