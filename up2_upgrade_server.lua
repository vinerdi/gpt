local buyUpgradeEvent = game.ReplicatedStorage:WaitForChild("BuyUpgrade2")

local basePrice = 100
local growth = 1.6
local maxLevel = 20

local function getPrice(level)
	return math.floor(basePrice * (growth ^ level))
end

buyUpgradeEvent.OnServerEvent:Connect(function(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local money = leaderstats and leaderstats:FindFirstChild("Money")
	local upgrade = player:FindFirstChild("Upgrade2")

	if not money or not upgrade then
		return
	end

	if upgrade.Value >= maxLevel then
		buyUpgradeEvent:FireClient(player, false, "MAX", upgrade.Value, 0)
		return
	end

	local price = getPrice(upgrade.Value)
	if money.Value < price then
		buyUpgradeEvent:FireClient(player, false, "NO_MONEY", upgrade.Value, price)
		return
	end

	money.Value -= price
	upgrade.Value += 1

	local nextPrice = getPrice(upgrade.Value)
	buyUpgradeEvent:FireClient(player, true, "OK", upgrade.Value, nextPrice)
end)
