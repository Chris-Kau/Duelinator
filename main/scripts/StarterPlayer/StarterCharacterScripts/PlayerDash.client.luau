 local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

-- Create attachments
local att0 = Instance.new("Attachment")
att0.Name = "DashTrail_Att0"
att0.Parent = hrp
att0.Position = Vector3.new(0, 0.5, 0)

local att1 = Instance.new("Attachment")
att1.Name = "DashTrail_Att1"
att1.Parent = hrp
att1.Position = Vector3.new(0, -0.5, 0)

-- Create trail
local trail = Instance.new("Trail")
trail.Attachment0 = att0
trail.Attachment1 = att1
trail.Lifetime = 1.5 -- how long the trail lingers
trail.MinLength = 0.1
trail.Enabled = false
trail.Parent = hrp

-- Optional styling
trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
trail.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.2),
	NumberSequenceKeypoint.new(1, 1)
})

local UIS = game:GetService("UserInputService")
local camera = workspace.CurrentCamera

local bindables = game:GetService("ReplicatedStorage"):WaitForChild("BindableEvents")
local DashFillEvent = bindables:WaitForChild("DashCooldownFillUI")
local DashDrainEvent = bindables:WaitForChild("DashCooldownDrainUI")
local equipKatanaEvent = bindables:WaitForChild("EquipKatana")

local onCooldown = false
local cooldown = 1
local dashAmt = 150
local waitingToLand = false
local isEquipped = false

local function startCooldown()
	DashDrainEvent:Fire(cooldown)
	task.delay(cooldown, function()
		onCooldown = false
	end)
end

local function isGrounded()
	return humanoid.FloorMaterial ~= Enum.Material.Air
end

local function dash()
	local lookVector = camera.CFrame.LookVector.Unit
	local startedGrounded = isGrounded()

	-- turn on trail
	trail.Enabled = true

	-- darken immediately on any dash
	DashFillEvent:Fire()

	if startedGrounded then
		startCooldown()
	else
		waitingToLand = true
	end

	hrp.AssemblyLinearVelocity = lookVector * dashAmt

	-- turn off trail shortly after
	task.delay(0.5, function()
		trail.Enabled = false
	end)
end

humanoid.StateChanged:Connect(function(_, newState)
	if waitingToLand and (newState == Enum.HumanoidStateType.Landed or humanoid.FloorMaterial ~= Enum.Material.Air) then
		waitingToLand = false
		startCooldown()
	end
end)

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.E and not onCooldown and isEquipped then
		onCooldown = true
		dash()
	end
end)

equipKatanaEvent.Event:Connect(function(val)
	isEquipped = val
end)
 