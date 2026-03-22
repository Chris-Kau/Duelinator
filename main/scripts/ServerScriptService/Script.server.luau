local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameSession = require(game.ServerScriptService:WaitForChild("ModuleScripts"):WaitForChild("GameSession"))
local ElimEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("Elim")

local remotes = Instance.new("Folder")
remotes.Name = "GunRemotes"
remotes.Parent = ReplicatedStorage

local shootRemote = Instance.new("RemoteEvent")
shootRemote.Name = "Shoot"
shootRemote.Parent = remotes

local reloadRemote = Instance.new("RemoteEvent")
reloadRemote.Name = "Reload"
reloadRemote.Parent = remotes

local parryDeflectRE = Instance.new("RemoteEvent")
parryDeflectRE.Name = "ParryDeflect"
parryDeflectRE.Parent = remotes

local DAMAGE = 25

shootRemote.OnServerEvent:Connect(function(player, hitHumanoid, isHeadshot)
	if not hitHumanoid or not hitHumanoid.Parent then return end
	if hitHumanoid.Parent == player.Character then return end
	local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
	local IsParrying = hitHumanoid.Parent.IsParrying.Value
	if IsParrying == false then
		if isHeadshot then
			hitHumanoid:TakeDamage(hitHumanoid.MaxHealth)
		else
			hitHumanoid:TakeDamage(DAMAGE)
		end
		
		if hitHumanoid.Health <= 0 then
			ElimEvent:FireClient(player, hitHumanoid.Parent.Name)
		end
	else
		parryDeflectRE:FireClient(player)
		if hitPlayer then
			parryDeflectRE:FireClient(hitPlayer)
		end
	end
	
	
end)