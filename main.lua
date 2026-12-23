local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 1. Create or find the RemoteEvent automatically
local leverEvent = ReplicatedStorage:FindFirstChild("AdminLeverEvent")
if not leverEvent then
	leverEvent = Instance.new("RemoteEvent")
	leverEvent.Name = "AdminLeverEvent"
	leverEvent.Parent = ReplicatedStorage
end

-- 2. Server Lever Logic
local isAutoLooping = false
local debounce = false

local function triggerAllLevers(player, targetState)
	local foundCount = 0

	for _, obj in ipairs(workspace:GetDescendants()) do
		if string.find(string.lower(obj.Name), "lever") then
			foundCount += 1

			for _, child in ipairs(obj:GetDescendants()) do
				if child:IsA("BoolValue") then
					if targetState ~= nil then
						child.Value = targetState
					else
						child.Value = not child.Value
					end
				end
			end
		end
	end

	print("Detected and triggered " .. foundCount .. " lever objects.")
end

leverEvent.OnServerEvent:Connect(function(player, action)
	if debounce then return end
	debounce = true
	task.delay(0.5, function() debounce = false end)

	if action == "TurnOn" then
		isAutoLooping = false
		triggerAllLevers(player, true)
	elseif action == "ToggleAuto" then
		isAutoLooping = not isAutoLooping
		print(player.Name .. " set Auto-Loop to:", isAutoLooping)

		task.spawn(function()
			while isAutoLooping do
				triggerAllLevers(player, true)
				task.wait(2)
				if not isAutoLooping then break end
				triggerAllLevers(player, false)
				task.wait(2)
			end
		end)
	end
end)

-- 3. Build the GUI for each player when they join
local function setupPlayerGui(player)
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("AdminPanelGui") then return end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AdminPanelGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	local openBtn = Instance.new("TextButton")
	openBtn.Name = "OpenToggle"
	openBtn.Size = UDim2.new(0, 110, 0, 36)
	openBtn.Position = UDim2.new(0, 15, 0.5, -18)
	openBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	openBtn.Font = Enum.Font.GothamBold
	openBtn.TextSize = 14
	openBtn.Text = "⚙️ Admin"
	openBtn.Parent = screenGui

	local openCorner = Instance.new("UICorner")
	openCorner.CornerRadius = UDim.new(0, 8)
	openCorner.Parent = openBtn

	local panel = Instance.new("Frame")
	panel.Name = "MainPanel"
	panel.Size = UDim2.new(0, 220, 0, 155)
	panel.Position = UDim2.new(0.5, -110, 0.5, -77)
	panel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	panel.Visible = false
	panel.Parent = screenGui

	local panelCorner = Instance.new("UICorner")
	panelCorner.CornerRadius = UDim.new(0, 12)
	panelCorner.Parent = panel

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 35)
	title.BackgroundTransparency = 1
	title.Text = "LEVER CONTROLS"
	title.TextColor3 = Color3.fromRGB(200, 200, 210)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.Parent = panel

	local function makeButton(name, text, yPos, color)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.Size = UDim2.new(0.85, 0, 0, 42)
		btn.Position = UDim2.new(0.075, 0, 0, yPos)
		btn.BackgroundColor3 = color
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 14
		btn.Text = text
		btn.Parent = panel

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn

		return btn
	end

	local turnOnBtn = makeButton("TurnOnButton", "Force Lever ON", 42, Color3.fromRGB(46, 160, 67))
	local autoLoopBtn = makeButton("AutoLoopButton", "Toggle Auto-Loop", 94, Color3.fromRGB(56, 139, 253))

	-- Server-compatible button connections
	openBtn.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
	end)

	turnOnBtn.MouseButton1Click:Connect(function()
		isAutoLooping = false
		triggerAllLevers(player, true)
	end)

	autoLoopBtn.MouseButton1Click:Connect(function()
		isAutoLooping = not isAutoLooping
		print(player.Name .. " set Auto-Loop to:", isAutoLooping)

		task.spawn(function()
			while isAutoLooping do
				triggerAllLevers(player, true)
				task.wait(2)
				if not isAutoLooping then break end
				triggerAllLevers(player, false)
				task.wait(2)
			end
		end)
	end)
end

-- Run for players already in game and future players
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayerGui, p)
end
Players.PlayerAdded:Connect(setupPlayerGui)
