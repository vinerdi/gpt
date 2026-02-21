local Players = game:GetService("Players")

local player = Players.LocalPlayer
local button = script.Parent -- SurfaceGui -> Frame -> UP2
local buyUpgradeEvent = game.ReplicatedStorage:WaitForChild("BuyUpgrade2")

local basePrice = 100
local growth = 1.6
local maxLevel = 20

local function getPrice(level)
	return math.floor(basePrice * (growth ^ level))
end

local function getUpgradeLevel()
	local upgrade = player:FindFirstChild("Upgrade2")
	if not upgrade then
		return 0
	end

	return upgrade.Value
end

local function renderButton()
	local level = getUpgradeLevel()

	if level >= maxLevel then
		button.Text = "UP2 MAX"
		return
	end

	button.Text = string.format("UP2 LVL %d\nPrice: %d", level, getPrice(level))
end

button.MouseButton1Click:Connect(function()
	buyUpgradeEvent:FireServer()
end)

buyUpgradeEvent.OnClientEvent:Connect(function(success, code, newLevel, nextPrice)
	if not success then
		if code == "NO_MONEY" then
			button.Text = string.format("NOT ENOUGH MONEY\nNeed: %d", nextPrice)
			task.wait(1)
			renderButton()
			return
		end

		if code == "MAX" then
			button.Text = "UP2 MAX"
			return
		end
	end

	if success then
		if newLevel >= maxLevel then
			button.Text = "UP2 MAX"
		else
			button.Text = string.format("UP2 LVL %d\nNext: %d", newLevel, nextPrice)
			task.wait(0.8)
			renderButton()
		end
	end
end)

local upgrade = player:WaitForChild("Upgrade2")
upgrade.Changed:Connect(renderButton)
renderButton()
