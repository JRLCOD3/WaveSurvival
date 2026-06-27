local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local function createPlayerHealthBar(character)
	local humanoid = character:WaitForChild("Humanoid")
	local head = character:FindFirstChild("Head")

	if not head then return end

	-- Create BillboardGui for health bar
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "PlayerHealthBar"
	billboardGui.Size = UDim2.new(0, 140, 0, 35)
	billboardGui.StudsOffset = Vector3.new(0, 3.5, 0)
	billboardGui.MaxDistance = 80
	billboardGui.AlwaysOnTop = true
	billboardGui.Parent = head

	-- Create background frame
	local backgroundFrame = Instance.new("Frame")
	backgroundFrame.Size = UDim2.new(1, 0, 1, 0)
	backgroundFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	backgroundFrame.BackgroundTransparency = 0.4
	backgroundFrame.BorderSizePixel = 1
	backgroundFrame.BorderColor3 = Color3.fromRGB(100, 100, 100)
	backgroundFrame.Parent = billboardGui

	-- Create health bar (green bar that shrinks)
	local healthBar = Instance.new("Frame")
	healthBar.Name = "HealthBar"
	healthBar.Size = UDim2.new(1, 0, 1, 0)
	healthBar.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
	healthBar.BorderSizePixel = 0
	healthBar.Parent = backgroundFrame

	-- Create text label showing health value
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "HealthText"
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextSize = 12
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Text = "Health: " .. math.floor(humanoid.Health) .. "/" .. humanoid.MaxHealth
	textLabel.Parent = backgroundFrame

	-- Update health bar when health changes
	local function updateHealthBar()
		local healthPercent = math.max(0, humanoid.Health / humanoid.MaxHealth)
		healthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
		textLabel.Text = "Health: " .. math.floor(humanoid.Health) .. "/" .. humanoid.MaxHealth

		-- Change color based on health level
		if healthPercent > 0.5 then
			healthBar.BackgroundColor3 = Color3.fromRGB(100, 255, 100)  -- Green
		elseif healthPercent > 0.25 then
			healthBar.BackgroundColor3 = Color3.fromRGB(255, 200, 0)    -- Yellow
		else
			healthBar.BackgroundColor3 = Color3.fromRGB(255, 100, 100)  -- Red
		end
	end

	-- Connect to health changes
	humanoid.HealthChanged:Connect(updateHealthBar)

	-- Initial update
	updateHealthBar()
end

-- Handle new players
local function onPlayerAdded(player)
	if player.Character then
		createPlayerHealthBar(player.Character)
	end

	player.CharacterAdded:Connect(createPlayerHealthBar)
end

-- Initialize for existing players
for _, player in pairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)

print("✓ PlayerHealthBarSystem loaded")
