local Players = game:GetService("Players")

local player = Players.LocalPlayer
local button = script.Parent
local remote = game.ReplicatedStorage:WaitForChild("SpawnEvent")

local cooldown = false

-- Настройки кулдауна спавна
local baseCdTime = 3
local cdReductionPerLevel = 0.2
local minCdTime = 0.5

local function getUpgradeLevel()
	local upgrade = player:FindFirstChild("Upgrade2")
	if not upgrade then
		return 0
	end

	return upgrade.Value
end

local function getCurrentCooldownTime()
	local reduced = baseCdTime - (getUpgradeLevel() * cdReductionPerLevel)
	return math.max(minCdTime, reduced)
end

button.MouseButton1Click:Connect(function()
	if cooldown then
		return
	end

	cooldown = true
	remote:FireServer()

	local cdTime = getCurrentCooldownTime()
	local timeLeft = cdTime

	while timeLeft > 0 do
		button.Text = string.format("CD: %.1f", timeLeft)
		task.wait(0.1)
		timeLeft -= 0.1
	end

	button.Text = "SPAWN"
	cooldown = false
end)
