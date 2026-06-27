local Workspace = game:GetService("Workspace")
local PlayersService = game:GetService("Players")
local RunService = game:GetService("RunService")

local zombiesFolder = Workspace:WaitForChild("Zombies")

local DAMAGE_RANGE = 6  -- Distance in studs for proximity damage
local DAMAGE_AMOUNT = 20  -- Increased for testing (5 hits to kill)
local DAMAGE_COOLDOWN = 1.5  -- Seconds between hits per zombie

-- Track last damage time per zombie per player
-- Key format: zombie:GetDebugId() .. "_" .. player.UserId
local lastDamageTimes = {}

local function damagePlayer(player, zombie)
	if not zombie:FindFirstChild("Humanoid") then return end

	-- Skip if zombie is an ally (in Workspace.Allies)
	if zombie.Parent == Workspace:FindFirstChild("Allies") then
		return
	end

	-- Skip cured allies (just in case)
	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured.Value then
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

-- DISABLED: Damage logic moved to WaveSystem/updateZombieAI for unified zombie behavior control
-- RunService.Heartbeat:Connect(function()
-- 	-- Zombie damage is now handled by WaveSystem
-- end)

print("✓ DamageSystem loaded")
