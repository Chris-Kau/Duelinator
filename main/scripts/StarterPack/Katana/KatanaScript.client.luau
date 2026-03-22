local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parryEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("Parry")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local tool = script.Parent
local dashAnim = ReplicatedStorage:WaitForChild("Animations"):WaitForChild("KatanaDashAnim")
local parryAnim = ReplicatedStorage:WaitForChild("Animations"):WaitForChild("KatanaParryAnim")
local katanaIdleReplicateRE = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("KatanaIdleReplicate")
local katanaEquipAnim = ReplicatedStorage:WaitForChild("Animations"):WaitForChild("KatanaEquipAnim")

local playerGui = player:WaitForChild("PlayerGui")
local cooldownsUI = playerGui:WaitForChild("Cooldowns")
local abilityBar = cooldownsUI:WaitForChild("AbilityBar")
local parryUI = abilityBar:WaitForChild("Parry")

local bindables = game:GetService("ReplicatedStorage"):WaitForChild("BindableEvents")
local EquipKatana = bindables:WaitForChild("EquipKatana")

local ParryCooldownEvent = bindables:WaitForChild("ParryCooldownUI")

local worldKatanaStateRE = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("WorldKatanaState")
local viewmodelTemplate = ReplicatedStorage.Weapons.ViewModels.Katana
local viewmodel = nil
local swayX = 0
local swayY = 0


local lungeTrack = nil
local parryTrack = nil
local canLunge = true
local COOLDOWN = 0.6
local PARRYCOOLDOWN = 1.4
local canParry = true

local function lerp(a, b, t)
	return a + (b - a) * t
end

tool.Equipped:Connect(function()
	if parryUI then
		parryUI.Visible = true
	end
	
	EquipKatana:Fire(true)
	worldKatanaStateRE:FireServer("equip", false)
	katanaIdleReplicateRE:FireServer("start")
	viewmodel = viewmodelTemplate:Clone()
	viewmodel.Parent = camera
	
	for _, part in pairs(viewmodel:GetDescendants()) do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
		end
	end

	-- show after delay
	task.delay(0.05, function()
		if not viewmodel then return end
		for _, part in pairs(viewmodel:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
			end
		end
	end)

	-- Get the AnimationController's Animator
	local animController = viewmodel:FindFirstChildOfClass("AnimationController")
	local animator = animController and animController:FindFirstChildOfClass("Animator")

	if animator then
		lungeTrack = animator:LoadAnimation(dashAnim)
		lungeTrack.Priority = Enum.AnimationPriority.Action
		parryTrack = animator:LoadAnimation(parryAnim)
		parryTrack.Priority = Enum.AnimationPriority.Action
		local equipTrack = animator:LoadAnimation(katanaEquipAnim)
		equipTrack.Priority = Enum.AnimationPriority.Action
		equipTrack:Play(0)
		equipTrack:AdjustSpeed(1.25)
	end

	RunService:BindToRenderStep("KatanaViewmodel", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
		local mouseDelta = UserInputService:GetMouseDelta()
		local targetX = math.clamp(mouseDelta.X * 0.006, -0.1, 0.1)
		local targetY = math.clamp(mouseDelta.Y * 0.006, -0.1, 0.1)
		swayX = lerp(swayX, targetX, deltaTime * 8)
		swayY = lerp(swayY, targetY, deltaTime * 8)
		local swayCFrame = CFrame.new(swayX, swayY, 0)
		viewmodel:PivotTo(camera.CFrame * CFrame.new(0, -1, -2) * swayCFrame)
	end)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.E and canLunge and lungeTrack then
		canLunge = false
		lungeTrack:Play()
		task.delay(COOLDOWN, function()
			canLunge = true
		end)
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2
		and not player.Character.IsParrying.Value
		and canParry
		and parryTrack then

		canParry = false
		ParryCooldownEvent:Fire(PARRYCOOLDOWN)

		parryEvent:FireServer()
		parryTrack:Play()

		katanaIdleReplicateRE:FireServer("parryStart")
		worldKatanaStateRE:FireServer("unequip")
		worldKatanaStateRE:FireServer("equip", true)

		task.delay(0.4, function()
			katanaIdleReplicateRE:FireServer("parryStop")
			worldKatanaStateRE:FireServer("unequip")
			worldKatanaStateRE:FireServer("equip", false)
		end)

		task.delay(PARRYCOOLDOWN, function()
			canParry = true
		end)
	end
end)


tool.Unequipped:Connect(function()
	if parryUI then
		parryUI.Visible = false
	end
	
	EquipKatana:Fire(false)
	katanaIdleReplicateRE:FireServer("stop")
	worldKatanaStateRE:FireServer("unequip")
	print("unequipped fired")
	RunService:UnbindFromRenderStep("KatanaViewmodel")
	swayX = 0
	swayY = 0
	lungeTrack = nil
	if viewmodel then
		viewmodel:Destroy()
		viewmodel = nil
	end
end)