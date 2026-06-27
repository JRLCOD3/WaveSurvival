-- WaveSystem
-- Manages game waves, difficulty, and progression
-- Location: ServerScriptService/Systems/WaveSystem

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local zombiesFolder = Workspace:WaitForChild("Zombies")
local spawnsFolder = Workspace:WaitForChild("ZombieSpawns")
local alliesFolder = Workspace:WaitForChild("Allies")

-- Wave configuration
local currentWave = 0
local waveActive = false
local zombiesInWave = 0
local zombiesDefeated = 0

-- Wave progression
local WAVE_CONFIG = {
	{wave = 1, zombieCount = 3, normalZombies = 3, bossZombies = 0, timeBetweenSpawns = 2},
	{wave = 2, zombieCount = 5, normalZombies = 5, bossZombies = 0, timeBetweenSpawns = 1.5},
	{wave = 3, zombieCount = 7, normalZombies = 6, bossZombies = 1, timeBetweenSpawns = 1.5},
	{wave = 4, zombieCount = 10, normalZombies = 9, bossZombies = 1, timeBetweenSpawns = 1},
	{wave = 5, zombieCount = 12, normalZombies = 10, bossZombies = 2, timeBetweenSpawns = 1},
	{wave = 6, zombieCount = 15, normalZombies = 12, bossZombies = 3, timeBetweenSpawns = 0.8},
}

-- Create a value to track wave for UI
local waveValue = Instance.new("IntValue")
waveValue.Name = "CurrentWave"
waveValue.Value = 0
waveValue.Parent = Workspace

local defeatedValue = Instance.new("IntValue")
defeatedValue.Name = "ZombiesDefeated"
defeatedValue.Value = 0
defeatedValue.Parent = Workspace

local function createNormalZombie(spawnPoint)
	local zombie = Instance.new("Model")
	zombie.Name = "Zombie"
	zombie.Parent = zombiesFolder

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(4, 4, 4)
	head.Color = Color3.fromRGB(200, 0, 0)
	head.CanCollide = true
	head.CFrame = spawnPoint.CFrame + Vector3.new(0, 6, 0)
	head.Parent = zombie

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = Enum.PartType.Block
	body.Size = Vector3.new(3, 5, 3)
	body.Color = Color3.fromRGB(0, 150, 0)
	body.CanCollide = true
	body.CFrame = spawnPoint.CFrame + Vector3.new(0, 1.5, 0)
	body.Parent = zombie

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = zombie
	humanoid.MaxHealth = 100
	humanoid.Health = 100
	humanoid.HealthDisplayDistance = 0
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.NameDisplayDistance = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.DisplayName = ""

	-- Add HumanoidRootPart for proper humanoid movement
	local humanoidRootPart = Instance.new("Part")
	humanoidRootPart.Name = "HumanoidRootPart"
	humanoidRootPart.Shape = Enum.PartType.Block
	humanoidRootPart.Size = Vector3.new(2, 2, 2)
	humanoidRootPart.Transparency = 1
	humanoidRootPart.CanCollide = false
	humanoidRootPart.CFrame = spawnPoint.CFrame + Vector3.new(0, 1.5, 0)
	humanoidRootPart.Parent = zombie

	local infection = Instance.new("IntValue")
	infection.Name = "Infection"
	infection.Value = 100
	infection.Parent = zombie
	zombie:SetAttribute("MaxInfection", 100)

	local zombieType = Instance.new("StringValue")
	zombieType.Name = "ZombieType"
	zombieType.Value = "Normal"
	zombieType.Parent = zombie

	-- Add invisible hitbox for easier aiming
	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Shape = Enum.PartType.Ball
	hitbox.Size = Vector3.new(6, 6, 6)
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.CFrame = spawnPoint.CFrame + Vector3.new(0, 4, 0)
	hitbox.Parent = zombie

	return zombie
end

local function createBossZombie(spawnPoint)
	local zombie = Instance.new("Model")
	zombie.Name = "BossZombie"
	zombie.Parent = zombiesFolder

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(6, 6, 6)
	head.Color = Color3.fromRGB(255, 100, 0) -- Orange boss color
	head.CanCollide = true
	head.CFrame = spawnPoint.CFrame + Vector3.new(0, 8, 0)
	head.Parent = zombie

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = Enum.PartType.Block
	body.Size = Vector3.new(5, 8, 5)
	body.Color = Color3.fromRGB(100, 100, 0)
	body.CanCollide = true
	body.CFrame = spawnPoint.CFrame + Vector3.new(0, 2, 0)
	body.Parent = zombie

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = zombie
	humanoid.MaxHealth = 200
	humanoid.Health = 200
	humanoid.HealthDisplayDistance = 0
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.NameDisplayDistance = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.DisplayName = ""

	-- Add HumanoidRootPart for proper humanoid movement
	local humanoidRootPart = Instance.new("Part")
	humanoidRootPart.Name = "HumanoidRootPart"
	humanoidRootPart.Shape = Enum.PartType.Block
	humanoidRootPart.Size = Vector3.new(3, 3, 3)
	humanoidRootPart.Transparency = 1
	humanoidRootPart.CanCollide = false
	humanoidRootPart.CFrame = spawnPoint.CFrame + Vector3.new(0, 2, 0)
	humanoidRootPart.Parent = zombie

	local infection = Instance.new("IntValue")
	infection.Name = "Infection"
	infection.Value = 200 -- Boss has more infection
	infection.Parent = zombie
	zombie:SetAttribute("MaxInfection", 200)

	local zombieType = Instance.new("StringValue")
	zombieType.Name = "ZombieType"
	zombieType.Value = "Boss"
	zombieType.Parent = zombie

	-- Add invisible hitbox for easier aiming
	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Shape = Enum.PartType.Ball
	hitbox.Size = Vector3.new(8, 8, 8)
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.CFrame = spawnPoint.CFrame + Vector3.new(0, 5, 0)
	hitbox.Parent = zombie

	return zombie
end

local function getClosestPlayer(zombiePosition)
	local closestPlayer = nil
	local closestDistance = 100

	for _, player in pairs(Players:GetPlayers()) do
		if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local playerPos = player.Character.HumanoidRootPart.Position
			local distance = (zombiePosition - playerPos).Magnitude

			if distance < closestDistance then
				closestDistance = distance
				closestPlayer = player
			end
		end
	end

	return closestPlayer
end

local function updateZombieAI(zombie)
	local head = zombie:FindFirstChild("Head")
	local humanoid = zombie:FindFirstChild("Humanoid")

	if not head or not humanoid or humanoid.Health <= 0 then
		return false
	end

	-- Stop AI if zombie is cured
	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured.Value then
		return true -- Keep zombie alive but don't chase
	end

	local closestPlayer = getClosestPlayer(head.Position)

	if closestPlayer and closestPlayer.Character then
		local targetPos = closestPlayer.Character:FindFirstChild("HumanoidRootPart")
		if targetPos then
			local direction = (targetPos.Position - head.Position).Unit
			local newCFrame = head.CFrame + direction * 16 * 0.016
			head.CFrame = newCFrame
		end
	end

	return true
end

local function startWave(waveNumber)
	if waveNumber > #WAVE_CONFIG then
		waveNumber = #WAVE_CONFIG -- Cap at highest wave
	end

	currentWave = waveNumber
	waveValue.Value = currentWave
	zombiesInWave = WAVE_CONFIG[waveNumber].zombieCount
	zombiesDefeated = 0
	waveActive = true

	print("========================================")
	print("✓ WAVE " .. currentWave .. " STARTED!")
	print("Zombies to defeat: " .. zombiesInWave)
	print("========================================")

	local normalZombieCount = WAVE_CONFIG[waveNumber].normalZombies
	local bossZombieCount = WAVE_CONFIG[waveNumber].bossZombies
	local timeBetweenSpawns = WAVE_CONFIG[waveNumber].timeBetweenSpawns

	local spawns = spawnsFolder:GetChildren()
	if #spawns == 0 then return end

	local lastSpawnTime = 0
	local spawnedCount = 0

	local spawnConnection
	spawnConnection = RunService.Heartbeat:Connect(function()
		if not waveActive then
			spawnConnection:Disconnect()
			return
		end

		local currentTime = tick()
		if currentTime - lastSpawnTime >= timeBetweenSpawns and spawnedCount < zombiesInWave then
			local randomSpawn = spawns[math.random(1, #spawns)]

			if spawnedCount < normalZombieCount then
				createNormalZombie(randomSpawn)
			else
				createBossZombie(randomSpawn)
			end

			spawnedCount = spawnedCount + 1
			lastSpawnTime = currentTime
		end

		if spawnedCount >= zombiesInWave then
			spawnConnection:Disconnect()
		end
	end)
end

local function completeWave()
	waveActive = false
	print("✓ Wave " .. currentWave .. " COMPLETED!")
	wait(3)
	startWave(currentWave + 1)
end

-- Monitor zombie defeats through cleanup
local function onZombieDestroyed()
	if waveActive then
		zombiesDefeated = zombiesDefeated + 1
		defeatedValue.Value = defeatedValue.Value + 1
		
		if zombiesDefeated >= zombiesInWave then
			completeWave()
		end
	end
end

-- Listen to zombie folder changes
zombiesFolder.ChildRemoved:Connect(function(child)
	if waveActive then
		zombiesDefeated = zombiesDefeated + 1
	end
end)

-- Main AI update loop
RunService.Heartbeat:Connect(function()
	for _, zombie in pairs(zombiesFolder:GetChildren()) do
		if zombie:IsA("Model") then
			updateZombieAI(zombie)
		end
	end
end)

-- Start the first wave when ready
wait(1)
startWave(1)

print("✓ WaveSystem loaded")
