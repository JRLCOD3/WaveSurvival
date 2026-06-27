-- CureBlasterMinimalFixture
-- Minimal setup ONLY: Handle properties, welding, and Grip
-- Location: ServerScriptService/Systems/CureBlasterMinimalFixture

local starterPack = game:GetService("StarterPack")

task.wait(0.3)

local tool = starterPack:FindFirstChild("CureBlaster")
if not tool then return end

local handle = tool:FindFirstChild("Handle")
local visual = tool:FindFirstChild("CureBlasterVisual")

if handle then
	-- Fix Handle to be a valid grip point
	handle.Anchored = false
	handle.CanCollide = false
	handle.CanTouch = false
	handle.Transparency = 1
	handle.Massless = true
end

-- Weld all visual parts to Handle
if visual and handle then
	for _, part in pairs(visual:GetDescendants()) do
		if part:IsA("MeshPart") or (part:IsA("BasePart") and part ~= visual) then
			part.Anchored = false
			part.CanCollide = false
			part.CanTouch = false
			part.Massless = true

			local weld = part:FindFirstChild("WeldConstraint")
			if not weld then
				weld = Instance.new("WeldConstraint")
				weld.Part0 = handle
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
end

-- Set Grip for holding in hand
-- Try simple position first: gun at hand, pulled back slightly
tool.Grip = CFrame.new(0, 0, -0.3)
tool.RequiresHandle = true

print("✓ CureBlaster minimal fixture complete")
