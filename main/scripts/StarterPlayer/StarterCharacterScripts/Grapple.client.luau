-- GrappleController (LocalScript)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera
local hasTouchedGround = true
local GroundStateEvent = game:GetService("ReplicatedStorage"):WaitForChild("BindableEvents"):WaitForChild("GrappleGroundState")
local GrappleRopeEvent = game:GetService("ReplicatedStorage"):WaitForChild("RemoteEvents"):WaitForChild("GrappleRopeEvent")
local humanoid = character:WaitForChild("Humanoid")

humanoid.StateChanged:Connect(function(_, newState)
	if newState == Enum.HumanoidStateType.Landed
		or newState == Enum.HumanoidStateType.Running
		or newState == Enum.HumanoidStateType.RunningNoPhysics then
		hasTouchedGround = true
		GroundStateEvent:Fire(true)
	end
end)

local GrappleTrailRemote = game:GetService("ReplicatedStorage"):WaitForChild("RemoteEvents"):WaitForChild("GrappleTrailEvent")
local GrappleEvent = game:GetService("ReplicatedStorage")
	:WaitForChild("BindableEvents")
	:WaitForChild("GrappleCooldownUI")

-- === CONFIG ===
local CONFIG = {
	maxRange        = 200,
	basePull        = 90,
	pullGrowthRate  = 2.2,
	maxPullForce    = 300,
	releaseBoost    = 1.1,
	gravityMult     = 0.3,
	maxSpeed        = 150,
	tangentialBoost = 1.2,
	initialBoost    = 80, -- added: instant starting boost toward grapple point
}

-- === STATE ===
local grappling = false
local anchorPoint = nil
local grappleTime = 0
local grappleCooldown = 0.67
local grappleOnCooldown = false
local bodyVelocity = nil
local ropeBeam = nil
local ropeAttach0 = nil

local function cleanupRope()
	GrappleRopeEvent:FireServer("destroy")
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end
end

-- === FIRE ===
local function fireGrapple()
	if grappleOnCooldown or grappling then
		return
	end
	if not hasTouchedGround then 
		return 
	end

	local origin = hrp.Position
	local unitRay = camera.CFrame.LookVector
	

	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { character }
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	
	local result = workspace:Raycast(origin, unitRay * CONFIG.maxRange, rayParams)
	if not result then
		return
	end
	
	local hitInstance = result.Instance
	if hitInstance and CollectionService:HasTag(hitInstance, "Skybox") then
		return
	end
	
	hasTouchedGround = false
	GroundStateEvent:Fire(false)

	grappleOnCooldown = true
	
	GrappleTrailRemote:FireServer(true)
	GrappleEvent:Fire(grappleCooldown)

	task.delay(grappleCooldown, function()
		grappleOnCooldown = false
	end)

	anchorPoint = result.Position
	grappleTime = 0
	grappling = true

	local toAnchor = anchorPoint - hrp.Position
	local pullDir = toAnchor.Magnitude > 0.01 and toAnchor.Unit or Vector3.zero

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = hrp.AssemblyLinearVelocity + (pullDir * CONFIG.initialBoost)
	bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bodyVelocity.P = 1e4
	bodyVelocity.Parent = hrp

	GrappleRopeEvent:FireServer("create", anchorPoint)

	
end

-- === RELEASE ===
local function releaseGrapple(fromInput)
	if not grappling then
		return
	end

	grappling = false

	local vel = hrp.AssemblyLinearVelocity
	local launchVel = vel

	if fromInput and anchorPoint then
		local toAnchor = anchorPoint - hrp.Position
		local radialDir = toAnchor.Magnitude > 0.01 and toAnchor.Unit or Vector3.zero
		local radialVel = vel:Dot(radialDir) * radialDir
		local tangentialVel = vel - radialVel
		launchVel = (tangentialVel * CONFIG.tangentialBoost + radialVel) * CONFIG.releaseBoost
	else
		launchVel = vel * CONFIG.releaseBoost
	end

	cleanupRope()
	hrp.AssemblyLinearVelocity = launchVel
	anchorPoint = nil

	GrappleTrailRemote:FireServer(false)

	-- If already grounded when releasing, restore grapple availability
	local humanoidState = humanoid:GetState()
	if humanoidState == Enum.HumanoidStateType.Running
		or humanoidState == Enum.HumanoidStateType.RunningNoPhysics
		or humanoidState == Enum.HumanoidStateType.Landed then
		hasTouchedGround = true
		GroundStateEvent:Fire(true)
	end
end

-- === PHYSICS LOOP ===
RunService.Heartbeat:Connect(function(dt)
	if not grappling or not anchorPoint then
		return
	end

	if not hrp or not hrp.Parent then
		releaseGrapple(false)
		return
	end

	grappleTime = grappleTime + dt

	local pos = hrp.Position
	local vel = hrp.AssemblyLinearVelocity
	local toAnchor = anchorPoint - pos
	local dist = toAnchor.Magnitude
	local pullDir = dist > 0.01 and toAnchor.Unit or Vector3.zero

	-- Release the instant the player flies past the anchor
	if dist < 15 and vel.Magnitude > 0 and pullDir:Dot(vel.Unit) < 0 then
		releaseGrapple(false)
		return
	end

	-- Exponentially growing pull force
	local pullMagnitude = math.min(
		CONFIG.basePull * (CONFIG.pullGrowthRate ^ grappleTime),
		CONFIG.maxPullForce
	)

	-- Horizontal/downward grapples get little/no lift, upward grapples get more assist
	local upwardness = math.clamp(pullDir.Y, 0, 1)
	local gravityCancel = Vector3.new(0, workspace.Gravity * (1 - CONFIG.gravityMult) * upwardness, 0)

	local newVel = vel + (pullDir * pullMagnitude + gravityCancel) * dt

	if newVel.Magnitude > CONFIG.maxSpeed then
		newVel = newVel.Unit * CONFIG.maxSpeed
	end

	bodyVelocity.Velocity = newVel
end)

-- === INPUT ===
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end

	if input.KeyCode == Enum.KeyCode.Q then
		if grappling then
			releaseGrapple(true)
		else
			fireGrapple()
		end
	end

	if input.KeyCode == Enum.KeyCode.Space and grappling then
		releaseGrapple(true)
	end
end)

character.AncestryChanged:Connect(function()
	if not character.Parent then
		releaseGrapple(false)
	end
end)