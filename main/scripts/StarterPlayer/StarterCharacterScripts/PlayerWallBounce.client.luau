local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")


-- Wall Jump Config Settings
local wallTag = "Wall"
local wallCheckDistance = 3
local wallJumpCooldown = 0.25
local preserveMomentum = 0.9
local awaySpeed = 40
local upSpeed = 70

local canWallJump = true

-- Check if an item has a "wall" tag
local function hasWallTag(instance)
	while instance do
		if CollectionService:HasTag(instance, wallTag) then
			return true, instance
		end
		instance = instance.Parent
	end
	return false, nil
end

-- Function to check for a valid wall using ray cast
local function getWallNormal()
	local directions = {
		root.CFrame.RightVector,
		-root.CFrame.RightVector,
		root.CFrame.LookVector,
		-root.CFrame.LookVector
	}

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {character}

	for _, direction in ipairs(directions) do
		local result = Workspace:Raycast(root.Position, direction * wallCheckDistance, rayParams)
		if result and result.Instance then
			local isWall, taggedInstance = hasWallTag(result.Instance)

			if isWall then
				return result.Normal, taggedInstance
			end
		end
	end

	return nil, nil
end

local function wallJump()
	-- Check if you're in the air + not on wall jump cooldown
	if not canWallJump then return end
	if humanoid.FloorMaterial ~= Enum.Material.Air then return end

	-- Grab the wall, check if player is near a wall
	local normal, wall = getWallNormal()
	if not normal then return end

	canWallJump = false

	local v = root.AssemblyLinearVelocity
	local horizontal = Vector3.new(v.X, 0, v.Z)
	local vertical = v.Y

	local moveDirection = humanoid.MoveDirection
	local dot = horizontal:Dot(-normal)
	local reflected = horizontal + 2 * dot * normal
	local redirected = reflected * preserveMomentum + normal * awaySpeed

	local finalVertical = math.max(vertical, 0) * preserveMomentum + upSpeed

	root.AssemblyLinearVelocity = Vector3.new(redirected.X, finalVertical, redirected.Z)

	-- Wall jump cooldown logic
	task.delay(wallJumpCooldown, function()
		canWallJump = true
	end)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == Enum.KeyCode.Space then
		wallJump()
	end
end)