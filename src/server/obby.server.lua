local Players = game:GetService("Players")


local function teleportToLastCheckpoint(humanoidRootPart)
	-- get players checkpoint number
	local player = Players:GetPlayerFromCharacter(humanoidRootPart.Parent)
	local CheckpointNumber = player:FindFirstChild("Checkpoint").Value
	-- set to spawn if no checkpoint number is found
	if not CheckpointNumber then
		CheckpointNumber = 0
	end
	-- find checkpoint with matching checkpoint number and teleport player to it
	local checkpoints = game.Workspace.Checkpoints:GetChildren()
	for _, checkpoint in ipairs(checkpoints) do
		if checkpoint:GetAttribute("CheckpointNumber") == CheckpointNumber then
			local checkPointCFrame = checkpoint.CFrame
			local heightOffset = Vector3.new(0, 10, 0)
			humanoidRootPart.CFrame = checkPointCFrame + heightOffset
			return
		end
	end
	local checkPointCFrame = game.Workspace.SpawnLocation.CFrame
	local heightOffset = Vector3.new(0, 10, 0)
	humanoidRootPart.CFrame = checkPointCFrame + heightOffset
end


local function startGame()
	local baseplate = game.Workspace.Baseplate
	baseplate:Destroy()
	
	local teleportPart = game.Workspace.TeleportPart
	teleportPart.CanCollide = false
	teleportPart.Transparency = 0.1
	teleportPart.Touched:Connect(function(partTouched)
		local partParent = partTouched.Parent
		local humanoid = partParent:FindFirstChild(("Humanoid"))
		local humanoidRootPart = partParent:FindFirstChild("HumanoidRootPart")
		local player = Players:GetPlayerFromCharacter(partParent)
		if player and humanoidRootPart and humanoid and humanoid.Health > 0 then
			teleportToLastCheckpoint(humanoidRootPart)
		end
	end)
end




startGame()


local function startLasers()
	local lasers = game.Workspace.Lasers:GetChildren()
	for _, laser in ipairs(lasers) do
		laser.Touched:Connect(function(partTouched)
			local partParent = partTouched.Parent
			local humanoid = partParent:FindFirstChild("Humanoid")
			if humanoid and humanoid.Health > 0 then
				humanoid.Health = 0
			end
		end)
	end
end

startLasers()


local TweenService = game:GetService("TweenService")

local function movePlatform(platform, startPosition, endPosition, movementTime)
	local tweenInfo = TweenInfo.new(movementTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local tweenUp = TweenService:Create(platform, tweenInfo, {Position = endPosition})
	local tweenDown = TweenService:Create(platform, tweenInfo, {Position = startPosition})
	while true do
		tweenUp:Play()
		tweenUp.Completed:Wait()
		tweenDown:Play()
		tweenDown.Completed:Wait()
	end
end


local function startMovingPlatforms()
    local platforms = game.Workspace.Platforms:GetChildren()
    for _, platform in pairs(platforms) do
        local moving = platform:FindFirstChild("moving")
        local startPosition = platform.Position
        
		if moving.Value then
			local moveSize = Vector3.new(0, 10, 0)
			local endPosition = startPosition + moveSize
			local movementTime = platform:FindFirstChild("movementTime").Value
			task.spawn(function()
				movePlatform(platform, startPosition, endPosition, movementTime)
			end)
		end
    end
end

startMovingPlatforms()

local function startCheckpoints()
	local checkpoints = game.Workspace.Checkpoints:GetChildren()
	for _, checkpoint in ipairs(checkpoints) do
		checkpoint.Touched:Connect(function(partTouched)
			local partParent = partTouched.Parent
			local humanoid = partParent:FindFirstChild("Humanoid")
			local humanoidRootPart = partParent:FindFirstChild("HumanoidRootPart")
			local player = Players:GetPlayerFromCharacter(partParent)
			if player and humanoidRootPart and humanoid and humanoid.Health > 0 then
				player.Checkpoint.Value = checkpoint:GetAttribute("checkpointNumber")
			end
		end)
	end
end

startCheckpoints()