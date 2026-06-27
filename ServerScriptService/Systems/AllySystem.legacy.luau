-- AllySystem - DISABLED
-- AllyFollowSystem now owns all ally movement.
-- Location: ServerScriptService/Systems/AllySystem

print("✗ AllySystem disabled - AllyFollowSystem controls all ally movement")
return -- DISABLED: AllyFollowSystem handles all ally movement

--[[
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local alliesFolder = Workspace:WaitForChild("Allies")
local MAX_ALLIES_PER_PLAYER = 3

-- Track player allies
local playerAllies = {}

local function initializePlayerAllies(player)
	if not playerAllies[player.UserId] then
		playerAllies[player.UserId] = {}
	end
end

local function addAllyToPlayer(player, zombie)
	initializePlayerAllies(player)
	local allies = playerAllies[player.UserId]
	
	-- Check if already in list
	for _, ally in ipairs(allies) do
		if ally == zombie then
			return -- Already following
		end
	end
	
	-- Add to allies list
	table.insert(allies, zombie)
	
	-- If over limit, remove oldest ally
	if #allies > MAX_ALLIES_PER_PLAYER then
		local oldestAlly = table.remove(allies, 1)
		print("✓ Ally limit reached for " .. player.Name .. ", oldest ally stopped following")
		
		-- Mark overflow ally to stop following
		local isFollowing = oldestAlly:FindFirstChild("IsFollowing")
		if isFollowing then
			isFollowing.Value = false
		else
			local followValue = Instance.new("BoolValue")
			followValue.Name = "IsFollowing"
			followValue.Value = false
			followValue.Parent = oldestAlly
		end
	end
end

local function makeAllyFollow(zombie, player)
	-- Add IsFollowing flag
	local isFollowing = Instance.new("BoolValue")
	isFollowing.Name = "IsFollowing"
	isFollowing.Value = true
	isFollowing.Parent = zombie
	
	-- Register with player
	addAllyToPlayer(player, zombie)
	print("✓ Ally is now following " .. player.Name .. " (Total: " .. #playerAllies[player.UserId] .. "/3)")
end

-- Watch for new allies
alliesFolder.ChildAdded:Connect(function(zombie)
	if zombie:IsA("Model") then
		task.wait(0.1)
		local owner = zombie:FindFirstChild("Owner")
		if owner and owner.Value then
			makeAllyFollow(zombie, owner.Value)
		end
	end
end)

-- Update ally following positions
RunService.Heartbeat:Connect(function()
	for _, zombie in pairs(alliesFolder:GetChildren()) do
		if zombie:IsA("Model") then
			local head = zombie:FindFirstChild("Head")
			local owner = zombie:FindFirstChild("Owner")
			local isFollowing = zombie:FindFirstChild("IsFollowing")
			
			if head and owner and owner.Value and isFollowing and isFollowing.Value then
				local player = owner.Value
				if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
					-- Follow player at distance of 5 studs
					local targetPos = player.Character.HumanoidRootPart.Position
					local direction = (targetPos - head.Position).Unit
					local followDistance = 5
					local targetDistance = targetPos - direction * followDistance
					
					local distanceToTarget = (head.Position - targetPos).Magnitude
					if distanceToTarget > followDistance + 1 then
						local moveDirection = (targetDistance - head.Position).Unit
						head.CFrame = head.CFrame + moveDirection * 12 * 0.016
					end
				end
			end
		end
	end
end)

print("✓ AllySystem loaded")
--]]
