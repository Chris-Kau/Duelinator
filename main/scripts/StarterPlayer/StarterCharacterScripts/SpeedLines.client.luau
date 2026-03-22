local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Create the ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedLines"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = player.PlayerGui

local container = Instance.new("Frame")
container.Size = UDim2.fromScale(1, 1)
container.BackgroundTransparency = 1
container.Parent = screenGui

local SPEED_THRESHOLD = 25 -- speed needed to show lines
local LINE_COUNT = 20
local lines = {}

-- Create lines
for i = 1, LINE_COUNT do
	local line = Instance.new("Frame")
	line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	line.BackgroundTransparency = 1
	line.BorderSizePixel = 0
	line.Parent = container

	-- Random angle from center pointing outward
	local angle = (i / LINE_COUNT) * math.pi * 2
	local dist = math.random(30, 45) / 100 -- how far from center (0.3-0.45)
	local length = math.random(5, 15) / 100

	line.Size = UDim2.fromScale(length, 0.001)
	line.Position = UDim2.fromScale(
		0.5 + math.cos(angle) * dist - length / 2,
		0.5 + math.sin(angle) * dist * 1.8
	)
	line.Rotation = math.deg(angle)

	lines[i] = {frame = line, angle = angle, dist = dist}
end

RunService.RenderStepped:Connect(function()
	local speed = humanoidRootPart.AssemblyLinearVelocity.Magnitude

	local alpha = math.clamp((speed - SPEED_THRESHOLD) / 30, 0, 1)

	for _, line in ipairs(lines) do
		-- Fade in/out based on speed
		line.frame.BackgroundTransparency = 1 - (alpha * math.random(60, 90) / 100)

		-- Stretch lines outward as speed increases
		local stretch = alpha * 0.08
		line.frame.Size = UDim2.fromScale(line.dist * 0.3 + stretch, 0.0015)
	end
end)