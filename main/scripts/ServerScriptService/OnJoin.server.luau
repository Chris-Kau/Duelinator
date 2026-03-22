local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local isParrying = Instance.new("BoolValue")
		isParrying.Name = "IsParrying"
		isParrying.Value = false
		isParrying.Parent = character
	end)
end)