local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remoteFolder = ReplicatedStorage:WaitForChild("RemoteEvents")
local worldGunStateRE = remoteFolder:WaitForChild("WorldGunState")

-- Put your third-person gun model here:
-- ReplicatedStorage.Weapons.WorldModels.Deagle
local worldGunTemplate = ReplicatedStorage:WaitForChild("Deagle")
local function removeWorldGun(character)
	local existing = character:FindFirstChild("WorldGun")
	if existing then
		existing:Destroy()
	end

	local rightArm = character:FindFirstChild("Right Arm")
	if rightArm then
		local oldMotor = rightArm:FindFirstChild("WeaponMotor")
		if oldMotor then
			oldMotor:Destroy()
		end
	end
end

local function attachWorldGun(player)
	local character = player.Character
	if not character then
		return
	end

	local rightArm = character:FindFirstChild("Right Arm")
	if not rightArm then
		return
	end

	removeWorldGun(character)

	local gun = worldGunTemplate:Clone()
	gun.Name = "WorldGun"
	gun.Parent = character

	local handle = gun:WaitForChild("Handle")
	handle.Anchored = false
	handle.CanCollide = false
	handle.Massless = true

	-- Weld every other part of the gun to Handle if not already welded
	for _, obj in ipairs(gun:GetDescendants()) do
		if obj:IsA("BasePart") and obj ~= handle then
			obj.Anchored = false
			obj.CanCollide = false
			obj.Massless = true

			local weld = Instance.new("WeldConstraint")
			weld.Part0 = handle
			weld.Part1 = obj
			weld.Parent = obj
		end
	end

	local motor = Instance.new("Motor6D")
	motor.Name = "WeaponMotor"
	motor.Part0 = rightArm
	motor.Part1 = handle

	-- You will probably need to tweak this
	-- Start here, then adjust position/rotation in Studio
	motor.C0 = CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(-90), math.rad(270), 0)
	motor.C1 = CFrame.new()

	motor.Parent = rightArm
end

worldGunStateRE.OnServerEvent:Connect(function(player, action)
	if action == "equip" then
		attachWorldGun(player)
	elseif action == "unequip" then
		local character = player.Character
		if character then
			removeWorldGun(character)
		end
	end
end)