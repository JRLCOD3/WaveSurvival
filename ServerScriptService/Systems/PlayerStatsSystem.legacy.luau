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

local function onPlayerAdded(player)
	initializePlayerStats(player)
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
