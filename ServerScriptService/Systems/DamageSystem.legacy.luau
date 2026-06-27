local Workspace = game:GetService("Workspace")
local PlayersService = game:GetService("Players")
local RunService = game:GetService("RunService")

local zombiesFolder = Workspace:WaitForChild("Zombies")

local DAMAGE_RANGE = 6  -- Distance in studs for proximity damage
local DAMAGE_AMOUNT = 10
local DAMAGE_COOLDOWN = 1.5  -- Seconds between hits per zombie

-- Track last damage time per zombie per player
-- Key format: zombie:GetDebugId() .. "_" .. player.UserId
local lastDamageTimes = {}

local function damagePlayer(player, zombie)
	if not zombie:FindFirstChild("Humanoid") then return end

	-- Skip cured allies
	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured.Value then
		print("⊘ Skipped cured ally: " .. zombie.Name)
		return
	end

	-- Get player humanoid
	local playerChar = player.Character
	if not playerChar then return end

	local humanoid = playerChar:FindFirstChild("Humanoid")
	if not humanoid then return end

	-- Check cooldown
	local key = zombie:GetFullName() .. "_" .. player.UserId
	local currentTime = os.clock()

	if lastDamageTimes[key] and (currentTime - lastDamageTimes[key]) < DAMAGE_COOLDOWN then
		return
	end

	-- Apply damage
	lastDamageTimes[key] = currentTime
	humanoid:TakeDamage(DAMAGE_AMOUNT)
	print("💥 Damaged player: " .. player.Name .. " for " .. DAMAGE_AMOUNT .. " HP (Health: " .. humanoid.Health .. ")")

	-- Check if player died
	if humanoid.Health <= 0 then
		print("☠ Player was overwhelmed by infected.")
	end
end

-- Distance-based proximity damage system
RunService.Heartbeat:Connect(function()
	local players = PlayersService:GetPlayers()
	local zombies = zombiesFolder:GetChildren()

	for _, player in pairs(players) do
		if not player.Character then continue end

		local playerRoot = player.Character:FindFirstChild("HumanoidRootPart")
		if not playerRoot then continue end

		for _, zombie in pairs(zombies) do
			if not zombie:IsA("Model") then continue end

			-- Find zombie root part (try HumanoidRootPart, then PrimaryPart, then Head, then Body)
			local zombieRoot = zombie:FindFirstChild("HumanoidRootPart")
			if not zombieRoot then
				zombieRoot = zombie:FindFirstChild("Head")
			end
			if not zombieRoot then
				zombieRoot = zombie:FindFirstChild("Body")
			end
			if not zombieRoot then
				zombieRoot = zombie.PrimaryPart
			end

			if not zombieRoot then continue end

			-- Calculate distance
			local distance = (playerRoot.Position - zombieRoot.Position).Magnitude

			-- Apply damage if in range
			if distance <= DAMAGE_RANGE then
				print("🧟 Zombie near player: " .. player.Name .. " distance: " .. math.floor(distance) .. " studs")
				damagePlayer(player, zombie)
			end
		end
	end
end)

print("✓ DamageSystem loaded")
