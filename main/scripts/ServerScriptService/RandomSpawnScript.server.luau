local Players = game:GetService("Players")

local spawnsFolder = workspace:WaitForChild("Spawns")

local function getRandomSpawn()
	local spawns = spawnsFolder:GetChildren()
	return spawns[math.random(1, #spawns)]
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local hrp = character:WaitForChild("HumanoidRootPart")

		local spawn = getRandomSpawn()

		-- move character to spawn
		hrp.CFrame = spawn.CFrame + Vector3.new(0, 3, 0)
	end)
end)