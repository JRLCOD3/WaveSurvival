-- PolishPass
-- Minor visual polish - no major assets, no path blockers
-- All changes are purely visual

local Workspace = game:GetService("Workspace")

-- Wait for MapBuilder to create the Map folder
local mapFolder = Workspace:WaitForChild("Map", 5)
if not mapFolder then
	print("✗ Map folder not found - skipping polish")
	return
end

-- ===== POLISH PASS =====

-- 1. Enhance safe zone visibility with subtle glow
local safeZoneFolder = mapFolder:FindFirstChild("SafeZone")
if safeZoneFolder then
	local safeZoneBase = safeZoneFolder:FindFirstChild("SafeZoneBase")
	if safeZoneBase then
		-- Add subtle surface glow
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = Enum.NormalId.Top
		surfaceGui.Parent = safeZoneBase

		local glowFrame = Instance.new("Frame")
		glowFrame.Size = UDim2.new(1, 0, 1, 0)
		glowFrame.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
		glowFrame.BackgroundTransparency = 0.7
		glowFrame.BorderSizePixel = 0
		glowFrame.Parent = surfaceGui

		print("✓ Safe Zone glow added")
	end
end

-- 2. Brighten street lights slightly
local decorFolder = mapFolder:FindFirstChild("Decorations")
if decorFolder then
	for _, decoration in pairs(decorFolder:GetChildren()) do
		if decoration.Name:match("StreetLight") then
			local head = decoration:FindFirstChild("Head")
			if head then
				local pointLight = head:FindFirstChildOfClass("PointLight")
				if pointLight then
					pointLight.Brightness = 3 -- Increased from 2
					print("✓ Street light brightness enhanced: " .. decoration.Name)
				end
			end
		end
	end
end

-- 3. Add subtle road markings (visual only, no collision)
local roadsFolder = mapFolder:FindFirstChild("Roads")
if roadsFolder then
	local mainRoad = roadsFolder:FindFirstChild("MainRoad")
	if mainRoad then
		-- Add center line marker (visual only)
		local centerLine = Instance.new("Part")
		centerLine.Name = "CenterLine"
		centerLine.Shape = Enum.PartType.Block
		centerLine.Size = Vector3.new(1, 0.1, 150)
		centerLine.Color = Color3.fromRGB(255, 255, 200)
		centerLine.Material = Enum.Material.SmoothPlastic
		centerLine.CanCollide = false
		centerLine.CanTouch = false
		centerLine.CanQuery = false
		centerLine.Anchored = true
		centerLine.CFrame = mainRoad.CFrame + Vector3.new(0, 0.3, 0)
		centerLine.Parent = roadsFolder

		print("✓ Road center line added")
	end
end

-- 4. Enhance sign visibility by adjusting text contrast
local signNames = {"Sign_SafeZone", "Sign_Clinic", "Sign_RescueRoute"}
if decorFolder then
	for _, signName in pairs(signNames) do
		local sign = decorFolder:FindFirstChild(signName)
		if sign then
			local board = sign:FindFirstChild("Board")
			if board then
				local gui = board:FindFirstChildOfClass("SurfaceGui")
				if gui then
					local textLabel = gui:FindFirstChild("Text")
					if textLabel then
						textLabel.TextScaled = true
						textLabel.BackgroundTransparency = 0.1
						print("✓ Sign enhanced: " .. signName)
					end
				end
			end
		end
	end
end

-- 5. Add subtle medical cross glow to crates
local crateNames = {"MedicalCrate_SafeZone", "MedicalCrate_Clinic"}
if decorFolder then
	for _, crateName in pairs(crateNames) do
		local crate = decorFolder:FindFirstChild(crateName)
		if crate then
			local crossH = crate:FindFirstChild("CrossH")
			if crossH then
				crossH.Material = Enum.Material.Neon
				crossH.Color = Color3.fromRGB(255, 200, 200)
				print("✓ Crate polish: " .. crateName)
			end
		end
	end
end

-- 6. Subtle glow on bench
local benchName = "Bench_SafeZone"
if decorFolder then
	local bench = decorFolder:FindFirstChild(benchName)
	if bench then
		local seat = bench:FindFirstChild("Seat")
		if seat then
			seat.Material = Enum.Material.SmoothPlastic
			seat.Color = Color3.fromRGB(139, 69, 19)
			print("✓ Bench polished")
		end
	end
end

print("✓ PolishPass complete - minor visual enhancements applied")
