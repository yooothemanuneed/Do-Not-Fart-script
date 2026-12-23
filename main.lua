local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local holdEvent = ReplicatedStorage:FindFirstChild("HoldPromptEvent")
if not holdEvent then
	holdEvent = Instance.new("RemoteEvent")
	holdEvent.Name = "HoldPromptEvent"
	holdEvent.Parent = ReplicatedStorage
end

local function runAutoLever(player, statusBtn)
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

	statusBtn.Text = "Auto Lever"
end

local function setupPlayerGui(player)
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("AutoLeverGui") then return end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AutoLeverGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	local leverBtn = Instance.new("TextButton")
	leverBtn.Name = "AutoLeverButton"
	leverBtn.Size = UDim2.new(0, 160, 0, 44)
	leverBtn.Position = UDim2.new(0, 15, 0.5, -22)
	leverBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
	leverBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	leverBtn.Font = Enum.Font.GothamBold
	leverBtn.TextSize = 15
	leverBtn.Text = "Auto Lever"
	leverBtn.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = leverBtn

	local playerIsRunning = false

	leverBtn.MouseButton1Click:Connect(function()
		if playerIsRunning then return end
		playerIsRunning = true
		task.spawn(function()
			runAutoLever(player, leverBtn)
			playerIsRunning = false
		end)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayerGui, p)
end
Players.PlayerAdded:Connect(setupPlayerGui)
