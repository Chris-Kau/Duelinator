local TS = game:GetService("TweenService")
local bindables = game:GetService("ReplicatedStorage"):WaitForChild("BindableEvents")

local DashFillEvent = bindables:WaitForChild("DashCooldownFillUI")
local DashDrainEvent = bindables:WaitForChild("DashCooldownDrainUI")

local overlay = script.Parent.Parent:WaitForChild("CooldownOverlay")

local empty = UDim2.new(1, 0, 0, 0)
local full = UDim2.new(1, 0, 1, 0)

local currentTween

overlay.AnchorPoint = Vector2.new(0, 0)
overlay.Position = UDim2.new(0, 0, 0, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.4
overlay.BorderSizePixel = 0
overlay.Size = empty

DashFillEvent.Event:Connect(function()
	if currentTween then
		currentTween:Cancel()
		currentTween = nil
	end

	overlay.Size = full
	overlay.BackgroundTransparency = 0.4
end)

DashDrainEvent.Event:Connect(function(cooldownTime)
	if currentTween then
		currentTween:Cancel()
		currentTween = nil
	end

	currentTween = TS:Create(overlay, TweenInfo.new(cooldownTime, Enum.EasingStyle.Linear), {
		Size = empty
	})

	currentTween:Play()

	currentTween.Completed:Once(function()
		currentTween = nil
	end)
end)