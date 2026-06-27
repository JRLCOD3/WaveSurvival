-- DecorationSystem
-- Adds approved decorations to Rescue Town map
-- All decorations are script-free and non-collidable

local Workspace = game:GetService("Workspace")

local mapFolder = Workspace:FindFirstChild("Map")
if not mapFolder then
	print("✗ Map folder not found - skipping decorations")
	return
end

local decorFolder = mapFolder:FindFirstChild("Decorations")
if not decorFolder then
	print("✗ Decorations folder not found")
	return
end

-- Helper function to create a street light
local function createStreetLight(name, position)
	local light = Instance.new("Model")
	light.Name = name
	light.Parent = decorFolder

	-- Post
	local post = Instance.new("Part")
	post.Name = "Post"
	post.Shape = Enum.PartType.Block
	post.Size = Vector3.new(0.5, 8, 0.5)
	post.Color = Color3.fromRGB(80, 80, 80)
	post.Material = Enum.Material.Metal
	post.TopSurface = Enum.SurfaceType.Smooth
	post.BottomSurface = Enum.SurfaceType.Smooth
	post.CanCollide = false
	post.CanTouch = false
	post.CanQuery = false
	post.Anchored = true
	post.CFrame = CFrame.new(position + Vector3.new(0, 4, 0))
	post.Parent = light

	-- Lamp head
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1, 1, 1)
	head.Color = Color3.fromRGB(220, 220, 180)
	head.Material = Enum.Material.SmoothPlastic
	head.CanCollide = false
	head.CanTouch = false
	head.CanQuery = false
	head.Anchored = true
	head.CFrame = CFrame.new(position + Vector3.new(0, 8.5, 0))
	head.Parent = light

	-- Light source
	local pointLight = Instance.new("PointLight")
	pointLight.Parent = head
	pointLight.Brightness = 2
	pointLight.Range = 30
	pointLight.Color = Color3.fromRGB(255, 255, 200)

	light.PrimaryPart = post
	return light
end

-- Helper function to create a sign
local function createSign(name, position, text)
	local sign = Instance.new("Model")
	sign.Name = name
	sign.Parent = decorFolder

	-- Post
	local post = Instance.new("Part")
	post.Name = "Post"
	post.Shape = Enum.PartType.Block
	post.Size = Vector3.new(0.3, 4, 0.3)
	post.Color = Color3.fromRGB(139, 69, 19)
	post.Material = Enum.Material.Wood
	post.CanCollide = false
	post.CanTouch = false
	post.CanQuery = false
	post.Anchored = true
	post.CFrame = CFrame.new(position + Vector3.new(0, 2, 0))
	post.Parent = sign

	-- Sign board
	local board = Instance.new("Part")
	board.Name = "Board"
	board.Shape = Enum.PartType.Block
	board.Size = Vector3.new(3, 2, 0.3)
	board.Color = Color3.fromRGB(200, 180, 100)
	board.Material = Enum.Material.Wood
	board.CanCollide = false
	board.CanTouch = false
	board.CanQuery = false
	board.Anchored = true
	board.CFrame = CFrame.new(position + Vector3.new(0, 4, 0))
	board.Parent = sign

	-- Text label (via Surface GUI)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = board

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundColor3 = Color3.fromRGB(200, 180, 100)
	textLabel.BackgroundTransparency = 0
	textLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
	textLabel.TextSize = 24
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Text = text
	textLabel.Parent = gui

	sign.PrimaryPart = post
	return sign
end

-- Helper function to create a medical crate
local function createMedicalCrate(name, position)
	local crate = Instance.new("Model")
	crate.Name = name
	crate.Parent = decorFolder

	-- Main box
	local box = Instance.new("Part")
	box.Name = "Box"
	box.Shape = Enum.PartType.Block
	box.Size = Vector3.new(2, 2, 2)
	box.Color = Color3.fromRGB(200, 50, 50)
	box.Material = Enum.Material.Metal
	box.CanCollide = false
	box.CanTouch = false
	box.CanQuery = false
	box.Anchored = true
	box.CFrame = CFrame.new(position + Vector3.new(0, 1, 0))
	box.Parent = crate

	-- Medical cross
	local crossH = Instance.new("Part")
	crossH.Name = "CrossH"
	crossH.Shape = Enum.PartType.Block
	crossH.Size = Vector3.new(1.2, 0.3, 0.1)
	crossH.Color = Color3.fromRGB(255, 255, 255)
	crossH.Material = Enum.Material.SmoothPlastic
	crossH.CanCollide = false
	crossH.CanTouch = false
	crossH.CanQuery = false
	crossH.Anchored = true
	crossH.CFrame = CFrame.new(position + Vector3.new(0, 1.5, 1.05))
	crossH.Parent = crate

	local crossV = Instance.new("Part")
	crossV.Name = "CrossV"
	crossV.Shape = Enum.PartType.Block
	crossV.Size = Vector3.new(0.3, 1.2, 0.1)
	crossV.Color = Color3.fromRGB(255, 255, 255)
	crossV.Material = Enum.Material.SmoothPlastic
	crossV.CanCollide = false
	crossV.CanTouch = false
	crossV.CanQuery = false
	crossV.Anchored = true
	crossV.CFrame = CFrame.new(position + Vector3.new(0, 1.5, 1.05))
	crossV.Parent = crate

	crate.PrimaryPart = box
	return crate
end

-- Helper function to create a park bench
local function createBench(name, position)
	local bench = Instance.new("Model")
	bench.Name = name
	bench.Parent = decorFolder

	-- Left leg
	local legL = Instance.new("Part")
	legL.Name = "LegLeft"
	legL.Shape = Enum.PartType.Block
	legL.Size = Vector3.new(0.4, 1, 0.4)
	legL.Color = Color3.fromRGB(139, 69, 19)
	legL.Material = Enum.Material.Wood
	legL.CanCollide = false
	legL.CanTouch = false
	legL.CanQuery = false
	legL.Anchored = true
	legL.CFrame = CFrame.new(position + Vector3.new(-1.5, 0.5, 0))
	legL.Parent = bench

	-- Right leg
	local legR = Instance.new("Part")
	legR.Name = "LegRight"
	legR.Shape = Enum.PartType.Block
	legR.Size = Vector3.new(0.4, 1, 0.4)
	legR.Color = Color3.fromRGB(139, 69, 19)
	legR.Material = Enum.Material.Wood
	legR.CanCollide = false
	legR.CanTouch = false
	legR.CanQuery = false
	legR.Anchored = true
	legR.CFrame = CFrame.new(position + Vector3.new(1.5, 0.5, 0))
	legR.Parent = bench

	-- Seat
	local seat = Instance.new("Part")
	seat.Name = "Seat"
	seat.Shape = Enum.PartType.Block
	seat.Size = Vector3.new(4, 0.5, 1)
	seat.Color = Color3.fromRGB(139, 69, 19)
	seat.Material = Enum.Material.Wood
	seat.CanCollide = false
	seat.CanTouch = false
	seat.CanQuery = false
	seat.Anchored = true
	seat.CFrame = CFrame.new(position + Vector3.new(0, 1.1, 0))
	seat.Parent = bench

	-- Backrest
	local back = Instance.new("Part")
	back.Name = "Backrest"
	back.Shape = Enum.PartType.Block
	back.Size = Vector3.new(4, 1.5, 0.3)
	back.Color = Color3.fromRGB(139, 69, 19)
	back.Material = Enum.Material.Wood
	back.CanCollide = false
	back.CanTouch = false
	back.CanQuery = false
	back.Anchored = true
	back.CFrame = CFrame.new(position + Vector3.new(0, 1.6, -0.65))
	back.Parent = bench

	bench.PrimaryPart = seat
	return bench
end

-- ===== ADD DECORATIONS =====

-- Street lights
createStreetLight("StreetLight_MainRoad", Vector3.new(0, 0.5, -30))
createStreetLight("StreetLight_MainRoad2", Vector3.new(40, 0.5, 60))
createStreetLight("StreetLight_SafeZone", Vector3.new(-80, 0.5, -70))

-- Direction signs
createSign("Sign_SafeZone", Vector3.new(-50, 0, -60), "SAFE ZONE →")
createSign("Sign_Clinic", Vector3.new(-70, 0, -50), "CLINIC")
createSign("Sign_RescueRoute", Vector3.new(0, 0, 80), "RESCUE ROUTE")

-- Medical crates
createMedicalCrate("MedicalCrate_SafeZone", Vector3.new(-80, 0, -80))
createMedicalCrate("MedicalCrate_Clinic", Vector3.new(-70, 0, -30))

-- Park bench
createBench("Bench_SafeZone", Vector3.new(-60, 0, -100))

print("✓ DecorationSystem loaded")
print("✓ 3 street lights added")
print("✓ 3 direction signs added")
print("✓ 2 medical crates added")
print("✓ 1 park bench added")
print("✓ All decorations are script-free and non-collidable")
