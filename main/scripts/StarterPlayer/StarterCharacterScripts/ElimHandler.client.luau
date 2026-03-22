local RS = game:GetService("ReplicatedStorage")
local ElimEvent = RS:WaitForChild("RemoteEvents"):WaitForChild("Elim")
local player = game.Players.LocalPlayer
ElimEvent.OnClientEvent:Connect(function(elim)
	local guiScreen = player.PlayerGui.Elim
	local text = guiScreen:WaitForChild("Frame"):WaitForChild("TextLabel")
	text.Text = "Eliminated " .. elim
	guiScreen.Enabled = true
	task.spawn(function()
		task.wait(1.5)
		guiScreen.Enabled = false
	end)
end)