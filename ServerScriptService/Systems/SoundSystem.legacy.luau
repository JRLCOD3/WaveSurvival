-- SoundSystem
-- Manages game sounds and music
-- Location: ServerScriptService/Systems/SoundSystem

-- Create sound folder in ReplicatedStorage
local soundFolder = Instance.new("Folder")
soundFolder.Name = "Sounds"
soundFolder.Parent = game.ReplicatedStorage

-- Sound configurations (IDs would be real Roblox asset IDs in production)
local SOUND_CONFIGS = {
	CureBlast = {
		id = "rbxassetid://12221967", -- Placeholder
		volume = 0.5,
		pitch = 1.0,
	},
	CureSuccess = {
		id = "rbxassetid://12221967",
		volume = 0.7,
		pitch = 1.2,
	},
	ZombieHit = {
		id = "rbxassetid://12221967",
		volume = 0.4,
		pitch = 0.8,
	},
	WaveStart = {
		id = "rbxassetid://12221967",
		volume = 0.8,
		pitch = 1.0,
	},
	BGM = {
		id = "rbxassetid://12221967",
		volume = 0.3,
		pitch = 1.0,
		looped = true,
	},
}

for soundName, config in pairs(SOUND_CONFIGS) do
	local soundValue = Instance.new("StringValue")
	soundValue.Name = soundName
	soundValue.Value = game:GetService("HttpService"):JSONEncode(config)
	soundValue.Parent = soundFolder
end

print("✓ SoundSystem loaded with " .. #SOUND_CONFIGS .. " sound effects")
