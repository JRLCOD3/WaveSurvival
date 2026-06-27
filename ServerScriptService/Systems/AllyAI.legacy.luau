local Workspace = game:GetService("Workspace")
local alliesFolder = Workspace:WaitForChild("Allies")
local zombiesFolder = Workspace:WaitForChild("Zombies")
local RunService = game:GetService("RunService")

-- MASTER FLAG: Disable ally attack behavior for now
local ENABLE_ALLY_ATTACK = false

print("✗ AllyAI disabled for now")

if not ENABLE_ALLY_ATTACK then
	print("✓ AllyAI loaded (disabled) - AllyFollowSystem controls allies only")
	return
end

-- Original AllyAI code (disabled by flag above)
local function getClosestEnemy(blueZombie)
	local bluePos = blueZombie:FindFirstChild("HumanoidRootPart") or blueZombie:FindFirstChild("Torso")
	if not bluePos then return nil end
	
	local closest = nil
	local closestDist = math.huge
	
	for _, zombie in pairs(zombiesFolder:GetChildren()) do
		local isCured = zombie:FindFirstChild("IsCured")
		if not isCured or not isCured.Value then
			local redPos = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
			if redPos then
				local dist = (redPos.Position - bluePos.Position).Magnitude
				if dist < closestDist then
					closestDist = dist
					closest = zombie
				end
			end
		end
	end
	
	return closest
end

alliesFolder.ChildAdded:Connect(function(blueZombie)
	if blueZombie:IsA("Model") then
		task.wait(0.1)
		
		RunService.Heartbeat:Connect(function()
			if not blueZombie.Parent then return end
			
			local humanoid = blueZombie:FindFirstChild("Humanoid")
			local humanoidRootPart = blueZombie:FindFirstChild("HumanoidRootPart") or blueZombie:FindFirstChild("Torso")
			
			if not humanoid or not humanoidRootPart then return end
			
			local enemy = getClosestEnemy(blueZombie)
			if enemy then
				local enemyPos = enemy:FindFirstChild("HumanoidRootPart") or enemy:FindFirstChild("Torso")
				if enemyPos then
					local dist = (enemyPos.Position - humanoidRootPart.Position).Magnitude
					
					if dist > 5 then
						humanoid:MoveTo(enemyPos.Position)
					else
						local enemyHumanoid = enemy:FindFirstChild("Humanoid")
						if enemyHumanoid then
							enemyHumanoid:TakeDamage(5)
							print("⚔ BLUE " .. blueZombie.Name .. " attacked RED " .. enemy.Name)
						end
					end
				end
			end
		end)
	end
end)

print("✓ AllyAI loaded")
