local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("KatanaIdleReplicate")

remote.OnServerEvent:Connect(function(player, action)
	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= player then
			remote:FireClient(otherPlayer, player, action)
		end
	end
end)