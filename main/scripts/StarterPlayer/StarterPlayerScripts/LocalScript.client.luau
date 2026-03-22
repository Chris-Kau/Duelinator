local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

task.wait()
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local keyToTool = {
	[Enum.KeyCode.One] = "Deagle",
	[Enum.KeyCode.Two] = "Katana",
}

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end

	local toolName = keyToTool[input.KeyCode]
	if toolName then
		local character = player.Character
		local backpack = player.Backpack

		-- if this tool is already equipped, do nothing
		if character then
			local currentTool = character:FindFirstChildOfClass("Tool")
			if currentTool and currentTool.Name == toolName then
				return
			end
		end

		if character then
			local currentTool = character:FindFirstChildOfClass("Tool")
			if currentTool then
				currentTool.Parent = backpack
			end
		end

		task.wait()
		for _, v in pairs(camera:GetChildren()) do
			if v:IsA("Model") then
				v:Destroy()
			end
		end

		local tool = backpack:FindFirstChild(toolName)
		if tool and character then
			tool.Parent = character
		end
	end
end)