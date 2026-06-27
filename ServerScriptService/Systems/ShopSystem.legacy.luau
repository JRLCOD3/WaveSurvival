-- ShopSystem
-- Manages weapon purchases and upgrades
-- Location: ServerScriptService/Systems/ShopSystem

local Players = game:GetService("Players")

local function initializePlayerShop(player)
	local playerData = Instance.new("Folder")
	playerData.Name = "ShopData"
	playerData.Parent = player

	local ownedWeapons = Instance.new("Folder")
	ownedWeapons.Name = "OwnedWeapons"
	ownedWeapons.Parent = playerData

	-- Start with basic weapon
	local basicWeapon = Instance.new("StringValue")
	basicWeapon.Name = "CureBlaster"
	basicWeapon.Value = "true"
	basicWeapon.Parent = ownedWeapons

	local currentWeapon = Instance.new("StringValue")
	currentWeapon.Name = "CurrentWeapon"
	currentWeapon.Value = "CureBlaster"
	currentWeapon.Parent = playerData

	print("✓ Shop data initialized for " .. player.Name)
end

Players.PlayerAdded:Connect(function(player)
	wait(0.5) -- Wait for stats to be created
	initializePlayerShop(player)
end)

print("✓ ShopSystem loaded")
