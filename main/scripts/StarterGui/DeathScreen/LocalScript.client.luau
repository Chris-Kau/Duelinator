local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local deathScreen = playerGui:WaitForChild("DeathScreen")
local frame = deathScreen:WaitForChild("DeathFrame")
local textLabel = frame:WaitForChild("TextLabel")

frame.Size = UDim2.new(1, 0, 1, 0)
frame.Position = UDim2.new(0, 0, 0, 0)
frame.AnchorPoint = Vector2.new(0, 0)

frame.Visible = false
frame.BackgroundTransparency = 1
textLabel.Visible = false

local fadeOutInfo = TweenInfo.new(0.75, Enum.EasingStyle.Linear)

local function setupCharacter(character)
	local hum = character:WaitForChild("Humanoid")

	-- On respawn: remove text first, then fade black out
	textLabel.Visible = false
	frame.Visible = true
	frame.BackgroundTransparency = 0

	local fadeOut = TweenService:Create(frame, fadeOutInfo, {
		BackgroundTransparency = 1
	})
	fadeOut:Play()
	fadeOut.Completed:Wait()

	frame.Visible = false
end

local function onCharacterAdded(character)
	setupCharacter(character)

	local hum = character:WaitForChild("Humanoid")
	hum.Died:Connect(function()
		-- On death: instantly black, instantly show text
		frame.Visible = true
		frame.BackgroundTransparency = 0
		textLabel.Visible = true
	end)
end

if player.Character then
	onCharacterAdded(player.Character)
end

player.CharacterAdded:Connect(onCharacterAdded)