local Workspace = game:GetService("Workspace")
local zombiesFolder = Workspace:WaitForChild("Zombies")
local alliesFolder = Workspace:WaitForChild("Allies")

local function createHealthBar(zombie)
	local head = zombie:FindFirstChild("Head")
	if not head then return end

	-- FIRST CHECK: If bar already exists on this head, don't create another
	if head:FindFirstChild("InfectionBar") then return end
	
	-- Skip if already cured
	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured.Value then return end
	
	-- Skip if not in Zombies folder
	if zombie.Parent ~= zombiesFolder then return end

	local infection = zombie:FindFirstChild("Infection")
	if not infection then return end

	-- Ensure MaxInfection attribute exists
	if not zombie:GetAttribute("MaxInfection") then
		local zombieType = zombie:FindFirstChild("ZombieType")
		if zombieType and zombieType.Value == "Boss" then
			zombie:SetAttribute("MaxInfection", 200)
		else
			zombie:SetAttribute("MaxInfection", 100)
		end
	end

	local maxInfection = zombie:GetAttribute("MaxInfection") or 100

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "InfectionBar"
	billboardGui.Size = UDim2.new(8, 0, 2, 0)
	billboardGui.MaxDistance = 300
	billboardGui.StudsOffset = Vector3.new(0, 3, 0)
	billboardGui.Parent = head

	local bgBar = Instance.new("Frame")
	bgBar.Name = "Background"
	bgBar.Size = UDim2.new(1, 0, 0.5, 0)
	bgBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	bgBar.BorderSizePixel = 2
	bgBar.BorderColor3 = Color3.fromRGB(0, 0, 0)
	bgBar.Parent = billboardGui

	local infectionBar = Instance.new("Frame")
	infectionBar.Name = "Bar"
	infectionBar.Size = UDim2.new(1, 0, 1, 0)
	infectionBar.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
	infectionBar.BorderSizePixel = 0
	infectionBar.Parent = bgBar

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Text"
	textLabel.Size = UDim2.new(1, 0, 0.5, 0)
	textLabel.Position = UDim2.new(0, 0, 0.5, 0)
	textLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	textLabel.BorderSizePixel = 0
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextSize = 24
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Parent = billboardGui

	local function updateBar()
		if not billboardGui or not billboardGui.Parent then return end

		local isCuredCheck = zombie:FindFirstChild("IsCured")
		if isCuredCheck and isCuredCheck.Value then
			billboardGui:Destroy()
			return
		end
		
		if zombie.Parent ~= zombiesFolder then
			billboardGui:Destroy()
			return
		end

		local current = infection.Value
		local maxVal = zombie:GetAttribute("MaxInfection") or 100
		local percent = math.clamp(current / maxVal, 0, 1)
		
		if current > 0 and percent == 0 then
			percent = 0.01
		end
		
		infectionBar.Size = UDim2.new(percent, 0, 1, 0)

		local r, g, b
		if percent > 0.66 then
			r, g, b = 255, 100, 0
		elseif percent > 0.33 then
			r, g, b = 255, 200, 0
		else
			r, g, b = 0, 200, 100
		end
		infectionBar.BackgroundColor3 = Color3.fromRGB(r, g, b)

		textLabel.Text = "Infection: " .. current .. "/" .. maxVal
	end

	infection.Changed:Connect(updateBar)
	updateBar()
end

local function createAllyLabel(ally)
	local head = ally:FindFirstChild("Head")
	if not head then return end
	
	-- Destroy all existing GUIs immediately
	for _, gui in ipairs(head:GetChildren()) do
		if gui:IsA("BillboardGui") then
			gui:Destroy()
		end
	end

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "AllyLabel"
	billboardGui.Size = UDim2.new(4, 0, 1, 0)
	billboardGui.MaxDistance = 200
	billboardGui.StudsOffset = Vector3.new(0, 4, 0)
	billboardGui.Parent = head

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Text"
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
	textLabel.BorderSizePixel = 0
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextSize = 18
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Text = "ALLY"
	textLabel.Parent = billboardGui
end


-- Cleanup: Disable default humanoid display on all existing zombies and allies
local function disableDefaultDisplay(humanoid)
	if humanoid then
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.HealthDisplayDistance = 0
		humanoid.NameDisplayDistance = 0
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.DisplayName = ""
	end
end

for _, zombie in pairs(zombiesFolder:GetChildren()) do
	if zombie:IsA("Model") then
		local humanoid = zombie:FindFirstChild("Humanoid")
		disableDefaultDisplay(humanoid)
	end
end

for _, ally in pairs(alliesFolder:GetChildren()) do
	if ally:IsA("Model") then
		local humanoid = ally:FindFirstChild("Humanoid")
		disableDefaultDisplay(humanoid)
	end
end

-- Only use ChildAdded - no for loops to prevent race conditions
zombiesFolder.ChildAdded:Connect(function(zombie)
	if zombie:IsA("Model") then
		task.wait(0.1)
		createHealthBar(zombie)
	end
end)

alliesFolder.ChildAdded:Connect(function(ally)
	if ally:IsA("Model") then
		createAllyLabel(ally)
	end
end)

print("✓ HealthBarSystem loaded - using only Infection level")
