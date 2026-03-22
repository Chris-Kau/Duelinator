local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local tool = script.Parent

local remotes = ReplicatedStorage:WaitForChild("GunRemotes")
local shootRemote = remotes:WaitForChild("Shoot")
local reloadRemote = remotes:WaitForChild("Reload")
local parryDeflectRE = remotes:WaitForChild("ParryDeflect")
local deflectSound = ReplicatedStorage:WaitForChild("Sounds"):WaitForChild("Parry")
local GunIdleReplicateRE = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GunIdleReplicate")
local worldGunStateRE = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("WorldGunState")

-- Gun settings
local MAGAZINE_SIZE = 10
local RELOAD_TIME = 2
local RANGE = 500
local LASER_SPEED = 200

-- State
local ammo = MAGAZINE_SIZE
local reloading = false
local canShoot = true
local shootTrack = nil

-- Sounds
local shotSound = ReplicatedStorage:WaitForChild("Sounds"):WaitForChild("DeagleShot")
local hitmarkerSound = ReplicatedStorage:WaitForChild("Sounds"):WaitForChild("Hitmarker")
local headshotSound = ReplicatedStorage:WaitForChild("Sounds"):WaitForChild("Headshot")

-- Viewmodel
local viewmodelTemplate = ReplicatedStorage.Weapons.ViewModels.Deagle
local viewmodel = nil
local swayX = 0
local swayY = 0

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function createMuzzleFlash()
	if not viewmodel then return end
	local handle = viewmodel:FindFirstChild("Handle", true)
	local muzzle = handle and handle:FindFirstChild("MuzzleAttachment")
	if not muzzle then return end

	local flash = Instance.new("Part")
	flash.Size = Vector3.new(0.6, 0.6, 0.6)
	flash.Anchored = true
	flash.CanCollide = false
	flash.Material = Enum.Material.Neon
	flash.Color = Color3.fromRGB(255, 200, 0)
	flash.Shape = Enum.PartType.Ball
	flash.CastShadow = false
	flash.Parent = workspace

	local elapsed = 0
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if not viewmodel or not viewmodel.Parent then
			conn:Disconnect()
			flash:Destroy()
			return
		end
		local h = viewmodel:FindFirstChild("Handle", true)
		if not h then
			conn:Disconnect()
			flash:Destroy()
			return
		end
		local viewmodelCFrame = camera.CFrame * CFrame.new(1.25, -1, -3)
		local handleOffset = viewmodel:GetPivot():ToObjectSpace(h.CFrame)
		local flashPos = (viewmodelCFrame * handleOffset * CFrame.new(muzzle.Position)).Position
		flash.CFrame = CFrame.new(flashPos)
		flash.Size = Vector3.new(0.6, 0.6, 0.6) * (1 - elapsed / 0.08)
		flash.Transparency = elapsed / 0.08
		if elapsed >= 0.08 then
			conn:Disconnect()
			flash:Destroy()
		end
	end)
end

local function createTracer(startPos, endPos)
	local distance = (startPos - endPos).Magnitude
	local tracer = Instance.new("Part")
	tracer.Size = Vector3.new(0.03, 0.03, distance)
	tracer.CFrame = CFrame.lookAt(startPos, endPos) * CFrame.new(0, 0, -distance/2)
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = Color3.fromRGB(255, 240, 150)
	tracer.Parent = workspace

	local tween = TweenService:Create(tracer, TweenInfo.new(0.08), {
		Transparency = 1,
		Size = Vector3.new(0, 0, distance)
	})
	tween:Play()
	tween.Completed:Once(function()
		tracer:Destroy()
	end)
end

local function createImpact(position)
	local impact = Instance.new("Part")
	impact.Size = Vector3.new(0.3, 0.3, 0.3)
	impact.Position = position
	impact.Anchored = true
	impact.CanCollide = false
	impact.Material = Enum.Material.Neon
	impact.Color = Color3.fromRGB(255, 200, 0)
	impact.Parent = workspace

	local tween = TweenService:Create(impact, TweenInfo.new(0.1), {
		Size = Vector3.new(0, 0, 0),
		Transparency = 1
	})
	tween:Play()
	tween.Completed:Once(function()
		impact:Destroy()
	end)
end

local function updateAmmoGui()
	local gui = player.PlayerGui:FindFirstChild("AmmoGui")
	if gui then
		gui.AmmoLabel.Text = ammo .. " / " .. MAGAZINE_SIZE
	end
end

local function shoot()
	if not canShoot then return end
	canShoot = false

	if shotSound then shotSound:Play() end
	if shootTrack then shootTrack:Play(0) end

	local rayOrigin = camera.CFrame.Position
	local rayDirection = camera.CFrame.LookVector * RANGE

	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {player.Character, camera:GetChildren()}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Spherecast(rayOrigin, 1, rayDirection, rayParams)

	local endPos = rayOrigin + rayDirection
	if result then
		endPos = result.Position
		createImpact(result.Position)

		local humanoid = result.Instance.Parent:FindFirstChildOfClass("Humanoid")
			or result.Instance.Parent.Parent:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local isHeadshot = result.Instance.Name == "Head"
			shootRemote:FireServer(humanoid, isHeadshot)
			if isHeadshot then
				task.spawn(function() if hitmarkerSound then hitmarkerSound:Play() end end)
				task.spawn(function() if headshotSound then headshotSound:Play() end end)
			else
				if hitmarkerSound then hitmarkerSound:Play() end
			end
		end
	end

	local startPos = rayOrigin
	if viewmodel then
		local handle = viewmodel:FindFirstChild("Handle", true)
		local muzzle = handle and handle:FindFirstChild("MuzzleAttachment")
		if muzzle then
			local currentViewmodelCFrame = camera.CFrame * CFrame.new(1.25, -1, -3)
			local handleOffset = viewmodel:GetPivot():ToObjectSpace(handle.CFrame)
			startPos = (currentViewmodelCFrame * handleOffset * CFrame.new(muzzle.Position)).Position
		end
	end
	createMuzzleFlash()

	task.wait(0.45)
	canShoot = true
end

tool.Equipped:Connect(function()
	worldGunStateRE:FireServer("equip")
	GunIdleReplicateRE:FireServer("start")
	viewmodel = viewmodelTemplate:Clone()
	viewmodel.Parent = camera

	for _, part in pairs(viewmodel:GetDescendants()) do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
		end
	end

	task.delay(0.05, function()
		if not viewmodel then return end
		for _, part in pairs(viewmodel:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
			end
		end
	end)

	local animController = viewmodel:FindFirstChildOfClass("AnimationController")
	local animator = animController and animController:FindFirstChildOfClass("Animator")
	if animator then
		local shootAnim = viewmodel.Animations:FindFirstChild("DeagleShootAnim")
		if shootAnim then
			shootTrack = animator:LoadAnimation(shootAnim)
			shootTrack.Priority = Enum.AnimationPriority.Action
		end
		if ReplicatedStorage:WaitForChild("Animations"):WaitForChild("DeagleEquip") then
			local equipTrack = animator:LoadAnimation(ReplicatedStorage.Animations.DeagleEquip)
			equipTrack:Play(0)
			equipTrack:AdjustSpeed(1.25)
		end
	end

	RunService:BindToRenderStep("GunViewmodel", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
		local mouseDelta = UserInputService:GetMouseDelta()
		local targetX = math.clamp(mouseDelta.X * 0.006, -0.1, 0.1)
		local targetY = math.clamp(mouseDelta.Y * 0.006, -0.1, 0.1)
		swayX = lerp(swayX, targetX, deltaTime * 8)
		swayY = lerp(swayY, targetY, deltaTime * 8)
		local swayCFrame = CFrame.new(swayX, swayY, 0)
		viewmodel:PivotTo(camera.CFrame * CFrame.new(1.25, -1, -3) * swayCFrame)
	end)
	updateAmmoGui()
end)

tool.Unequipped:Connect(function()
	GunIdleReplicateRE:FireServer("stop")
	worldGunStateRE:FireServer("unequip")
	RunService:UnbindFromRenderStep("GunViewmodel")
	swayX = 0
	swayY = 0
	shootTrack = nil
	if viewmodel then
		viewmodel:Destroy()
		viewmodel = nil
	end
end)

tool.Activated:Connect(function()
	shoot()
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.R then
		reload()
	end
	
parryDeflectRE.OnClientEvent:Connect(function()
	if deflectSound then deflectSound:Play() end
end)	

end)