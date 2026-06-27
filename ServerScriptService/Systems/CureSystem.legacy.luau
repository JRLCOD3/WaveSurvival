local Workspace = game:GetService("Workspace")
local zombiesFolder = Workspace:WaitForChild("Zombies")
local alliesFolder = Workspace:WaitForChild("Allies")
local players = game:GetService("Players")

local MAX_ACTIVE_ALLIES_PER_PLAYER = 3

-- Count active allies for a player
local function countActiveAllies(userId)
	local count = 0
	for _, ally in pairs(alliesFolder:GetChildren()) do
		if ally:IsA("Model") then
			local ownerUserId = ally:FindFirstChild("OwnerUserId")
			if ownerUserId and ownerUserId.Value == userId then
				count = count + 1
			end
		end
	end
	return count
end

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
			local curedByPlayer = nil
			for _, player in pairs(players:GetPlayers()) do
				curedByPlayer = player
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

			-- Award coins and population saved FIRST (before any branching logic)
			for _, player in pairs(players:GetPlayers()) do
				local leaderstats = player:FindFirstChild("leaderstats")
				if leaderstats then
					local coins = leaderstats:FindFirstChild("Coins")
					local populationSaved = leaderstats:FindFirstChild("PopulationSaved")

					if coins then coins.Value = coins.Value + 100 end
					if populationSaved then populationSaved.Value = populationSaved.Value + 1 end
				end
			end

			-- CHECK ALLY COUNT BEFORE MAKING ANY VISUAL CHANGES
			local activeAllies = countActiveAllies(ownerUserId.Value)

			if activeAllies < MAX_ACTIVE_ALLIES_PER_PLAYER then
				-- === ACTIVE ALLY PATH ===
				-- Change to friendly blue/neon color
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

				-- Move to allies folder
				zombie.Parent = alliesFolder

				-- Remove infection bar
				local billboard = zombie:FindFirstChildOfClass("BillboardGui")
				if billboard then
					billboard:Destroy()
				end

				print("✓ Zombie CURED! +100 Coins, +1 PopulationSaved (Ally " .. (activeAllies + 1) .. "/3)")

			else
				-- === OVERFLOW RESCUE PATH ===
				-- Never move to Workspace/Allies, never show as ally

				-- Change to friendly color (light green for rescued)
				local humanoidRootPart = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
				if humanoidRootPart then
					humanoidRootPart.Color = Color3.fromRGB(100, 200, 100)
					humanoidRootPart.Material = Enum.Material.SmoothPlastic
				end

				for _, part in pairs(zombie:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Color = Color3.fromRGB(100, 200, 100)
						part.Material = Enum.Material.SmoothPlastic
					end
				end

				-- Remove infection bar
				local billboard = zombie:FindFirstChildOfClass("BillboardGui")
				if billboard then
					billboard:Destroy()
				end

				-- Show RESCUED label
				local head = zombie:FindFirstChild("Head")
				if head then
					-- Destroy any existing BillboardGuis
					for _, gui in ipairs(head:GetChildren()) do
						if gui:IsA("BillboardGui") then
							gui:Destroy()
						end
					end

					-- Create RESCUED label
					local rescuedGui = Instance.new("BillboardGui")
					rescuedGui.Name = "RescuedLabel"
					rescuedGui.Size = UDim2.new(4, 0, 1, 0)
					rescuedGui.MaxDistance = 100
					rescuedGui.StudsOffset = Vector3.new(0, 4, 0)
					rescuedGui.Parent = head

					local textLabel = Instance.new("TextLabel")
					textLabel.Name = "Text"
					textLabel.Size = UDim2.new(1, 0, 1, 0)
					textLabel.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
					textLabel.BorderSizePixel = 0
					textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
					textLabel.TextSize = 16
					textLabel.Font = Enum.Font.GothamBold
					textLabel.Text = "RESCUED"
					textLabel.Parent = rescuedGui
				end

				-- Fade out and destroy (1 second fade)
				task.spawn(function()
					local startTime = tick()
					local fadeDuration = 1.0

					while zombie and zombie.Parent do
						local elapsed = tick() - startTime
						local progress = math.min(elapsed / fadeDuration, 1.0)

						-- Fade transparency
						for _, part in pairs(zombie:GetDescendants()) do
							if part:IsA("BasePart") then
								part.Transparency = progress
							end
						end

						-- Also fade the head for visual consistency
						local head = zombie:FindFirstChild("Head")
						if head then
							head.Transparency = progress
						end

						if progress >= 1.0 then
							break
						end

						task.wait(0.016) -- ~60fps
					end

					-- Destroy after fade completes
					if zombie and zombie.Parent then
						zombie:Destroy()
					end
				end)

				print("✓ Zombie CURED! +100 Coins, +1 PopulationSaved (RESCUED - evacuated)")
			end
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

-- Cleanup existing overflow allies on startup
local function cleanupOverflowAllies()
	local playerAlliesCounts = {}
	local alliesByPlayer = {}

	-- Group allies by player
	for _, ally in pairs(alliesFolder:GetChildren()) do
		if ally:IsA("Model") then
			local ownerUserId = ally:FindFirstChild("OwnerUserId")
			if ownerUserId then
				local userId = ownerUserId.Value
				if not playerAlliesCounts[userId] then
					playerAlliesCounts[userId] = 0
					alliesByPlayer[userId] = {}
				end
				playerAlliesCounts[userId] = playerAlliesCounts[userId] + 1
				table.insert(alliesByPlayer[userId], ally)
			end
		end
	end

	-- Destroy overflow allies
	local totalDestroyed = 0
	for userId, allies in pairs(alliesByPlayer) do
		if #allies > MAX_ACTIVE_ALLIES_PER_PLAYER then
			for i = MAX_ACTIVE_ALLIES_PER_PLAYER + 1, #allies do
				allies[i]:Destroy()
				totalDestroyed = totalDestroyed + 1
			end
		end
	end

	if totalDestroyed > 0 then
		print("✓ Cleaned up " .. totalDestroyed .. " overflow allies from previous session")
	end
end

cleanupOverflowAllies()

print("✓ CureSystem loaded")
