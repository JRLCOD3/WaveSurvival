local Workspace = game:GetService("Workspace")
local zombiesFolder = Workspace:WaitForChild("Zombies")

local ZOMBIE_DAMAGE = 10
local ZOMBIE_COOLDOWN = 1.5
local BOSS_DAMAGE = 25
local BOSS_COOLDOWN = 2

local lastDamageTime = {}

local function onPlayerTouched(player, zombie)
	if not zombie:FindFirstChild("Humanoid") then return end
	
	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured.Value then
		return -- Don't damage from cured allies
	end
	
	local key = player.UserId .. ":" .. zombie:GetFullName()
	local now = tick()
	
	if lastDamageTime[key] and (now - lastDamageTime[key]) < ZOMBIE_COOLDOWN then
		return
	end
	
	lastDamageTime[key] = now
	
	local humanoid = player.Character:FindFirstChild("Humanoid")
	if humanoid then
		humanoid:TakeDamage(ZOMBIE_DAMAGE)
		print("⚠ Zombie damaged " .. player.Name .. " for " .. ZOMBIE_DAMAGE .. " HP (Health: " .. humanoid.Health .. ")")
	end
end

local function setupZombie(zombie)
	local humanoidRootPart = zombie:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	humanoidRootPart.Touched:Connect(function(hit)
		if hit.Parent:FindFirstChild("Humanoid") and not hit.Parent:FindFirstChild("leaderstats") then
			return
		end
		
		local player = game:GetService("Players"):FindFirstChild(hit.Parent.Name)
		if player then
			onPlayerTouched(player, zombie)
		end
	end)
end

zombiesFolder.ChildAdded:Connect(function(child)
	if child:IsA("Model") then
		task.wait(0.1)
		setupZombie(child)
	end
end)

for _, zombie in pairs(zombiesFolder:GetChildren()) do
	if zombie:IsA("Model") then
		setupZombie(zombie)
	end
end

print("✓ DamageSystem loaded")
