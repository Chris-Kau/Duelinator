local StarterGui = game:GetService("StarterGui")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GunIdleReplicate")


local tracks = {} -- [player] = {track = track, animator = animator}

local function getTrackForPlayer(targetPlayer)
	local anim = ReplicatedStorage:WaitForChild("Animations"):WaitForChild("GunIdleAnim")
	local character = targetPlayer.Character
	if not character then return nil end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return nil end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local cached = tracks[targetPlayer]
	if cached and cached.animator == animator then
		return cached.track
	end

	local track = animator:LoadAnimation(anim)
	track.Looped = true
	track.Priority = Enum.AnimationPriority.Idle

	tracks[targetPlayer] = {
		track = track,
		animator = animator
	}

	return track
end

remote.OnClientEvent:Connect(function(targetPlayer, action)
	if targetPlayer == localPlayer then
		return
	end

	if action == "start" then
		local track = getTrackForPlayer(targetPlayer)
		if track and not track.IsPlaying then
			track:Play(0.15)
		end
	elseif action == "stop" then
		local cached = tracks[targetPlayer]
		if cached and cached.track then
			cached.track:Stop(0.15)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	tracks[player] = nil
end)