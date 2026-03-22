local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local GrappleTrailEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GrappleTrailEvent")

local function getOrCreateTrail(character)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end

	local att0 = hrp:FindFirstChild("GrappleTrail_Att0")
	if not att0 then
		att0 = Instance.new("Attachment")
		att0.Name = "GrappleTrail_Att0"
		att0.Position = Vector3.new(0, 0.5, 0)
		att0.Parent = hrp
	end

	local att1 = hrp:FindFirstChild("GrappleTrail_Att1")
	if not att1 then
		att1 = Instance.new("Attachment")
		att1.Name = "GrappleTrail_Att1"
		att1.Position = Vector3.new(0, -0.5, 0)
		att1.Parent = hrp
	end

	local trail = hrp:FindFirstChild("GrappleTrail")
	if not trail then
		trail = Instance.new("Trail")
		trail.Name = "GrappleTrail"
		trail.Attachment0 = att0
		trail.Attachment1 = att1
		trail.Lifetime = 1.5
		trail.MinLength = 0.1
		trail.Enabled = false
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 1)
		})
		trail.Parent = hrp
	end

	return trail
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		getOrCreateTrail(character)
	end)
end)

GrappleTrailEvent.OnServerEvent:Connect(function(player, enabled)
	local character = player.Character
	if not character then
		return
	end

	local trail = getOrCreateTrail(character)
	if not trail then
		return
	end

	trail.Enabled = enabled
end)