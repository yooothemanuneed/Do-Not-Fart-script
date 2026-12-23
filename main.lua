local Players = game:GetService("Players")

local isAutoLooping = false

-- Teleports the player to each lever and holds its ProximityPrompt until it disappears
local function teleportAndHoldAllLevers(player)
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		warn("Character or HumanoidRootPart not found!")
		return
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if string.find(string.lower(obj.Name), "lever") then
			local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
			local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)

			-- Only teleport if the prompt exists and is still visible (Enabled)
			if prompt and prompt.Enabled and targetPart then
				-- Teleport 3 studs in front of the lever
				rootPart.CFrame = targetPart.CFrame * CFrame.new(0, 0, 3)
				task.wait(0.2)

				-- Hold the prompt until it disappears (Enabled becomes false) or times out
				prompt:InputHoldBegin()
				local startTime = os.clock()
				while prompt.Enabled and (os.clock() - startTime) < (prompt.HoldDuration + 1) do
					task.wait(0.1)
				end
				prompt:InputHoldEnd()

				task.wait(0.2)
			end
		end
	end

	print("Finished teleporting to all active levers!")
end

-- Build the Admin GUI for players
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

	local turnOnBtn = makeButton("TurnOnButton", "Teleport & Pull All", 42, Color3.fromRGB(46, 160, 67))
	local autoLoopBtn = makeButton("AutoLoopButton", "Toggle Auto-Loop", 94, Color3.fromRGB(56, 139, 253))

	openBtn.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
	end)

	turnOnBtn.MouseButton1Click:Connect(function()
		isAutoLooping = false
		task.spawn(teleportAndHoldAllLevers, player)
	end)

	autoLoopBtn.MouseButton1Click:Connect(function()
		isAutoLooping = not isAutoLooping
		print(player.Name .. " set Auto-Loop to:", isAutoLooping)

		task.spawn(function()
			while isAutoLooping do
				teleportAndHoldAllLevers(player)
				task.wait(2)
			end
		end)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayerGui, p)
end
Players.PlayerAdded:Connect(setupPlayerGui)
