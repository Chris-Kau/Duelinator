local TS = game:GetService("TweenService")
local GrappleEvent = game:GetService("ReplicatedStorage")
	:WaitForChild("BindableEvents")
	:WaitForChild("GrappleCooldownUI")
local GroundStateEvent = game:GetService("ReplicatedStorage")
	:WaitForChild("BindableEvents")
	:WaitForChild("GrappleGroundState")

local overlay = script.Parent.Parent:WaitForChild("CooldownOverlay")
local empty = UDim2.new(1, 0, 0, 0)
local full = UDim2.new(1, 0, 1, 0)
local currentTween = nil
local pendingCooldown = nil

overlay.AnchorPoint = Vector2.new(0, 0)
overlay.Position = UDim2.new(0, 0, 0, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.4
overlay.BorderSizePixel = 0
overlay.Size = empty

GrappleEvent.Event:Connect(function(cooldownTime)
	pendingCooldown = cooldownTime
	overlay.Size = full
	overlay.BackgroundTransparency = 0.4
	overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
end)

GroundStateEvent.Event:Connect(function(onGround)
	if onGround and pendingCooldown then
		local cooldownTime = pendingCooldown
		pendingCooldown = nil

		if currentTween then
			currentTween:Cancel()
			currentTween = nil
		end
		
		overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		overlay.Size = full
		overlay.BackgroundTransparency = 0.4
		currentTween = TS:Create(
			overlay,
			TweenInfo.new(cooldownTime, Enum.EasingStyle.Linear),
			{ Size = empty }
		)
		currentTween:Play()
		currentTween.Completed:Once(function()
			currentTween = nil
			overlay.Size = empty
		end)
	end
end)