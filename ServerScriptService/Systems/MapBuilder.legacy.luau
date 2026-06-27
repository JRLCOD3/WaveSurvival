-- MapBuilder
-- Builds a polished, low-poly rescue town map.
-- Visual map only; gameplay systems own zombies, waves, curing, allies, and UI.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local MAP_SIZE = 300

local oldMap = Workspace:FindFirstChild("Map")
if oldMap then oldMap:Destroy() end

local oldSpawns = Workspace:FindFirstChild("ZombieSpawns")
if oldSpawns then oldSpawns:Destroy() end

local map = Instance.new("Folder")
map.Name = "Map"
map.Parent = Workspace

local folders = {}
for _, name in ipairs({"Ground", "Roads", "Buildings", "Obstacles", "SafeZone", "Boundaries", "Decorations"}) do
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = map
	folders[name] = folder
end

local zombieSpawns = Instance.new("Folder")
zombieSpawns.Name = "ZombieSpawns"
zombieSpawns.Parent = Workspace

local function part(parent, name, size, cframe, color, material, canCollide, canQuery)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.CanTouch = false
	p.CanQuery = canQuery == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function cylinder(parent, name, size, cframe, color, material, canCollide, canQuery)
	local p = part(parent, name, size, cframe, color, material, canCollide, canQuery)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function labelSurface(parentPart, text, face, color, textColor, size)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SignFace"
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = parentPart

	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundColor3 = color or Color3.fromRGB(17, 102, 120)
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.TextStrokeTransparency = 0.35
	label.Parent = gui
	return gui
end

local function addPointLight(parent, color, brightness, range)
	local light = Instance.new("PointLight")
	light.Name = "SoftLight"
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = false
	light.Parent = parent
	return light
end

-- Lighting: bright, readable evening rescue mood.
Lighting.ClockTime = 17.2
Lighting.Brightness = 2.4
Lighting.Ambient = Color3.fromRGB(135, 170, 185)
Lighting.OutdoorAmbient = Color3.fromRGB(170, 195, 205)
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.25

local oldCorrection = Lighting:FindFirstChild("RescueTownColor")
if oldCorrection then oldCorrection:Destroy() end
local correction = Instance.new("ColorCorrectionEffect")
correction.Name = "RescueTownColor"
correction.Brightness = 0.04
correction.Contrast = 0.08
correction.Saturation = 0.1
correction.TintColor = Color3.fromRGB(238, 255, 250)
correction.Parent = Lighting

local oldAtmosphere = Lighting:FindFirstChild("RescueTownAtmosphere")
if oldAtmosphere then oldAtmosphere:Destroy() end
local atmosphere = Instance.new("Atmosphere")
atmosphere.Name = "RescueTownAtmosphere"
atmosphere.Density = 0.18
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(214, 242, 255)
atmosphere.Decay = Color3.fromRGB(145, 185, 200)
atmosphere.Glare = 0.08
atmosphere.Haze = 0.45
atmosphere.Parent = Lighting

-- Ground and roads.
part(folders.Ground, "GrassField", Vector3.new(MAP_SIZE, 1, MAP_SIZE), CFrame.new(0, -0.5, 0), Color3.fromRGB(82, 146, 100), Enum.Material.Grass, true, true)
part(folders.Ground, "SoftGrassTint", Vector3.new(MAP_SIZE - 6, 0.08, MAP_SIZE - 6), CFrame.new(0, 0.03, 0), Color3.fromRGB(93, 166, 112), Enum.Material.SmoothPlastic, false, false)

local roads = {
	{"MainRoad", Vector3.new(34, 0.35, 230), CFrame.new(0, 0.2, 28)},
	{"LeftRoad", Vector3.new(125, 0.35, 26), CFrame.new(-44, 0.22, 58)},
	{"RightRoad", Vector3.new(125, 0.35, 26), CFrame.new(44, 0.22, 58)},
	{"BackRoad", Vector3.new(160, 0.35, 24), CFrame.new(0, 0.23, 112)},
}
for _, r in ipairs(roads) do
	part(folders.Roads, r[1], r[2], r[3], Color3.fromRGB(68, 75, 78), Enum.Material.Asphalt, true, true)
end

-- Sidewalks and curbs, non-colliding so movement/pathing stays clear.
for _, x in ipairs({-22, 22}) do
	part(folders.Roads, "MainSidewalk_" .. x, Vector3.new(5, 0.25, 226), CFrame.new(x, 0.38, 28), Color3.fromRGB(188, 195, 190), Enum.Material.Concrete, false, false)
	part(folders.Roads, "MainCurb_" .. x, Vector3.new(1, 0.35, 226), CFrame.new(x * 0.92, 0.55, 28), Color3.fromRGB(220, 235, 230), Enum.Material.SmoothPlastic, false, false)
end
for _, z in ipairs({43, 73, 100, 124}) do
	part(folders.Roads, "Crosswalk_" .. z, Vector3.new(30, 0.06, 1.2), CFrame.new(0, 0.44, z), Color3.fromRGB(235, 245, 240), Enum.Material.SmoothPlastic, false, false)
end
for z = -70, 130, 24 do
	part(folders.Roads, "LaneMark_Main_" .. z, Vector3.new(1.1, 0.06, 9), CFrame.new(0, 0.46, z), Color3.fromRGB(248, 248, 220), Enum.Material.SmoothPlastic, false, false)
end
for x = -92, 92, 24 do
	part(folders.Roads, "LaneMark_Back_" .. x, Vector3.new(9, 0.06, 1.1), CFrame.new(x, 0.47, 112), Color3.fromRGB(248, 248, 220), Enum.Material.SmoothPlastic, false, false)
end

-- Buildings.
local buildingData = {
	{name="Clinic", pos=Vector3.new(-72, 10, -20), size=Vector3.new(28, 20, 28), color=Color3.fromRGB(218, 112, 122), roof=Color3.fromRGB(122, 210, 220), sign="CLINIC", door=Color3.fromRGB(65, 165, 185)},
	{name="Market", pos=Vector3.new(0, 9, -44), size=Vector3.new(34, 18, 30), color=Color3.fromRGB(222, 171, 91), roof=Color3.fromRGB(80, 165, 125), sign="MARKET", door=Color3.fromRGB(90, 130, 85)},
	{name="School", pos=Vector3.new(72, 11, -16), size=Vector3.new(38, 22, 34), color=Color3.fromRGB(110, 168, 220), roof=Color3.fromRGB(245, 220, 105), sign="SCHOOL", door=Color3.fromRGB(82, 105, 165)},
	{name="Garage", pos=Vector3.new(82, 7.5, 82), size=Vector3.new(24, 15, 28), color=Color3.fromRGB(198, 204, 185), roof=Color3.fromRGB(95, 105, 116), sign="GARAGE", door=Color3.fromRGB(92, 102, 108)},
	{name="RescueCenter", pos=Vector3.new(0, 10, 104), size=Vector3.new(32, 20, 28), color=Color3.fromRGB(98, 205, 180), roof=Color3.fromRGB(52, 130, 190), sign="RESCUE", door=Color3.fromRGB(60, 125, 165)},
	{name="SupplyDepot", pos=Vector3.new(-82, 8, 86), size=Vector3.new(26, 16, 30), color=Color3.fromRGB(176, 145, 210), roof=Color3.fromRGB(100, 95, 175), sign="SUPPLY", door=Color3.fromRGB(104, 92, 150)},
}

local windowColor = Color3.fromRGB(185, 245, 255)
for _, b in ipairs(buildingData) do
	local base = part(folders.Buildings, b.name, b.size, CFrame.new(b.pos), b.color, Enum.Material.SmoothPlastic, true, true)
	local roof = part(folders.Buildings, b.name .. "_Roof", Vector3.new(b.size.X + 4, 3, b.size.Z + 4), CFrame.new(b.pos.X, b.pos.Y + b.size.Y / 2 + 1.6, b.pos.Z), b.roof, Enum.Material.SmoothPlastic, true, true)
	local sign = part(folders.Buildings, b.name .. "_Sign", Vector3.new(math.min(b.size.X - 4, 18), 4, 0.35), CFrame.new(b.pos.X, b.pos.Y + 2, b.pos.Z - b.size.Z / 2 - 0.25), Color3.fromRGB(20, 105, 125), Enum.Material.SmoothPlastic, false, false)
	labelSurface(sign, b.sign, Enum.NormalId.Front, Color3.fromRGB(21, 112, 132), Color3.fromRGB(255, 255, 255))
	part(folders.Buildings, b.name .. "_Door", Vector3.new(5, 7, 0.4), CFrame.new(b.pos.X, 3.5, b.pos.Z - b.size.Z / 2 - 0.35), b.door, Enum.Material.SmoothPlastic, false, false)
	for _, sideX in ipairs({-1, 1}) do
		part(folders.Buildings, b.name .. "_Window_Front_" .. sideX, Vector3.new(4, 4, 0.3), CFrame.new(b.pos.X + sideX * (b.size.X * 0.26), b.pos.Y + 1, b.pos.Z - b.size.Z / 2 - 0.4), windowColor, Enum.Material.Glass, false, false)
		part(folders.Buildings, b.name .. "_Window_Back_" .. sideX, Vector3.new(4, 4, 0.3), CFrame.new(b.pos.X + sideX * (b.size.X * 0.26), b.pos.Y + 1, b.pos.Z + b.size.Z / 2 + 0.4), windowColor, Enum.Material.Glass, false, false)
	end
	for _, sideZ in ipairs({-1, 1}) do
		part(folders.Buildings, b.name .. "_Window_Side_" .. sideZ, Vector3.new(0.3, 4, 4), CFrame.new(b.pos.X + b.size.X / 2 + 0.4, b.pos.Y + 1, b.pos.Z + sideZ * (b.size.Z * 0.22)), windowColor, Enum.Material.Glass, false, false)
	end
end

-- Safe Zone / rescue base.
part(folders.SafeZone, "SafeZonePlatform", Vector3.new(64, 0.7, 64), CFrame.new(-80, 0.18, -100), Color3.fromRGB(34, 205, 145), Enum.Material.SmoothPlastic, true, true)
part(folders.SafeZone, "SafeZoneInnerGlow", Vector3.new(50, 0.08, 50), CFrame.new(-80, 0.61, -100), Color3.fromRGB(90, 245, 220), Enum.Material.Neon, false, false)
part(folders.SafeZone, "RescuePad", Vector3.new(22, 0.1, 22), CFrame.new(-80, 0.72, -98), Color3.fromRGB(75, 155, 255), Enum.Material.Neon, false, false)

local playerSpawn = Instance.new("SpawnLocation")
playerSpawn.Name = "PlayerSpawn"
playerSpawn.Size = Vector3.new(10, 1, 10)
playerSpawn.Color = Color3.fromRGB(72, 190, 255)
playerSpawn.Material = Enum.Material.SmoothPlastic
playerSpawn.Anchored = true
playerSpawn.CanCollide = true
playerSpawn.CanTouch = false
playerSpawn.CanQuery = true
playerSpawn.CFrame = CFrame.new(-80, 1, -95)
playerSpawn.Neutral = true
playerSpawn.Parent = folders.SafeZone

local safeSign = part(folders.SafeZone, "SafeZoneSign", Vector3.new(24, 8, 1), CFrame.new(-80, 7, -67), Color3.fromRGB(20, 120, 145), Enum.Material.SmoothPlastic, false, false)
labelSurface(safeSign, "SAFE ZONE", Enum.NormalId.Front, Color3.fromRGB(20, 120, 145), Color3.fromRGB(255, 255, 255))
local rescueBoard = part(folders.SafeZone, "RescueBoard", Vector3.new(18, 8, 1), CFrame.new(-47, 5, -102), Color3.fromRGB(32, 72, 90), Enum.Material.SmoothPlastic, false, false)
labelSurface(rescueBoard, "RESCUE\nSTATUS", Enum.NormalId.Right, Color3.fromRGB(32, 72, 90), Color3.fromRGB(160, 255, 235))

-- Low, non-blocking fence rails around safe zone. Open toward road.
for _, spec in ipairs({
	{"FenceBack", Vector3.new(62, 2, 1), CFrame.new(-80, 2, -130)},
	{"FenceLeft", Vector3.new(1, 2, 55), CFrame.new(-111, 2, -102)},
	{"FenceRight", Vector3.new(1, 2, 55), CFrame.new(-49, 2, -102)},
}) do
	part(folders.SafeZone, spec[1], spec[2], spec[3], Color3.fromRGB(185, 245, 238), Enum.Material.SmoothPlastic, false, false)
end

-- Decorations helpers.
local function streetLight(name, x, z)
	local pole = cylinder(folders.Decorations, name .. "_Pole", Vector3.new(0.45, 10, 0.45), CFrame.new(x, 5, z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(80, 90, 96), Enum.Material.Metal, false, false)
	local head = part(folders.Decorations, name .. "_Head", Vector3.new(2.4, 0.8, 2.4), CFrame.new(x, 10.2, z), Color3.fromRGB(255, 235, 155), Enum.Material.Neon, false, false)
	addPointLight(head, Color3.fromRGB(255, 230, 165), 1.4, 28)
end
for _, p in ipairs({{-28, -35}, {28, -10}, {-28, 55}, {28, 85}, {-52, 112}, {52, 112}, {-105, -82}, {-55, -72}}) do
	streetLight("StreetLight_" .. p[1] .. "_" .. p[2], p[1], p[2])
end

local function crate(name, x, z, color)
	part(folders.Decorations, name, Vector3.new(5, 3, 5), CFrame.new(x, 1.5, z), color, Enum.Material.WoodPlanks, false, false)
end
crate("MedicalCrate_SafeZone", -95, -86, Color3.fromRGB(235, 250, 245))
crate("MedicalCrate_Clinic", -54, -2, Color3.fromRGB(235, 250, 245))
crate("SupplyCrate_Depot", -98, 68, Color3.fromRGB(145, 110, 210))
crate("SupplyCrate_Market", 22, -26, Color3.fromRGB(220, 175, 95))

local function cone(name, x, z)
	cylinder(folders.Decorations, name, Vector3.new(2, 3, 2), CFrame.new(x, 1.5, z), Color3.fromRGB(255, 145, 60), Enum.Material.SmoothPlastic, false, false)
end
for _, p in ipairs({{-12, 42}, {12, 42}, {-14, 74}, {14, 74}, {35, 100}, {-35, 100}}) do cone("RoadCone_" .. p[1] .. "_" .. p[2], p[1], p[2]) end

local function bench(name, x, z, rot)
	local cf = CFrame.new(x, 1.6, z) * CFrame.Angles(0, math.rad(rot or 0), 0)
	part(folders.Decorations, name .. "_Seat", Vector3.new(8, 0.8, 2), cf, Color3.fromRGB(125, 85, 55), Enum.Material.WoodPlanks, false, false)
	part(folders.Decorations, name .. "_Back", Vector3.new(8, 2.2, 0.7), cf * CFrame.new(0, 1.2, 1.1), Color3.fromRGB(125, 85, 55), Enum.Material.WoodPlanks, false, false)
end
bench("Bench_SafeZone", -103, -72, 20)
bench("Bench_Market", 24, -6, -15)

local function tree(name, x, z)
	cylinder(folders.Decorations, name .. "_Trunk", Vector3.new(2, 7, 2), CFrame.new(x, 3.5, z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(110, 75, 45), Enum.Material.Wood, false, false)
	local crown = part(folders.Decorations, name .. "_Crown", Vector3.new(9, 9, 9), CFrame.new(x, 9, z), Color3.fromRGB(65, 175, 100), Enum.Material.SmoothPlastic, false, false)
	crown.Shape = Enum.PartType.Ball
end
for _, p in ipairs({{-120, -40}, {-118, 40}, {118, 20}, {118, 92}, {-28, -108}, {35, -118}}) do tree("Tree_" .. p[1] .. "_" .. p[2], p[1], p[2]) end

-- Clear map boundaries. Collidable/queryable walls are intentional path blockers at map edge only.
part(folders.Boundaries, "Boundary_North", Vector3.new(MAP_SIZE, 12, 3), CFrame.new(0, 6, 151), Color3.fromRGB(82, 125, 115), Enum.Material.SmoothPlastic, true, true)
part(folders.Boundaries, "Boundary_South", Vector3.new(MAP_SIZE, 12, 3), CFrame.new(0, 6, -151), Color3.fromRGB(82, 125, 115), Enum.Material.SmoothPlastic, true, true)
part(folders.Boundaries, "Boundary_East", Vector3.new(3, 12, MAP_SIZE), CFrame.new(151, 6, 0), Color3.fromRGB(82, 125, 115), Enum.Material.SmoothPlastic, true, true)
part(folders.Boundaries, "Boundary_West", Vector3.new(3, 12, MAP_SIZE), CFrame.new(-151, 6, 0), Color3.fromRGB(82, 125, 115), Enum.Material.SmoothPlastic, true, true)

-- Hidden zombie spawn markers outside play-critical clutter.
local spawnPositions = {
	{"Spawn_MainRoad", Vector3.new(0, 1, 120)},
	{"Spawn_LeftStreet", Vector3.new(-70, 1, 100)},
	{"Spawn_RightStreet", Vector3.new(70, 1, 100)},
	{"Spawn_BackStreet", Vector3.new(0, 1, 140)},
	{"Spawn_MarketSide", Vector3.new(50, 1, 60)},
	{"Spawn_SchoolSide", Vector3.new(-50, 1, 60)},
}
for _, info in ipairs(spawnPositions) do
	local spawnPart = part(zombieSpawns, info[1], Vector3.new(4, 1, 4), CFrame.new(info[2]), Color3.fromRGB(40, 140, 90), Enum.Material.SmoothPlastic, false, false)
	spawnPart.Transparency = 1
end

print("✓ Map Builder: Polished Rescue Town created successfully")
print("✓ Safe Zone at: (-80, 0, -100)")
print("✓ Player spawn at: (-80, 1, -95)")
print("✓ Zombie spawn points: " .. #spawnPositions)
print("✓ Buildings: " .. #buildingData)
print("✓ Map polish folders organized under Workspace.Map")
