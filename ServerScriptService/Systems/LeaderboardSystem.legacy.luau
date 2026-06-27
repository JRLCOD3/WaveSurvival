-- LeaderboardSystem
-- Tracks player scores and stats
-- Location: ServerScriptService/Systems/LeaderboardSystem

local Players = game:GetService("Players")

local leaderboard = Instance.new("Folder")
leaderboard.Name = "Leaderboard"
leaderboard.Parent = game.ServerStorage

local function updateLeaderboard(player)
	local stats = player:FindFirstChild("Stats")
	if not stats then return end

	local coins = stats:FindFirstChild("Coins")
	local population = stats:FindFirstChild("PopulationSaved")
	
	if not coins or not population then return end

	-- Calculate score
	local score = coins.Value + (population.Value * 10)

	-- Find or create player entry
	local playerEntry = leaderboard:FindFirstChild(player.Name)
	if not playerEntry then
		playerEntry = Instance.new("Folder")
		playerEntry.Name = player.Name
		playerEntry.Parent = leaderboard
	end

	local scoreValue = playerEntry:FindFirstChild("Score")
	if not scoreValue then
		scoreValue = Instance.new("IntValue")
		scoreValue.Name = "Score"
		scoreValue.Parent = playerEntry
	end
	scoreValue.Value = score

	local coinsValue = playerEntry:FindFirstChild("Coins")
	if not coinsValue then
		coinsValue = Instance.new("IntValue")
		coinsValue.Name = "Coins"
		coinsValue.Parent = playerEntry
	end
	coinsValue.Value = coins.Value

	local populationValue = playerEntry:FindFirstChild("Population")
	if not populationValue then
		populationValue = Instance.new("IntValue")
		populationValue.Name = "Population"
		populationValue.Parent = playerEntry
	end
	populationValue.Value = population.Value
end

Players.PlayerAdded:Connect(function(player)
	wait(1)
	local stats = player:FindFirstChild("Stats")
	if stats then
		local coins = stats:FindFirstChild("Coins")
		local population = stats:FindFirstChild("PopulationSaved")
		
		if coins then
			coins.Changed:Connect(function()
				updateLeaderboard(player)
			end)
		end
		
		if population then
			population.Changed:Connect(function()
				updateLeaderboard(player)
			end)
		end
	end
end)

print("✓ LeaderboardSystem loaded")
