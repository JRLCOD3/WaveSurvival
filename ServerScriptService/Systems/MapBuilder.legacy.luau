-- MapBuilder
-- Procedurally builds the Rescue Town map
-- Location: ServerScriptService/Systems/MapBuilder

local Workspace = game:GetService("Workspace")

-- Cleanup old map if it exists
local oldMap = Workspace:FindFirstChild("Map")
if oldMap then
	oldMap:Destroy()
end

-- Create main Map folder
local SHOW_SPAWN_DEBUG = false -- Set to true to see spawn markers during Play Mode

local map = Instance.new("Folder")
map.Name = "Map"
map.Parent = Workspace

-- Create subfolders for organization
local folders = {
	Ground = Instance.new("Folder"),
	Roads = Instance.new("Folder"),
	Buildings = Instance.new("Folder"),
	Obstacles = Instance.new("Folder"),
	SafeZone = Instance.new("Folder"),
	Boundaries = Instance.new("Folder"),
	Decorations = Instance.new("Folder"),
}

for name, folder in pairs(folders) do
	folder.Name = name
	folder.Parent = map
end

-- ===== GROUND =====
local ground = Instance.new("Part")
ground.Name = "Ground"
ground.Shape = Enum.PartType.Block
ground.Size = Vector3.new(300, 1, 300)
ground.Color = Color3.fromRGB(100, 120, 80) -- Grass green
ground.Material = Enum.Material.Grass
ground.CanCollide = true
ground.CFrame = CFrame.new(0, -0.5, 0) -- Top surface at Y = 0
ground.TopSurface = Enum.SurfaceType.Smooth
ground.Parent = folders.Ground

-- ===== SAFE ZONE =====
local safeZoneBase = Instance.new("Part")
safeZoneBase.Name = "SafeZoneBase"
safeZoneBase.Shape = Enum.PartType.Block
safeZoneBase.Size = Vector3.new(60, 1, 60)
safeZoneBase.Color = Color3.fromRGB(0, 200, 100) -- Bright green
safeZoneBase.Material = Enum.Material.SmoothPlastic
safeZoneBase.CanCollide = true
safeZoneBase.CFrame = CFrame.new(-80, 0, -100)
safeZoneBase.Parent = folders.SafeZone

-- Safe Zone barrier walls
local function createWall(name, size, cframe)
	local wall = Instance.new("Part")
	wall.Name = name
	wall.Shape = Enum.PartType.Block
	wall.Size = size
	wall.Color = Color3.fromRGB(200, 200, 0) -- Yellow
	wall.Material = Enum.Material.SmoothPlastic
	wall.CanCollide = true
	wall.CanQuery = true -- For pathfinding
	wall.Anchored = true
	wall.CFrame = cframe
	wall.Parent = folders.SafeZone
	return wall
end

createWall("BarrierWall_1", Vector3.new(60, 3, 3), CFrame.new(-80, 1.5, -130))
createWall("BarrierWall_2", Vector3.new(3, 3, 60), CFrame.new(-50, 1.5, -100))
createWall("BarrierWall_3", Vector3.new(3, 3, 60), CFrame.new(-110, 1.5, -100))

-- Safe Zone sign
local signPart = Instance.new("Part")
signPart.Name = "SafeZoneSign"
signPart.Shape = Enum.PartType.Block
signPart.Size = Vector3.new(15, 8, 1)
signPart.Color = Color3.fromRGB(255, 0, 0) -- Red
signPart.Material = Enum.Material.SmoothPlastic
signPart.CanCollide = false
signPart.CFrame = CFrame.new(-80, 4, -70)
signPart.Parent = folders.SafeZone

-- ===== PLAYER SPAWN =====
local playerSpawn = Instance.new("SpawnLocation")
playerSpawn.Name = "PlayerSpawn"
playerSpawn.Shape = Enum.PartType.Block
playerSpawn.Size = Vector3.new(10, 1, 10)
playerSpawn.Color = Color3.fromRGB(0, 150, 255) -- Blue
playerSpawn.CanCollide = true
playerSpawn.CFrame = CFrame.new(-80, 1, -95)
playerSpawn.CanTouch = false
playerSpawn.Parent = folders.SafeZone

-- ===== MAIN ROAD =====
local mainRoad = Instance.new("Part")
mainRoad.Name = "MainRoad"
mainRoad.Shape = Enum.PartType.Block
mainRoad.Size = Vector3.new(40, 0.5, 150)
mainRoad.Color = Color3.fromRGB(80, 80, 80) -- Gray
mainRoad.Material = Enum.Material.Concrete
mainRoad.CanCollide = true
mainRoad.CFrame = CFrame.new(0, 0.25, 30)
mainRoad.TopSurface = Enum.SurfaceType.Smooth
mainRoad.Parent = folders.Roads

-- Side road - Left
local leftRoad = Instance.new("Part")
leftRoad.Name = "LeftRoad"
leftRoad.Shape = Enum.PartType.Block
leftRoad.Size = Vector3.new(40, 0.5, 80)
leftRoad.Color = Color3.fromRGB(80, 80, 80)
leftRoad.Material = Enum.Material.Concrete
leftRoad.CanCollide = true
leftRoad.CFrame = CFrame.new(-70, 0.25, 60)
leftRoad.TopSurface = Enum.SurfaceType.Smooth
leftRoad.Parent = folders.Roads

-- Side road - Right
local rightRoad = Instance.new("Part")
rightRoad.Name = "RightRoad"
rightRoad.Shape = Enum.PartType.Block
rightRoad.Size = Vector3.new(40, 0.5, 80)
rightRoad.Color = Color3.fromRGB(80, 80, 80)
rightRoad.Material = Enum.Material.Concrete
rightRoad.CanCollide = true
rightRoad.CFrame = CFrame.new(70, 0.25, 60)
rightRoad.TopSurface = Enum.SurfaceType.Smooth
rightRoad.Parent = folders.Roads

-- ===== BUILDINGS =====
local function createBuilding(name, size, cframe, color, signText)
	local building = Instance.new("Part")
	building.Name = name
	building.Shape = Enum.PartType.Block
	building.Size = size
	building.Color = color
	building.Material = Enum.Material.Brick
	building.CanCollide = true
	building.CanQuery = true -- For pathfinding
	building.Anchored = true
	building.CFrame = cframe
	building.Parent = folders.Buildings
	return building
end

-- Clinic (left side)
createBuilding("Clinic", Vector3.new(25, 20, 25), CFrame.new(-70, 10, -20), Color3.fromRGB(200, 100, 100), "CLINIC")

-- Market (center)
createBuilding("Market", Vector3.new(30, 18, 30), CFrame.new(0, 9, -40), Color3.fromRGB(150, 100, 50), "MARKET")

-- School (right side)
createBuilding("School", Vector3.new(35, 22, 35), CFrame.new(70, 11, -15), Color3.fromRGB(100, 150, 200), "SCHOOL")

-- Garage (back right)
createBuilding("Garage", Vector3.new(20, 15, 25), CFrame.new(80, 7.5, 80), Color3.fromRGB(200, 200, 100), "GARAGE")

-- Library (back center)
createBuilding("Library", Vector3.new(25, 20, 25), CFrame.new(0, 10, 100), Color3.fromRGB(150, 100, 150), "LIBRARY")

-- Fire Station (back left)
createBuilding("FireStation", Vector3.new(20, 15, 25), CFrame.new(-80, 7.5, 90), Color3.fromRGB(255, 100, 0), "FIRE STN")

-- ===== OBSTACLES =====
local function createObstacle(name, size, cframe, color)
	local obstacle = Instance.new("Part")
	obstacle.Name = name
	obstacle.Shape = Enum.PartType.Block
	obstacle.Size = size
	obstacle.Color = color
	obstacle.Material = Enum.Material.SmoothPlastic
	obstacle.CanCollide = true
	obstacle.CFrame = cframe
	obstacle.Parent = folders.Obstacles
	return obstacle
end

-- Cars
createObstacle("Car_1", Vector3.new(8, 5, 15), CFrame.new(-30, 2.5, 20), Color3.fromRGB(200, 0, 0))
createObstacle("Car_2", Vector3.new(8, 5, 15), CFrame.new(30, 2.5, 20), Color3.fromRGB(0, 0, 200))

-- Crates
createObstacle("Crate_1", Vector3.new(6, 6, 6), CFrame.new(-50, 3, 50), Color3.fromRGB(139, 69, 19))
createObstacle("Crate_2", Vector3.new(6, 6, 6), CFrame.new(50, 3, 50), Color3.fromRGB(139, 69, 19))
createObstacle("Crate_3", Vector3.new(6, 6, 6), CFrame.new(20, 3, 70), Color3.fromRGB(139, 69, 19))

-- Barrels
createObstacle("Barrel_1", Vector3.new(4, 6, 4), CFrame.new(-20, 3, 70), Color3.fromRGB(200, 100, 0))
createObstacle("Barrel_2", Vector3.new(4, 6, 4), CFrame.new(20, 3, 50), Color3.fromRGB(200, 100, 0))

-- Street light
createObstacle("StreetLight", Vector3.new(1, 12, 1), CFrame.new(-40, 6, 0), Color3.fromRGB(100, 100, 100))

-- Road cone
createObstacle("Cone_1", Vector3.new(2, 3, 2), CFrame.new(40, 1.5, 30), Color3.fromRGB(255, 200, 0))

-- ===== BOUNDARIES =====
local function createBoundary(name, size, cframe)
	local boundary = Instance.new("Part")
	boundary.Name = name
	boundary.Shape = Enum.PartType.Block
	boundary.Size = size
	boundary.Color = Color3.fromRGB(50, 50, 50)
	boundary.Material = Enum.Material.Concrete
	boundary.CanCollide = true
	boundary.CanQuery = true -- For pathfinding
	boundary.Anchored = true
	boundary.CFrame = cframe
	boundary.CanTouch = false
	boundary.Parent = folders.Boundaries
	return boundary
end

-- North boundary
createBoundary("BoundaryNorth", Vector3.new(320, 5, 10), CFrame.new(0, 2.5, -160))

-- South boundary
createBoundary("BoundarySouth", Vector3.new(320, 5, 10), CFrame.new(0, 2.5, 160))

-- East boundary
createBoundary("BoundaryEast", Vector3.new(10, 5, 320), CFrame.new(160, 2.5, 0))

-- West boundary
createBoundary("BoundaryWest", Vector3.new(10, 5, 320), CFrame.new(-160, 2.5, 0))

-- ===== ZOMBIE SPAWN POINTS =====
local spawnPoints = {
	{name = "Spawn_MainRoad", position = Vector3.new(0, 1, 120)},
	{name = "Spawn_LeftStreet", position = Vector3.new(-70, 1, 100)},
	{name = "Spawn_RightStreet", position = Vector3.new(70, 1, 100)},
	{name = "Spawn_BackStreet", position = Vector3.new(0, 1, 140)},
	{name = "Spawn_MarketSide", position = Vector3.new(50, 1, 60)},
	{name = "Spawn_SchoolSide", position = Vector3.new(-50, 1, 60)},
}

-- Update ZombieSpawns folder if it exists
local spawnsFolder = Workspace:FindFirstChild("ZombieSpawns")
if spawnsFolder then
	spawnsFolder:ClearAllChildren()
else
	spawnsFolder = Instance.new("Folder")
	spawnsFolder.Name = "ZombieSpawns"
	spawnsFolder.Parent = Workspace
end

for _, spawnData in pairs(spawnPoints) do
	local spawn = Instance.new("Part")
	spawn.Name = spawnData.name
	spawn.Shape = Enum.PartType.Block
	spawn.Size = Vector3.new(4, 1, 4)
	spawn.Color = Color3.fromRGB(200, 0, 255)
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.CanCollide = false
	spawn.CanTouch = false
	spawn.CanQuery = false
	spawn.Anchored = true
	spawn.Transparency = SHOW_SPAWN_DEBUG and 0.3 or 1 -- Hidden by default
	spawn.CFrame = CFrame.new(spawnData.position)
	spawn.Parent = spawnsFolder

	-- Add label (only visible if debug is enabled)
	if SHOW_SPAWN_DEBUG then
		local label = Instance.new("BillboardGui")
		label.Name = "SpawnLabel"
		label.Size = UDim2.new(0, 120, 0, 30)
		label.MaxDistance = 200
		label.StudsOffset = Vector3.new(0, 3, 0)
		label.Parent = spawn

		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Text"
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundColor3 = Color3.fromRGB(200, 0, 255)
		textLabel.BackgroundTransparency = 0.3
		textLabel.BorderSizePixel = 0
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextSize = 12
		textLabel.Font = Enum.Font.GothamBold
		textLabel.Text = "ZOMBIE SPAWN"
		textLabel.Parent = label
	end
end

-- ===== LIGHTING =====
local lighting = game:GetService("Lighting")
lighting.Ambient = Color3.fromRGB(150, 150, 150) -- Bright ambient for kid-friendly feel
lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
lighting.ClockTime = 16 -- Evening time

print("✓ Map Builder: Rescue Town created successfully")
print("✓ Safe Zone at: (-80, 0, -100)")
print("✓ Player spawn at: (-80, 1, -95)")
print("✓ Zombie spawn points: 6")
print("✓ Buildings: 6")
print("✓ Obstacles: 8+")
print("✓ Map size: 300 x 300 studs")
