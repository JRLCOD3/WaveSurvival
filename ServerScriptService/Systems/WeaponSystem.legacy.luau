-- WeaponSystem
-- Manages different weapon types and their properties
-- Location: ServerScriptService/Systems/WeaponSystem

local WEAPON_CONFIGS = {
	CureBlaster = {
		name = "Cure Blaster",
		damage = 10,
		range = 100,
		fireRate = 0.3,
		cost = 0,
		description = "Starting weapon",
		color = Color3.fromRGB(0, 100, 255),
	},
	CureLaser = {
		name = "Cure Laser",
		damage = 15,
		range = 150,
		fireRate = 0.2,
		cost = 100,
		description = "Fast and precise",
		color = Color3.fromRGB(255, 200, 0),
	},
	CureBlast = {
		name = "Cure Blast",
		damage = 25,
		range = 80,
		fireRate = 0.5,
		cost = 200,
		description = "Area damage",
		color = Color3.fromRGB(0, 200, 255),
	},
	CureGrenade = {
		name = "Cure Grenade",
		damage = 30,
		range = 60,
		fireRate = 1.0,
		cost = 300,
		description = "Delayed explosion",
		color = Color3.fromRGB(200, 0, 200),
	},
}

-- Store weapon configs globally
local weaponConfigs = Instance.new("Folder")
weaponConfigs.Name = "WeaponConfigs"
weaponConfigs.Parent = game.ReplicatedStorage

for weaponName, config in pairs(WEAPON_CONFIGS) do
	local configValue = Instance.new("StringValue")
	configValue.Name = weaponName
	configValue.Value = game:GetService("HttpService"):JSONEncode(config)
	configValue.Parent = weaponConfigs
end

print("✓ WeaponSystem loaded with " .. #WEAPON_CONFIGS .. " weapons")
