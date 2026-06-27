-- PlayerStatsSystem
-- Manages player statistics: Coins and PopulationSaved
-- Location: ServerScriptService/Systems/PlayerStatsSystem

local Players = game:GetService("Players")

local function initializePlayerStats(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = leaderstats

	local populationSaved = Instance.new("IntValue")
	populationSaved.Name = "PopulationSaved"
	populationSaved.Value = 0
	populationSaved.Parent = leaderstats

	print("✓ Stats initialized for player: " .. player.Name)
end

local function setupCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")

	-- Set health to max
	humanoid.MaxHealth = 100
	humanoid.Health = 100

	-- Disable default health regeneration script
	local healthScript = character:FindFirstChild("Health")
	if healthScript and healthScript:IsA("Script") then
		healthScript:Destroy()
	end
end

local function onPlayerAdded(player)
	initializePlayerStats(player)

	-- Setup character on spawn
	if player.Character then
		setupCharacter(player.Character)
	end

	player.CharacterAdded:Connect(setupCharacter)
end

local function onPlayerRemoving(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		leaderstats:Destroy()
	end
end

-- Initialize for existing players
for _, player in pairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

print("✓ PlayerStatsSystem loaded")
