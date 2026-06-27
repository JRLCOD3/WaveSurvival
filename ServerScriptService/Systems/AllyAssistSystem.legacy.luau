-- AllyAssistSystem
-- Active allies lightly help cure nearby infected zombies without changing ally movement.

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local alliesFolder = Workspace:WaitForChild("Allies")
local zombiesFolder = Workspace:WaitForChild("Zombies")

local ALLY_CURE_RANGE = 30
local ALLY_CURE_AMOUNT = 5
local ALLY_CURE_COOLDOWN = 2.0
local BEAM_LIFETIME = 0.2

local lastPulseByAlly = {}

local function getOwnerUserId(ally)
	local ownerUserId = ally:FindFirstChild("OwnerUserId")
	if ownerUserId and ownerUserId:IsA("ValueBase") then
		return ownerUserId.Value
	end
	local attr = ally:GetAttribute("OwnerUserId")
	if typeof(attr) == "number" then
		return attr
	end
	return 0
end

local function getAimPart(model)
	return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head") or model:FindFirstChild("Body") or model.PrimaryPart
end

local function isInfectedZombie(zombie)
	if not zombie:IsA("Model") or zombie.Parent ~= zombiesFolder then return false end
	local infection = zombie:FindFirstChild("Infection")
	if not infection or not infection:IsA("ValueBase") or infection.Value <= 0 then return false end
	local isCured = zombie:FindFirstChild("IsCured")
	if isCured and isCured:IsA("BoolValue") and isCured.Value then return false end
	return true
end

local function findNearestTarget(allyPosition)
	local nearest = nil
	local nearestDistance = ALLY_CURE_RANGE
	for _, zombie in ipairs(zombiesFolder:GetChildren()) do
		if isInfectedZombie(zombie) then
			local targetPart = getAimPart(zombie)
			if targetPart then
				local distance = (targetPart.Position - allyPosition).Magnitude
				if distance <= nearestDistance then
					nearest = zombie
					nearestDistance = distance
				end
			end
		end
	end
	return nearest
end

local function makeBeam(startPos, endPos)
	local startPart = Instance.new("Part")
	startPart.Name = "AllyCureBeamStart"
	startPart.Anchored = true
	startPart.CanCollide = false
	startPart.CanTouch = false
	startPart.CanQuery = false
	startPart.Transparency = 1
	startPart.Size = Vector3.new(0.1, 0.1, 0.1)
	startPart.CFrame = CFrame.new(startPos)
	startPart.Parent = Workspace

	local endPart = Instance.new("Part")
	endPart.Name = "AllyCureBeamEnd"
	endPart.Anchored = true
	endPart.CanCollide = false
	endPart.CanTouch = false
	endPart.CanQuery = false
	endPart.Transparency = 1
	endPart.Size = Vector3.new(0.1, 0.1, 0.1)
	endPart.CFrame = CFrame.new(endPos)
	endPart.Parent = Workspace

	local a0 = Instance.new("Attachment")
	a0.Parent = startPart
	local a1 = Instance.new("Attachment")
	a1.Parent = endPart

	local beam = Instance.new("Beam")
	beam.Name = "AllyCureBeam"
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Color = ColorSequence.new(Color3.fromRGB(80, 255, 190), Color3.fromRGB(80, 220, 255))
	beam.LightEmission = 0.5
	beam.Width0 = 0.14
	beam.Width1 = 0.08
	beam.FaceCamera = true
	beam.Parent = startPart

	Debris:AddItem(startPart, BEAM_LIFETIME)
	Debris:AddItem(endPart, BEAM_LIFETIME)
end

local function pulseAlly(ally)
	local ownerUserId = getOwnerUserId(ally)
	if ownerUserId == 0 then return end

	local allyPart = getAimPart(ally)
	if not allyPart then return end

	local target = findNearestTarget(allyPart.Position)
	if not target then return end

	local targetPart = getAimPart(target)
	local infection = target:FindFirstChild("Infection")
	if not targetPart or not infection or infection.Value <= 0 then return end

	local lastCurerUserId = target:FindFirstChild("LastCurerUserId")
	if not lastCurerUserId then
		lastCurerUserId = Instance.new("IntValue")
		lastCurerUserId.Name = "LastCurerUserId"
		lastCurerUserId.Parent = target
	end
	lastCurerUserId.Value = ownerUserId

	makeBeam(allyPart.Position + Vector3.new(0, 1.5, 0), targetPart.Position + Vector3.new(0, 2, 0))
	infection.Value = math.max(0, infection.Value - ALLY_CURE_AMOUNT)
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for _, ally in ipairs(alliesFolder:GetChildren()) do
		if ally:IsA("Model") then
			local lastPulse = lastPulseByAlly[ally] or 0
			if now - lastPulse >= ALLY_CURE_COOLDOWN then
				lastPulseByAlly[ally] = now
				pulseAlly(ally)
			end
		end
	end
end)

alliesFolder.ChildRemoved:Connect(function(child)
	lastPulseByAlly[child] = nil
end)

print("✓ AllyAssistSystem loaded")
