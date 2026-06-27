-- ZombieVisibilityDebug
-- DISABLED - spawn points are now fixed and visible
-- Location: ServerScriptService/Systems/ZombieVisibilityDebug

if true then return end

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- ===== LOG SPAWN POINTS =====
print("\n=== ZOMBIE SPAWN POINTS ===")
local spawnsFolder = Workspace:FindFirstChild("ZombieSpawns")
if spawnsFolder then
	for _, spawn in pairs(spawnsFolder:GetChildren()) do
		print("  Spawn: " .. spawn.Name .. " at " .. tostring(spawn.Position))
	end
else
	print("  ERROR: ZombieSpawns folder not found!")
end

-- ===== LOG PLAYER POSITION =====
wait(2) -- Wait for player to spawn
local player = Players:FindFirstChild("RiggzJ")
if player and player.Character then
	local playerRoot = player.Character:FindFirstChild("HumanoidRootPart")
	if playerRoot then
		print("\n=== PLAYER SPAWN ===")
		print("  Player position: " .. tostring(playerRoot.Position))
		print("  Player facing: " .. tostring(playerRoot.CFrame.LookVector))
	end
end

-- ===== MAKE SPAWN POINTS VISIBLE FOR DEBUGGING =====
if spawnsFolder then
	for _, spawn in pairs(spawnsFolder:GetChildren()) do
		spawn.Transparency = 0.3 -- Make visible
		spawn.Color = Color3.fromRGB(255, 255, 0) -- Bright yellow
		spawn.CanCollide = false

		-- Add floating label
		local label = Instance.new("BillboardGui")
		label.Name = "SpawnLabel"
		label.Size = UDim2.new(0, 100, 0, 30)
		label.StudsOffset = Vector3.new(0, 5, 0)
		label.MaxDistance = 150
		label.Parent = spawn

		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 0.3
		textLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
		textLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
		textLabel.TextSize = 12
		textLabel.Font = Enum.Font.GothamBold
		textLabel.Text = "ZOMBIE SPAWN"
		textLabel.Parent = label
	end
end

-- ===== MONITOR ZOMBIE SPAWNING =====
print("\n=== MONITORING ZOMBIE SPAWNING ===")
local zombiesFolder = Workspace:FindFirstChild("Zombies")
if zombiesFolder then
	zombiesFolder.ChildAdded:Connect(function(zombie)
		local head = zombie:FindFirstChild("Head")
		local body = zombie:FindFirstChild("Body")

		if head then
			-- Make zombie visible with neon colors
			head.Color = Color3.fromRGB(255, 0, 0) -- Bright red
			head.Material = Enum.Material.Neon

			-- Add label above zombie
			local label = Instance.new("BillboardGui")
			label.Name = "ZombieLabel"
			label.Size = UDim2.new(0, 80, 0, 30)
			label.StudsOffset = Vector3.new(0, 6, 0)
			label.MaxDistance = 150
			label.Parent = head

			local textLabel = Instance.new("TextLabel")
			textLabel.Size = UDim2.new(1, 0, 1, 0)
			textLabel.BackgroundTransparency = 0.3
			textLabel.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
			textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			textLabel.TextSize = 12
			textLabel.Font = Enum.Font.GothamBold
			textLabel.Text = "INFECTED"
			textLabel.Parent = label
		end

		if body then
			body.Color = Color3.fromRGB(0, 255, 0) -- Bright green
			body.Material = Enum.Material.Neon
		end

		print("  Zombie spawned: " .. zombie.Name .. " at " .. tostring(zombie:FindFirstChild("Head") and zombie.Head.Position or "unknown"))

		if player and player.Character then
			local playerRoot = player.Character:FindFirstChild("HumanoidRootPart")
			if playerRoot and head then
				local distance = (playerRoot.Position - head.Position).Magnitude
				print("    Distance from player: " .. math.floor(distance) .. " studs")
			end
		end
	end)
else
	print("  ERROR: Zombies folder not found!")
end

-- ===== CONTINUOUS MONITORING =====
local lastLogTime = tick()
RunService.Heartbeat:Connect(function()
	local now = tick()
	if now - lastLogTime >= 5 then -- Log every 5 seconds
		lastLogTime = now

		if player and player.Character then
			local playerRoot = player.Character:FindFirstChild("HumanoidRootPart")
			if playerRoot then
				print("\n--- Heartbeat Check ---")
				print("Player at: " .. tostring(playerRoot.Position))

				if zombiesFolder then
					local zombieCount = #zombiesFolder:GetChildren()
					print("Active zombies: " .. zombieCount)

					for i, zombie in pairs(zombiesFolder:GetChildren()) do
						local head = zombie:FindFirstChild("Head")
						if head then
							local distance = (playerRoot.Position - head.Position).Magnitude
							print("  Zombie " .. i .. ": " .. tostring(head.Position) .. " (distance: " .. math.floor(distance) .. ")")
						end
					end
				end
			end
		end
	end
end)

print("✓ ZombieVisibilityDebug loaded - temporary debug markers active")
