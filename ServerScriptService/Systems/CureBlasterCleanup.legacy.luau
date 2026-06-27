-- CureBlasterCleanup
-- Removes ALL old visual effects from CureBlaster
-- Location: ServerScriptService/Systems/CureBlasterCleanup

local starterPack = game:GetService("StarterPack")

task.wait(0.1)

local cureBlaster = starterPack:FindFirstChild("CureBlaster")
if not cureBlaster then return end

local handle = cureBlaster:FindFirstChild("Handle")
if handle then
	-- Remove ALL glow/visual effects from Handle
	for _, child in pairs(handle:GetChildren()) do
		if child:IsA("PointLight") or child:IsA("ParticleEmitter") or child:IsA("Beam") or child:IsA("Trail") or child:IsA("Fire") or child:IsA("Sparkles") then
			child:Destroy()
			print("✓ Removed " .. child.ClassName .. " from Handle")
		end
	end

	-- Fix Handle properties
	handle.Anchored = false
	handle.CanCollide = false
	handle.CanTouch = false
	handle.Transparency = 1
	handle.Massless = true
end

-- Remove ALL effects from CureBlasterVisual descendants
local visual = cureBlaster:FindFirstChild("CureBlasterVisual")
if visual then
	for _, desc in pairs(visual:GetDescendants()) do
		if desc:IsA("PointLight") or desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("Fire") or desc:IsA("Sparkles") then
			desc:Destroy()
			print("✓ Removed " .. desc.ClassName .. " from visual")
		end
	end
end

-- Set correct Grip for horizontal pointing
cureBlaster.Grip = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi/2)

print("✓ CureBlaster cleanup complete - all visual effects removed")
