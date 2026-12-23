local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local holdEvent = ReplicatedStorage:FindFirstChild("HoldPromptEvent")
if not holdEvent then
	holdEvent = Instance.new("RemoteEvent")
	holdEvent.Name = "HoldPromptEvent"
	holdEvent.Parent = ReplicatedStorage
end

-- Helper: Teleports to all active levers and holds E until each completes
local function runAutoLevers(player, statusBtn)
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	if statusBtn then
		statusBtn.Text = "Completing Levers..."
		statusBtn.BackgroundColor3 = Color3.fromRGB(210, 153, 34)
	end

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
end

-- Helper: Completes levers first, then teleports through stage checkpoints/finish
local function runAutoStage(player, statusBtn)
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	-- Step 1: Complete all levers first
	runAutoLevers(player, statusBtn)

	-- Step 2: Find stage checkpoints or finish parts in Workspace
	statusBtn.Text = "Completing Stage..."
	statusBtn.BackgroundColor3 = Color3.fromRGB(56, 139, 253)

	local stageTargets = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("SpawnLocation") then
			local lowerName = string.lower(obj.Name)
			if string.find(lowerName, "checkpoint") or string.find(lowerName, "stage") or string.find(lowerName, "finish") or string.find(lowerName, "end") then
				table.insert(stageTargets, obj)
			end
		end
	end

	-- Sort numbered checkpoints/stages in ascending order (e.g., Stage1, Stage2, Finish)
	table.sort(stageTargets, function(a, b)
		local numA = tonumber(string.match(a.Name, "%d+")) or 999999
		local numB = tonumber(string.match(b.Name, "%d+")) or 999999
		if numA == numB then
			return a.Name < b.Name
		end
		return numA < numB
	end)

	-- Teleport 3 studs above each checkpoint/finish part to trigger Touched events
	for _, part in ipairs(stageTargets) do
		if part and part.Parent then
			rootPart.CFrame = part.CFrame + Vector3.new(0, 3, 0)
			task.wait(0.25)
		end
	end
end

local function setupPlayerGui(player)
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("AutoCompleteGui") then return end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AutoCompleteGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Button 1: Auto Complete Levers Only
	local leversBtn = Instance.new("TextButton")
	leversBtn.Name = "AutoLeversButton"
	leversBtn.Size = UDim2.new(0, 190, 0, 42)
	leversBtn.Position = UDim2.new(0, 15, 0.5, -46)
	leversBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
	leversBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	leversBtn.Font = Enum.Font.GothamBold
	leversBtn.TextSize = 14
	leversBtn.Text = "Auto Complete Levers"
	leversBtn.Parent = screenGui

	local leversCorner = Instance.new("UICorner")
	leversCorner.CornerRadius = UDim.new(0, 8)
	leversCorner.Parent = leversBtn

	-- Button 2: Auto Complete Stage (Includes Levers + Checkpoints/Finish)
	local stageBtn = Instance.new("TextButton")
	stageBtn.Name = "AutoStageButton"
	stageBtn.Size = UDim2.new(0, 190, 0, 42)
	stageBtn.Position = UDim2.new(0, 15, 0.5, 4)
	stageBtn.BackgroundColor3 = Color3.fromRGB(56, 139, 253)
	stageBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	stageBtn.Font = Enum.Font.GothamBold
	stageBtn.TextSize = 14
	stageBtn.Text = "Auto Complete Stage"
	stageBtn.Parent = screenGui

	local stageCorner = Instance.new("UICorner")
	stageCorner.CornerRadius = UDim.new(0, 8)
	stageCorner.Parent = stageBtn

	local playerIsRunning = false

	leversBtn.MouseButton1Click:Connect(function()
		if playerIsRunning then return end
		playerIsRunning = true
		task.spawn(function()
			runAutoLevers(player, leversBtn)
			leversBtn.Text = "Levers Completed!"
			leversBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
			task.wait(1.5)
			leversBtn.Text = "Auto Complete Levers"
			playerIsRunning = false
		end)
	end)

	stageBtn.MouseButton1Click:Connect(function()
		if playerIsRunning then return end
		playerIsRunning = true
		task.spawn(function()
			runAutoStage(player, stageBtn)
			stageBtn.Text = "Stage Completed!"
			stageBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
			task.wait(1.5)
			stageBtn.Text = "Auto Complete Stage"
			stageBtn.BackgroundColor3 = Color3.fromRGB(56, 139, 253)
			playerIsRunning = false
		end)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayerGui, p)
end
Players.PlayerAdded:Connect(setupPlayerGui)
