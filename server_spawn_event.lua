local remote = game.ReplicatedStorage:WaitForChild("SpawnEvent")
local object = game.ServerStorage:WaitForChild("SpawnObject")

local growth = 1.5

-- Серверный анти-спам (клиентскому кулдауну доверять нельзя)
local baseCdTime = 3
local cdReductionPerLevel = 0.2
local minCdTime = 0.5
local lastSpawnAt = {}

local function getUpgradeLevel(player)
	local upgrade = player:FindFirstChild("Upgrade2")
	if not upgrade then
		return 0
	end

	return upgrade.Value
end

local function getCooldown(player)
	local reduced = baseCdTime - (getUpgradeLevel(player) * cdReductionPerLevel)
	return math.max(minCdTime, reduced)
end

remote.OnServerEvent:Connect(function(player)
	local now = os.clock()
	local lastTime = lastSpawnAt[player] or 0
	local cooldown = getCooldown(player)

	if now - lastTime < cooldown then
		return
	end

	lastSpawnAt[player] = now

	local clone = object:Clone()
	clone.Parent = workspace
	clone.Name = player.Name .. "_SpawnObject"

	local baseValue = clone:FindFirstChild("BaseValue")
	local sellValue = clone:FindFirstChild("SellValue")

	local leaderstats = player:FindFirstChild("leaderstats")
	local level = leaderstats and leaderstats:FindFirstChild("SellLevel")
	local lvl = level and level.Value or 0

	if baseValue and sellValue then
		local price = baseValue.Value * (growth ^ lvl)
		sellValue.Value = math.floor(price)
	end

	clone:PivotTo(CFrame.new(-47, 24, 29.5))

	local owner = Instance.new("ObjectValue")
	owner.Name = "Owner"
	owner.Value = player
	owner.Parent = clone

	task.wait()

	for _, part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end
end)
