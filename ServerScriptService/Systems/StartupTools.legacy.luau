-- StartupTools
-- Ensures CureBlaster is added to player backpack on spawn
-- Location: ServerScriptService/Systems/StartupTools

local Players = game:GetService("Players")
local starterPack = game:GetService("StarterPack")

local function giveToolsToPlayer(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.2) -- Wait for backpack to be created

		local backpack = player.Backpack
		if not backpack then
			return
		end

		-- Check if gun already exists (from Roblox auto-cloning)
		local existing = backpack:FindFirstChild("CureBlaster")
		if existing then
			print("✓ CureBlaster already in backpack (from Roblox auto-clone)")
			return
		end

		-- Only clone if it doesn't exist
		local cureBlasterTemplate = starterPack:FindFirstChild("CureBlaster")
		if cureBlasterTemplate then
			local cureBlasterClone = cureBlasterTemplate:Clone()
			cureBlasterClone.Parent = backpack
			print("✓ CureBlaster cloned to backpack")
		end
	end)
end

-- Handle players who join
Players.PlayerAdded:Connect(function(player)
	giveToolsToPlayer(player)
end)

-- Handle players already in game
for _, player in pairs(Players:GetPlayers()) do
	giveToolsToPlayer(player)
end

print("✓ StartupTools loaded")
