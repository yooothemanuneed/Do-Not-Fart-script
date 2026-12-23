local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local holdEvent = ReplicatedStorage:FindFirstChild("HoldPromptEvent")
if not holdEvent then
	holdEvent = Instance.new("RemoteEvent")
	holdEvent.Name = "HoldPromptEvent"
	holdEvent.Parent = ReplicatedStorage
end

local function autoCompleteLevers(player, statusBtn)
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	statusBtn.Text = "Completing Levers..."
	statusBtn.BackgroundColor3 = Color3.fromRGB(210, 153, 34)

	for _, obj in ipairs(workspace:GetDescendants()) do
		if string.find(string.lower(obj.Name), "lever") then
			local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
			local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)

			if prompt and prompt.Enabled and targetPart then
				rootPart.CFrame = targetPart.CFrame * CFrame.new(0, 0, 3)
				task.wait(0.25)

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
end

local function setupPlayerGui(player)
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("AutoCompleteGui") then return end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AutoCompleteGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Single standalone button on the left side of the screen
	local autoCompleteBtn = Instance.new("TextButton")
	autoCompleteBtn.Name = "AutoCompleteButton"
	autoCompleteBtn.Size = UDim2.new(0, 190, 0, 44)
	autoCompleteBtn.Position = UDim2.new(0, 15, 0.5, -22)
	autoCompleteBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
	autoCompleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	autoCompleteBtn.Font = Enum.Font.GothamBold
	autoCompleteBtn.TextSize = 14
	autoCompleteBtn.Text = "Auto Complete Levers"
	autoCompleteBtn.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = autoCompleteBtn

	local playerIsRunning = false
	autoCompleteBtn.MouseButton1Click:Connect(function()
		if playerIsRunning then return end
		playerIsRunning = true
		task.spawn(function()
			autoCompleteLevers(player, autoCompleteBtn)
			playerIsRunning = false
		end)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayerGui, p)
end
Players.PlayerAdded:Connect(setupPlayerGui)
