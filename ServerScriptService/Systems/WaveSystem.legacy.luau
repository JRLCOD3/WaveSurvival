-- WaveSystem
-- Manages game waves, difficulty, and progression
-- Location: ServerScriptService/Systems/WaveSystem

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")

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

-- ===== PATHFINDING DATA =====
local zombiePathData = {}

-- ===== LINE OF SIGHT CHECK =====
local function hasLineOfSight(fromPosition, toPosition)
	local direction = toPosition - fromPosition
	if direction.Magnitude < 0.1 then return true end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {
		Workspace.Zombies,
		Workspace.Allies,
		Workspace.ZombieSpawns
	}

	local result = Workspace:Raycast(fromPosition, direction, params)
	return not result
end

-- ===== COMPUTE PATH TO TARGET =====
local function computePathToTarget(zombie, targetPosition)
	local zombieRoot = zombie:FindFirstChild("HumanoidRootPart")
	if not zombieRoot then return nil end

	local startPos = zombieRoot.Position
	local endPos = targetPosition

	local path = PathfindingService:CreatePath({
		WaypointSpacing = 6,
		Aggressiveness = 1
	})

	local success, errorMessage = pcall(function()
		path:ComputeAsync(startPos, endPos)
	end)

	if success and path.Status == Enum.PathStatus.Success then
		local waypoints = path:GetWaypoints()
		return waypoints
	end

	return nil
end

-- ===== SAFE SPAWN POSITIONING =====
local function getSafeSpawnCFrame(spawnPoint)
	local origin = spawnPoint.Position + Vector3.new(0, 100, 0)
	local direction = Vector3.new(0, -300, 0)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	-- Build exclude list safely
	local excludeList = {}

	local zombiesFolder = Workspace:FindFirstChild("Zombies")
	local alliesFolder = Workspace:FindFirstChild("Allies")
	local spawnsFolder = Workspace:FindFirstChild("ZombieSpawns")
	local mapFolder = Workspace:FindFirstChild("Map")

	if zombiesFolder then table.insert(excludeList, zombiesFolder) end
	if alliesFolder then table.insert(excludeList, alliesFolder) end
	if spawnsFolder then table.insert(excludeList, spawnsFolder) end

	-- Exclude Map subfolders except Ground and Roads
	if mapFolder then
		local buildingsFolder = mapFolder:FindFirstChild("Buildings")
		local obstaclesFolder = mapFolder:FindFirstChild("Obstacles")
		local boundariesFolder = mapFolder:FindFirstChild("Boundaries")
		local decorationsFolder = mapFolder:FindFirstChild("Decorations")
		local safeZoneFolder = mapFolder:FindFirstChild("SafeZone")

		if buildingsFolder then table.insert(excludeList, buildingsFolder) end
		if obstaclesFolder then table.insert(excludeList, obstaclesFolder) end
		if boundariesFolder then table.insert(excludeList, boundariesFolder) end
		if decorationsFolder then table.insert(excludeList, decorationsFolder) end
		if safeZoneFolder then table.insert(excludeList, safeZoneFolder) end
	end

	-- Only set filter if we have things to exclude
	if #excludeList > 0 then
		raycastParams.FilterDescendantsInstances = excludeList
	end

	local success, result = pcall(function() return Workspace:Raycast(origin, direction, raycastParams) end)

	if success and result then
		local groundPosition = result.Position
		return CFrame.new(groundPosition + Vector3.new(0, 1, 0))
	else
		-- Fallback: use spawn point position
		return CFrame.new(spawnPoint.Position + Vector3.new(0, 1, 0))
	end
end

local function createNormalZombie(spawnPoint)
	local zombie = Instance.new("Model")
	zombie.Name = "Zombie"
	zombie.Parent = zombiesFolder

	local spawnCFrame = getSafeSpawnCFrame(spawnPoint)

	-- Add HumanoidRootPart FIRST
	local humanoidRootPart = Instance.new("Part")
	humanoidRootPart.Name = "HumanoidRootPart"
	humanoidRootPart.Shape = Enum.PartType.Block
	humanoidRootPart.Size = Vector3.new(2, 2, 2)
	humanoidRootPart.Transparency = 1
	humanoidRootPart.CanCollide = false
	humanoidRootPart.CanTouch = false
	humanoidRootPart.Anchored = true
	humanoidRootPart.CFrame = spawnCFrame
	humanoidRootPart.Parent = zombie

	-- Body above root
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = Enum.PartType.Block
	body.Size = Vector3.new(3, 5, 3)
	body.Color = Color3.fromRGB(0, 150, 0)
	body.CanCollide = false
	body.CanTouch = false
	body.CanQuery = true
	body.Anchored = true
	body.CFrame = spawnCFrame * CFrame.new(0, 2.5, 0)
	body.Parent = zombie

	-- Head above body
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(4, 4, 4)
	head.Color = Color3.fromRGB(200, 0, 0)
	head.CanCollide = false
	head.CanTouch = false
	head.CanQuery = true
	head.Anchored = true
	head.CFrame = spawnCFrame * CFrame.new(0, 6, 0)
	head.Parent = zombie

	-- Hitbox surrounds head
	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Shape = Enum.PartType.Ball
	hitbox.Size = Vector3.new(6, 6, 6)
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.CanTouch = false
	hitbox.CanQuery = true
	hitbox.Anchored = true
	hitbox.CFrame = spawnCFrame * CFrame.new(0, 4, 0)
	hitbox.Parent = zombie

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = zombie
	humanoid.MaxHealth = 100
	humanoid.Health = 100
	humanoid.HealthDisplayDistance = 0
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.NameDisplayDistance = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.DisplayName = ""

	local infection = Instance.new("IntValue")
	infection.Name = "Infection"
	infection.Value = 100
	infection.Parent = zombie
	zombie:SetAttribute("MaxInfection", 100)

	local zombieType = Instance.new("StringValue")
	zombieType.Name = "ZombieType"
	zombieType.Value = "Normal"
	zombieType.Parent = zombie

	-- Set HumanoidRootPart as the primary part for model movement
	zombie.PrimaryPart = humanoidRootPart

	return zombie
end

local function createBossZombie(spawnPoint)
	local zombie = Instance.new("Model")
	zombie.Name = "BossZombie"
	zombie.Parent = zombiesFolder

	local spawnCFrame = getSafeSpawnCFrame(spawnPoint)

	-- Add HumanoidRootPart FIRST (at base)
	local humanoidRootPart = Instance.new("Part")
	humanoidRootPart.Name = "HumanoidRootPart"
	humanoidRootPart.Shape = Enum.PartType.Block
	humanoidRootPart.Size = Vector3.new(3, 3, 3)
	humanoidRootPart.Transparency = 1
	humanoidRootPart.CanCollide = false
	humanoidRootPart.CanTouch = false
	humanoidRootPart.Anchored = true
	humanoidRootPart.CFrame = spawnCFrame
	humanoidRootPart.Parent = zombie

	-- Larger body for boss
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = Enum.PartType.Block
	body.Size = Vector3.new(5, 8, 5)
	body.Color = Color3.fromRGB(100, 100, 0)
	body.CanCollide = false
	body.CanTouch = false
	body.CanQuery = true
	body.Anchored = true
	body.CFrame = spawnCFrame * CFrame.new(0, 3, 0)
	body.Parent = zombie

	-- Larger head for boss
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(6, 6, 6)
	head.Color = Color3.fromRGB(255, 100, 0) -- Orange boss color
	head.CanCollide = false
	head.CanTouch = false
	head.CanQuery = true
	head.Anchored = true
	head.CFrame = spawnCFrame * CFrame.new(0, 8, 0)
	head.Parent = zombie

	-- Larger hitbox for boss
	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Shape = Enum.PartType.Ball
	hitbox.Size = Vector3.new(8, 8, 8)
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.CanTouch = false
	hitbox.CanQuery = true
	hitbox.Anchored = true
	hitbox.CFrame = spawnCFrame * CFrame.new(0, 5, 0)
	hitbox.Parent = zombie

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = zombie
	humanoid.MaxHealth = 200
	humanoid.Health = 200
	humanoid.HealthDisplayDistance = 0
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.NameDisplayDistance = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.DisplayName = ""

	local infection = Instance.new("IntValue")
	infection.Name = "Infection"
	infection.Value = 200 -- Boss has more infection
	infection.Parent = zombie
	zombie:SetAttribute("MaxInfection", 200)

	local zombieType = Instance.new("StringValue")
	zombieType.Name = "ZombieType"
	zombieType.Value = "Boss"
	zombieType.Parent = zombie

	-- Set HumanoidRootPart as the primary part for model movement
	zombie.PrimaryPart = humanoidRootPart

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

-- ===== INFECTED ZOMBIE CONTROLLER =====
-- SINGLE OWNER of infected zombie behavior: chase, attack, damage
local DETECTION_RANGE = 100
local DAMAGE_RANGE = 6
local DAMAGE_AMOUNT = 20
local DAMAGE_COOLDOWN = 1.5
local CHASE_SPEED = 16
local ATTACK_SPEED = 8

local lastDamageTime = {}

local function damagePlayer(player, zombie)
	if not player or not player.Character then
		return
	end

	local playerHumanoid = player.Character:FindFirstChild("Humanoid")
	if not playerHumanoid then return end

	-- Skip cured allies
	if zombie.Parent == alliesFolder or zombie.Parent == Workspace:FindFirstChild("Allies") then
		return
	end

	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured.Value then
		return
	end

	-- Check cooldown
	local key = zombie:GetFullName() .. "_" .. player.UserId
	local now = tick()
	if lastDamageTime[key] and (now - lastDamageTime[key]) < DAMAGE_COOLDOWN then
		return
	end

	lastDamageTime[key] = now
	playerHumanoid:TakeDamage(DAMAGE_AMOUNT)
	print("💥 Zombie attacked " .. player.Name .. " for " .. DAMAGE_AMOUNT .. " HP (Health: " .. playerHumanoid.Health .. ")")
end

local function updateZombieAI(zombie, deltaTime)
	local humanoid = zombie:FindFirstChild("Humanoid")
	local zombieRoot = zombie:FindFirstChild("HumanoidRootPart")

	if not humanoid or not zombieRoot or humanoid.Health <= 0 then
		return false
	end

	-- Skip cured allies
	if zombie.Parent == alliesFolder or zombie.Parent == Workspace:FindFirstChild("Allies") then
		return true
	end

	if zombie:GetAttribute("IsCured") == true then
		return true
	end

	local closestPlayer = getClosestPlayer(zombieRoot.Position)

	if closestPlayer and closestPlayer.Character then
		local playerRoot = closestPlayer.Character:FindFirstChild("HumanoidRootPart")
		local playerHumanoid = closestPlayer.Character:FindFirstChild("Humanoid")

		if playerRoot and playerHumanoid and playerHumanoid.Health > 0 then
			local currentPivot = zombie:GetPivot()
			local currentPosition = currentPivot.Position

			-- Flat distance only (X/Z, ignore Y)
			local targetFlat = Vector3.new(playerRoot.Position.X, currentPosition.Y, playerRoot.Position.Z)
			local flatDistance = (targetFlat - currentPosition).Magnitude

			if flatDistance > DAMAGE_RANGE then
				-- CHASE state: use pathfinding to avoid walls

				-- Initialize pathfinding data if needed
				if not zombiePathData[zombie] then
					zombiePathData[zombie] = {
						waypoints = nil,
						currentWaypointIndex = 1,
						lastPathTime = 0,
						lastTargetPosition = playerRoot.Position
					}
				end

				local pathData = zombiePathData[zombie]
				local now = tick()

				-- Recompute path every 0.75 seconds or if player moved significantly
				local playerMoved = (playerRoot.Position - pathData.lastTargetPosition).Magnitude > 10
				if now - pathData.lastPathTime > 0.75 or playerMoved then
					pathData.lastPathTime = now
					pathData.lastTargetPosition = playerRoot.Position
					pathData.currentWaypointIndex = 1

					-- Try to compute path
					local waypoints = computePathToTarget(zombie, playerRoot.Position)
					if waypoints then
						pathData.waypoints = waypoints
					end
				end

				-- Follow waypoints if path exists
				if pathData.waypoints and #pathData.waypoints > 0 and pathData.currentWaypointIndex <= #pathData.waypoints then
					local waypoint = pathData.waypoints[pathData.currentWaypointIndex]
					local waypointPos = waypoint.Position

					local direction = (waypointPos - currentPosition)
					local distToWaypoint = direction.Magnitude

					-- Move toward waypoint
					if distToWaypoint > 0.5 then
						local moveStep = math.min(CHASE_SPEED * deltaTime, distToWaypoint)
						local newPosition = currentPosition + direction.Unit * moveStep
						local newCFrame = CFrame.lookAt(newPosition, waypointPos)
						zombie:PivotTo(newCFrame)
					else
						-- Close to waypoint, advance to next
						pathData.currentWaypointIndex = pathData.currentWaypointIndex + 1
					end
				else
					-- No path; check line of sight and move only if clear
					if hasLineOfSight(currentPosition, playerRoot.Position) then
						local direction = (targetFlat - currentPosition)
						if direction.Magnitude > 0.1 then
							local moveStep = math.min(CHASE_SPEED * deltaTime, direction.Magnitude)
							local newPosition = currentPosition + direction.Unit * moveStep
							local newCFrame = CFrame.lookAt(newPosition, targetFlat)
							zombie:PivotTo(newCFrame)
						end
					end
				end
			else
				-- ATTACK state: stay near player and damage
				local lookAt = CFrame.lookAt(currentPosition, targetFlat)
				zombie:PivotTo(lookAt)
				damagePlayer(closestPlayer, zombie)
			end
		end
	end

	return true
end

local function updateWaveUI()
	-- Update wave number display for all players
	for _, player in pairs(Players:GetPlayers()) do
		if player.Character then
			local playerGui = player:FindFirstChild("PlayerGui")
			if playerGui then
				local statsGui = playerGui:FindFirstChild("StatsGui")
				if statsGui then
					-- Remove old wave label if exists
					local oldLabel = statsGui:FindFirstChild("WaveLabel")
					if oldLabel then
						oldLabel:Destroy()
					end

					-- Create new wave label
					local waveLabel = Instance.new("TextLabel")
					waveLabel.Name = "WaveLabel"
					waveLabel.Size = UDim2.new(0, 150, 0, 30)
					waveLabel.Position = UDim2.new(0, 10, 0, 10)
					waveLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
					waveLabel.BackgroundTransparency = 0.3
					waveLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
					waveLabel.TextSize = 18
					waveLabel.Font = Enum.Font.GothamBold
					waveLabel.Text = "Wave: " .. currentWave
					waveLabel.Parent = statsGui
				end
			end
		end
	end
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

	-- Update wave UI
	updateWaveUI()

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

	-- Show completion message to all players
	for _, player in pairs(Players:GetPlayers()) do
		if player.Character then
			local playerGui = player:FindFirstChild("PlayerGui")
			if playerGui then
				local statsGui = playerGui:FindFirstChild("StatsGui")
				if not statsGui then
					statsGui = Instance.new("ScreenGui")
					statsGui.Name = "StatsGui"
					statsGui.ResetOnSpawn = false
					statsGui.Parent = playerGui
				end

				-- Remove old wave complete message if exists
				local oldMessage = statsGui:FindFirstChild("WaveCompleteMessage")
				if oldMessage then
					oldMessage:Destroy()
				end

				-- Create wave complete message
				local waveCompleteLabel = Instance.new("TextLabel")
				waveCompleteLabel.Name = "WaveCompleteMessage"
				waveCompleteLabel.Size = UDim2.new(0, 400, 0, 80)
				waveCompleteLabel.Position = UDim2.new(0.5, -200, 0.5, -100)
				waveCompleteLabel.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
				waveCompleteLabel.BackgroundTransparency = 0.3
				waveCompleteLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
				waveCompleteLabel.TextSize = 32
				waveCompleteLabel.Font = Enum.Font.GothamBold
				waveCompleteLabel.Text = "WAVE " .. currentWave .. " COMPLETE"
				waveCompleteLabel.Parent = statsGui

				-- Countdown
				for countdown = 5, 1, -1 do
					wait(1)
					waveCompleteLabel.Text = "NEXT WAVE IN " .. countdown
				end

				waveCompleteLabel:Destroy()
			end
		end
	end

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

-- Listen to zombie folder changes (cured zombies removed from active zombie list)
zombiesFolder.ChildRemoved:Connect(function(child)
	-- Clean up pathfinding data for removed zombie
	if zombiePathData[child] then
		zombiePathData[child] = nil
	end

	if waveActive then
		zombiesDefeated = zombiesDefeated + 1
		if zombiesDefeated >= zombiesInWave then
			completeWave()
		end
	end
end)

-- Main AI update loop
RunService.Heartbeat:Connect(function(deltaTime)
	for _, zombie in pairs(zombiesFolder:GetChildren()) do
		if zombie:IsA("Model") then
			updateZombieAI(zombie, deltaTime)
		end
	end
end)

-- Start the first wave when ready
wait(1)

-- Wait for at least one player with a character to load
local function waitForPlayerReady()
	while #Players:GetPlayers() == 0 do
		wait(0.1)
	end

	local player = Players:GetPlayers()[1]
	while not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") do
		wait(0.1)
	end

	print("✓ Player loaded with character. Starting wave...")
end

waitForPlayerReady()
startWave(1)

print("✓ WaveSystem loaded")
