-- CureSystem
-- Rescue-only cure flow. Cured zombies are evacuated instead of becoming follower allies.

local players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local zombiesFolder = Workspace:WaitForChild("Zombies")
local alliesFolder = Workspace:WaitForChild("Allies")

local RESCUE_FADE_DURATION = 1.0

local function clearAlliesFolder()
	for _, ally in ipairs(alliesFolder:GetChildren()) do
		ally:Destroy()
	end
end

clearAlliesFolder()
print("Ally systems disabled; rescue-only mode active.")

local function getCreditedPlayer(zombie)
	local lastCurerUserId = zombie:FindFirstChild("LastCurerUserId")
	if lastCurerUserId and lastCurerUserId:IsA("ValueBase") and lastCurerUserId.Value ~= 0 then
		local player = players:GetPlayerByUserId(lastCurerUserId.Value)
		if player then
			return player
		end
	end

	for _, player in ipairs(players:GetPlayers()) do
		return player
	end
	return nil
end

local function awardRescue(player)
	if not player then return end
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return end

	local coins = leaderstats:FindFirstChild("Coins")
	local populationSaved = leaderstats:FindFirstChild("PopulationSaved")
	if coins then coins.Value += 100 end
	if populationSaved then populationSaved.Value += 1 end
end

local function removeInfectionMeter(zombie)
	for _, desc in ipairs(zombie:GetDescendants()) do
		if desc:IsA("BillboardGui") and (desc.Name == "InfectionMeter" or desc.Name == "HealthBar" or desc.Name == "InfectionBar") then
			desc:Destroy()
		end
	end
end

local function setRescuedAppearance(zombie)
	for _, part in ipairs(zombie:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Color = Color3.fromRGB(95, 225, 190)
			part.Material = Enum.Material.SmoothPlastic
			part.CanCollide = false
			part.CanTouch = false
		end
	end
end

local function showRescuedLabel(zombie)
	local head = zombie:FindFirstChild("Head") or zombie:FindFirstChild("Body") or zombie:FindFirstChild("HumanoidRootPart")
	if not head then return end

	for _, child in ipairs(head:GetChildren()) do
		if child:IsA("BillboardGui") then
			child:Destroy()
		end
	end

	local rescuedGui = Instance.new("BillboardGui")
	rescuedGui.Name = "RescuedLabel"
	rescuedGui.Size = UDim2.new(4, 0, 1, 0)
	rescuedGui.MaxDistance = 100
	rescuedGui.StudsOffset = Vector3.new(0, 4, 0)
	rescuedGui.Parent = head

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Text"
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.BorderSizePixel = 0
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextStrokeTransparency = 0.25
	textLabel.TextStrokeColor3 = Color3.fromRGB(20, 110, 95)
	textLabel.TextSize = 16
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Text = "RESCUED"
	textLabel.Parent = rescuedGui
end

local function fadeAndDestroy(zombie)
	task.spawn(function()
		local startTime = os.clock()
		while zombie and zombie.Parent do
			local progress = math.min((os.clock() - startTime) / RESCUE_FADE_DURATION, 1)
			for _, desc in ipairs(zombie:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.Transparency = math.max(desc.Transparency, progress)
				elseif desc:IsA("TextLabel") then
					desc.TextTransparency = progress
					desc.TextStrokeTransparency = math.max(desc.TextStrokeTransparency, progress)
				end
			end
			if progress >= 1 then break end
			task.wait(0.05)
		end
		if zombie and zombie.Parent then
			zombie:Destroy()
		end
	end)
end

local function ensureValues(zombie)
	local isCured = zombie:FindFirstChild("IsCured")
	if not isCured then
		isCured = Instance.new("BoolValue")
		isCured.Name = "IsCured"
		isCured.Value = false
		isCured.Parent = zombie
	end

	local ownerUserId = zombie:FindFirstChild("OwnerUserId")
	if not ownerUserId then
		ownerUserId = Instance.new("IntValue")
		ownerUserId.Name = "OwnerUserId"
		ownerUserId.Value = 0
		ownerUserId.Parent = zombie
	end

	local lastCurerUserId = zombie:FindFirstChild("LastCurerUserId")
	if not lastCurerUserId then
		lastCurerUserId = Instance.new("IntValue")
		lastCurerUserId.Name = "LastCurerUserId"
		lastCurerUserId.Value = 0
		lastCurerUserId.Parent = zombie
	end

	return isCured, ownerUserId, lastCurerUserId
end

local function getRescuedHumansFolder()
	local folder = Workspace:FindFirstChild("RescuedHumans")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "RescuedHumans"
		folder.Parent = Workspace
	end
	return folder
end

local function spawnRescuedHumanFromZombie(zombie)
	local template = game:GetService("ReplicatedStorage"):WaitForChild("NPCs"):WaitForChild("RescuedHuman")
	local rescued = template:Clone()
	rescued.Name = "RescuedHuman"
	rescued.Parent = getRescuedHumansFolder()
	rescued:PivotTo(zombie:GetPivot())

	for _, part in ipairs(rescued:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
		end
	end

	showRescuedLabel(rescued)

	local root = rescued:FindFirstChild("HumanoidRootPart") or rescued.PrimaryPart
	if root then
		local glow = Instance.new("Part")
		glow.Name = "RescueGlow"
		glow.Shape = Enum.PartType.Ball
		glow.Size = Vector3.new(5, 5, 5)
		glow.CFrame = root.CFrame
		glow.Color = Color3.fromRGB(90, 255, 215)
		glow.Material = Enum.Material.Neon
		glow.Transparency = 0.65
		glow.Anchored = true
		glow.CanCollide = false
		glow.CanTouch = false
		glow.CanQuery = false
		glow.Parent = rescued
	end

	fadeAndDestroy(rescued)
	return rescued
end

local function rescueZombie(zombie, isCured, ownerUserId)
	if isCured.Value then return end
	isCured.Value = true

	local creditedPlayer = getCreditedPlayer(zombie)
	if creditedPlayer then
		ownerUserId.Value = creditedPlayer.UserId
	end

	awardRescue(creditedPlayer)
	removeInfectionMeter(zombie)
	spawnRescuedHumanFromZombie(zombie)
	zombie:Destroy()

	print("✓ Zombie RESCUED! +100 Coins, +1 PopulationSaved")
end

local function onZombieCreated(zombie)
	local infection = zombie:FindFirstChild("Infection")
	if not infection then return end

	local isCured, ownerUserId = ensureValues(zombie)
	infection.Changed:Connect(function()
		if infection.Value <= 0 and not isCured.Value then
			rescueZombie(zombie, isCured, ownerUserId)
		end
	end)
end

zombiesFolder.ChildAdded:Connect(function(child)
	if child:IsA("Model") then
		task.wait(0.1)
		onZombieCreated(child)
	end
end)

for _, zombie in ipairs(zombiesFolder:GetChildren()) do
	if zombie:IsA("Model") then
		onZombieCreated(zombie)
	end
end

alliesFolder.ChildAdded:Connect(function(child)
	child:Destroy()
end)

print("✓ CureSystem loaded - rescue-only mode")
