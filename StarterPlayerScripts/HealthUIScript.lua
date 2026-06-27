local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- Wait for humanoid
local humanoid = character:WaitForChild("Humanoid")

-- Create or find the UI
local playerGui = player:WaitForChild("PlayerGui")
local screenGui = playerGui:FindFirstChild("StatsGui")

if not screenGui then
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "StatsGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
end

-- Create health label
local healthLabel = Instance.new("TextLabel")
healthLabel.Name = "HealthLabel"
healthLabel.Size = UDim2.new(0, 150, 0, 30)
healthLabel.Position = UDim2.new(0, 10, 0, 80)  -- Below Coins label
healthLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
healthLabel.BackgroundTransparency = 0.3
healthLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
healthLabel.TextSize = 16
healthLabel.Font = Enum.Font.GothamBold
healthLabel.Text = "Health: " .. math.floor(humanoid.Health) .. "/" .. humanoid.MaxHealth
healthLabel.Parent = screenGui

-- Update health label when humanoid health changes
humanoid.HealthChanged:Connect(function(health)
	healthLabel.Text = "Health: " .. math.floor(health) .. "/" .. humanoid.MaxHealth
end)

-- Handle death
humanoid.Died:Connect(function()
	print("☠ Player was overwhelmed by infected.")

	-- Show death message on screen
	local deathMessage = Instance.new("TextLabel")
	deathMessage.Name = "DeathMessage"
	deathMessage.Size = UDim2.new(0, 400, 0, 100)
	deathMessage.Position = UDim2.new(0.5, -200, 0.5, -50)
	deathMessage.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	deathMessage.BackgroundTransparency = 0.5
	deathMessage.TextColor3 = Color3.fromRGB(255, 0, 0)
	deathMessage.TextSize = 40
	deathMessage.Font = Enum.Font.GothamBold
	deathMessage.Text = "YOU WERE OVERWHELMED"
	deathMessage.Parent = screenGui
end)

-- Handle respawn
player.CharacterAdded:Connect(function(newCharacter)
	-- Clean up old script and restart for new character
	script:Destroy()
end)
