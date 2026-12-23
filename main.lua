local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 1. Create the RemoteEvent to tell the client to hold E
local holdEvent = ReplicatedStorage:FindFirstChild("HoldPromptEvent")
if not holdEvent then
	holdEvent = Instance.new("RemoteEvent")
	holdEvent.Name = "HoldPromptEvent"
	holdEvent.Parent = ReplicatedStorage
end

local isRunning = false

-- 2. Teleport to each lever and trigger the client hold until it completes
local function autoCompleteLevers(player, statusBtn)
	if isRunning then return end
	isRunning = true

	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		isRunning = false
		return
	end

	statusBtn.Text = "Running..."
	statusBtn.BackgroundColor3 = Color3.fromRGB(210, 153, 34)

	for _, obj in ipairs(workspace:GetDescendants()) do
		if string.find(string.lower(obj.Name), "lever") then
			local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
			local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)

			-- Only teleport if the prompt is still visible (Enabled)
			if prompt and prompt.Enabled and targetPart then
				-- Teleport 3 studs in front of the lever
				rootPart.CFrame = targetPart.CFrame * CFrame.new(0, 0, 3)
				task.wait(0.25)

				-- Tell the client to hold E until the prompt disables
				holdEvent:FireClient(player, prompt)

				local startTime = os.clock()
				while prompt.Enabled and (os.clock() - startTime) < (prompt.HoldDuration + 1.5) do
					task.wait(0.1)
				end

				task.wait(0.2)
			end
		end
	end

	statusBtn.Text = "Completed!"
	statusBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
	task.wait(1.5)

	statusBtn.Text = "Auto Complete Levers"
	isRunning = false
end

-- 3. Build the Updated UI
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
	panel.Size = UDim2.new(0, 220, 0, 110)
	panel.Position = UDim2.new(0.5, -110, 0.5, -55)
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

	local autoCompleteBtn = Instance.new("TextButton")
	autoCompleteBtn.Name = "AutoCompleteButton"
	autoCompleteBtn.Size = UDim2.new(0.85, 0, 0, 46)
	autoCompleteBtn.Position = UDim2.new(0.075, 0, 0, 44)
	autoCompleteBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
	autoCompleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	autoCompleteBtn.Font = Enum.Font.GothamBold
	autoCompleteBtn.TextSize = 14
	autoCompleteBtn.Text = "Auto Complete Levers"
	autoCompleteBtn.Parent = panel

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = autoCompleteBtn

	openBtn.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
	end)

	autoCompleteBtn.MouseButton1Click:Connect(function()
		task.spawn(autoCompleteLevers, player, autoCompleteBtn)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayerGui, p)
end
Players.PlayerAdded:Connect(setupPlayerGui)
