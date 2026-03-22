local RS = game:GetService("ReplicatedStorage")
local parryEvent = RS:WaitForChild("RemoteEvents"):WaitForChild("Parry")

parryEvent.OnServerEvent:Connect(function(player)
	local char = player.Character
	if not char then return end -- safety check

	local isParrying = char:FindFirstChild("IsParrying")
	if not isParrying then return end -- safety check

	isParrying.Value = true
	print("true")
	task.spawn(function()
		task.wait(0.5)
		isParrying.Value = false
		print("false")
	end)
end)