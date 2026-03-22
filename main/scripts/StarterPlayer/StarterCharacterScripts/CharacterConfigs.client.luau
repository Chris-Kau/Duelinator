local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")

-- Disable Ragdoll/Knockdown states
humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)