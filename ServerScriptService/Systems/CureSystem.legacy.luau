local Workspace = game:GetService("Workspace")
local zombiesFolder = Workspace:WaitForChild("Zombies")
local alliesFolder = Workspace:WaitForChild("Allies")
local players = game:GetService("Players")

local function onZombieCreated(zombie)
	local infection = zombie:FindFirstChild("Infection")
	if not infection then return end

	local isCured = Instance.new("BoolValue")
	isCured.Name = "IsCured"
	isCured.Value = false
	isCured.Parent = zombie

	local ownerUserId = Instance.new("IntValue")
	ownerUserId.Name = "OwnerUserId"
	ownerUserId.Value = 0
	ownerUserId.Parent = zombie

	infection.Changed:Connect(function()
		if infection.Value <= 0 and not isCured.Value then
			isCured.Value = true
			
			-- Find which player cured this zombie and set ownership
			for _, player in pairs(players:GetPlayers()) do
				ownerUserId.Value = player.UserId
				break
			end
			
			-- Restore health to full
			local humanoid = zombie:FindFirstChild("Humanoid")
			if humanoid then
				humanoid.Health = humanoid.MaxHealth
			end
			
			-- Change zombie name to "Cured"
			zombie.Name = "Cured"
			
			local humanoidRootPart = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
			if humanoidRootPart then
				humanoidRootPart.Color = Color3.fromRGB(0, 100, 255)
				humanoidRootPart.Material = Enum.Material.Neon
			end
			
			for _, part in pairs(zombie:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Color = Color3.fromRGB(0, 100, 255)
					part.Material = Enum.Material.Neon
				end
			end
			
			zombie.Parent = alliesFolder
			
			-- Remove infection bar from cured ally
			local billboard = zombie:FindFirstChildOfClass("BillboardGui")
			if billboard then
				billboard:Destroy()
			end
			
			for _, player in pairs(players:GetPlayers()) do
				local leaderstats = player:FindFirstChild("leaderstats")
				if leaderstats then
					local coins = leaderstats:FindFirstChild("Coins")
					local populationSaved = leaderstats:FindFirstChild("PopulationSaved")
					
					if coins then coins.Value = coins.Value + 100 end
					if populationSaved then populationSaved.Value = populationSaved.Value + 1 end
				end
			end
			
			print("✓ Zombie CURED! +100 Coins, +1 PopulationSaved")
		end
	end)
end

zombiesFolder.ChildAdded:Connect(function(child)
	if child:IsA("Model") then
		task.wait(0.1)
		onZombieCreated(child)
	end
end)

for _, zombie in pairs(zombiesFolder:GetChildren()) do
	if zombie:IsA("Model") then
		onZombieCreated(zombie)
	end
end

print("✓ CureSystem loaded")
