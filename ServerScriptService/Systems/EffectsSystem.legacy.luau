-- EffectsSystem - Simple visual feedback
-- Location: ServerScriptService/Systems/EffectsSystem

local Workspace = game:GetService("Workspace")

local function createCureEffect(position)
	local effect = Instance.new("Model")
	effect.Name = "CureEffect"
	effect.Parent = Workspace

	for i = 1, 8 do
		local particle = Instance.new("Part")
		particle.Name = "Particle"
		particle.Shape = Enum.PartType.Ball
		particle.Size = Vector3.new(0.6, 0.6, 0.6)
		particle.Color = Color3.fromRGB(0, 200, 255)
		particle.CanCollide = false
		particle.CFrame = CFrame.new(position)
		particle.Parent = effect

		local direction = (particle.Position - position).Unit
		task.spawn(function()
			for t = 1, 0, -0.1 do
				if particle.Parent then
					particle.Position = particle.Position + direction * 1
					particle.Transparency = 1 - t
				end
				task.wait(0.05)
			end
			if particle.Parent then particle:Destroy() end
		end)
	end

	game:GetService("Debris"):AddItem(effect, 2)
end

print("✓ EffectsSystem loaded")
