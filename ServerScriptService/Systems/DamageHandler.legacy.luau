local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local damageEvent = remotes:WaitForChild("DamageZombie")

damageEvent.OnServerEvent:Connect(function(player, zombie, damage)
	if zombie and zombie.Parent == workspace.Zombies then
		local infection = zombie:FindFirstChild("Infection")
		if infection then
			infection.Value = math.max(0, infection.Value - damage)
		end
	end
end)

print("✓ DamageHandler Ready")
