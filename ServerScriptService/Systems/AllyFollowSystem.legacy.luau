local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local alliesFolder = Workspace:WaitForChild("Allies")

local MAX_ALLIES_PER_PLAYER = 3
local MOVE_SPEED = 20
local playerAllies = {}

-- Formation slots for allies to follow in
local FORMATION_SLOTS = {
	Vector3.new(-5, 0, 10),
	Vector3.new(0, 0, 13),
	Vector3.new(5, 0, 10),
}

local function getPlayerById(userId)
	for _, player in pairs(Players:GetPlayers()) do
		if player.UserId == userId then
			return player
		end
	end
	return nil
end

local function getPrimaryPart(model)
	local root = model:FindFirstChild("HumanoidRootPart")
	if root then return root end
	local head = model:FindFirstChild("Head")
	if head then return head end
	local torso = model:FindFirstChild("Torso")
	if torso then return torso end
	return nil
end

local function setupAllyFollowing(ally)
	local ownerUserId = ally:FindFirstChild("OwnerUserId")
	if not ownerUserId or ownerUserId.Value == 0 then
		return
	end
	
	local owner = getPlayerById(ownerUserId.Value)
	if not owner or not owner.Character then
		return
	end
	
	print("✓ Owner found: " .. owner.Name)
	
	if not playerAllies[ownerUserId.Value] then
		playerAllies[ownerUserId.Value] = {}
	end
	
	table.insert(playerAllies[ownerUserId.Value], ally)
	
	if #playerAllies[ownerUserId.Value] > MAX_ALLIES_PER_PLAYER then
		local oldestAlly = table.remove(playerAllies[ownerUserId.Value], 1)
		print("✓ Ally limit reached, oldest ally now idles: " .. oldestAlly.Name)
		return
	end
	
	local allyRoot = getPrimaryPart(ally)
	
	if not allyRoot then
		return
	end
	
	print("✓ AllyFollowSystem controlling ally: " .. ally.Name)
	
	local followConnection
	followConnection = game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
		-- Check if ally still exists and hasn't been destroyed
		if not ally or not ally.Parent or ally.Parent ~= alliesFolder then
			followConnection:Disconnect()
			-- Remove from tracking table
			if playerAllies[ownerUserId.Value] then
				for i, trackedAlly in ipairs(playerAllies[ownerUserId.Value]) do
					if trackedAlly == ally then
						table.remove(playerAllies[ownerUserId.Value], i)
						break
					end
				end
			end
			return
		end

		if not owner or not owner.Character then
			followConnection:Disconnect()
			return
		end

		local root = owner.Character:FindFirstChild("HumanoidRootPart")
		if not root then
			followConnection:Disconnect()
			return
		end

		local stillActive = false
		local slotIndex = 0
		for i, activeAlly in pairs(playerAllies[ownerUserId.Value] or {}) do
			if activeAlly == ally then
				stillActive = true
				slotIndex = i
				break
			end
		end

		if not stillActive then
			followConnection:Disconnect()
			return
		end

		-- Move entire ally model with PivotTo
		local allyPivot = ally:GetPivot()
		local allyPosition = allyPivot.Position

		if not allyPosition then
			followConnection:Disconnect()
			return
		end

		-- Formation positioning: behind player with side offsets
		local slot = FORMATION_SLOTS[slotIndex] or FORMATION_SLOTS[1]
		local behind = -root.CFrame.LookVector
		local right = root.CFrame.RightVector

		local targetPosition = root.Position + (behind * slot.Z) + (right * slot.X)

		-- Keep Y stable
		targetPosition = Vector3.new(targetPosition.X, allyPosition.Y, targetPosition.Z)

		local direction = (targetPosition - allyPosition)
		local distance = direction.Magnitude

		-- Move whole ally model toward formation target
		if distance > 6 then
			local moveStep = math.min(MOVE_SPEED * deltaTime, distance)
			local newPosition = allyPosition + direction.Unit * moveStep
			local newCFrame = CFrame.lookAt(newPosition, targetPosition)
			ally:PivotTo(newCFrame)
		end
	end)
end

alliesFolder.ChildAdded:Connect(function(child)
	if child:IsA("Model") then
		local ownerUserId = child:WaitForChild("OwnerUserId", 2)
		if ownerUserId then
			setupAllyFollowing(child)
		end
	end
end)

for _, ally in pairs(alliesFolder:GetChildren()) do
	if ally:IsA("Model") then
		setupAllyFollowing(ally)
	end
end

print("✓ AllyFollowSystem loaded")
