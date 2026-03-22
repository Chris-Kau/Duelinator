local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GrappleRopeEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GrappleRopeEvent")
local playerRopes = {}

GrappleRopeEvent.OnServerEvent:Connect(function(player, action, anchorPosition)
	local character = player.Character
	if not character then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if action == "create" then
		if playerRopes[player] then
			playerRopes[player]:Destroy()
			playerRopes[player] = nil
		end

		local folder = Instance.new("Folder")
		folder.Name = player.Name .. "_GrappleRope"
		folder.Parent = workspace

		local anchorPart = Instance.new("Part")
		anchorPart.Name = "GrappleAnchor"
		anchorPart.Anchored = true
		anchorPart.CanCollide = false
		anchorPart.Transparency = 1
		anchorPart.Size = Vector3.new(0.1, 0.1, 0.1)
		anchorPart.CFrame = CFrame.new(anchorPosition)
		anchorPart.Parent = folder

		local leftArm = character:FindFirstChild("Left Arm") or hrp
		local attach0 = Instance.new("Attachment")
		attach0.Name = "GrappleAttach0"
		attach0.Parent = leftArm
		
		local attach1 = Instance.new("Attachment")
		attach1.Name = "GrappleAttach1"
		attach1.Parent = anchorPart

		local beam = Instance.new("Beam")
		beam.Attachment0 = attach0
		beam.Attachment1 = attach1
		beam.Width0 = 0.12
		beam.Width1 = 0.12
		beam.FaceCamera = true
		beam.CurveSize0 = 0
		beam.CurveSize1 = 0
		beam.Color = ColorSequence.new(Color3.new(0, 0, 0))
		beam.Parent = folder

		playerRopes[player] = folder

	elseif action == "destroy" then
		if playerRopes[player] then
			local oldAttach = character:FindFirstChild("GrappleAttach0", true)
			if oldAttach then
				oldAttach:Destroy()
			end

			playerRopes[player]:Destroy()
			playerRopes[player] = nil
		end
	end
end)

local function cleanupPlayer(player)
	if playerRopes[player] then
		playerRopes[player]:Destroy()
		playerRopes[player] = nil
	end
end

game.Players.PlayerRemoving:Connect(cleanupPlayer)
game.Players.PlayerAdded:Connect(function(player)
	player.CharacterRemoving:Connect(function()
		cleanupPlayer(player)
	end)
end)