local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")


local function teleportToLastCheckpoint(player)
	-- get players checkpoint number
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	local leaderstats = player:WaitForChild("leaderstats")
	-- set to spawn if no checkpoint number is found
	local checkpointNumber = leaderstats:WaitForChild("checkpoint").Value or 0
	-- find checkpoint with matching checkpoint number and teleport player to it
	local checkpointsFolder = game.Workspace:WaitForChild("Checkpoints")
	for _, checkpoint in ipairs(checkpointsFolder:GetChildren()) do
		-- make sure all childern are loaded
		checkpointsFolder:WaitForChild(checkpoint.Name)
		if checkpoint:WaitForChild("checkpointNumber").Value == checkpointNumber then
			local checkPointCFrame = checkpoint.CFrame
			local heightOffset = Vector3.new(0, 10, 0)
			humanoidRootPart.CFrame = checkPointCFrame + heightOffset
			return
		end
	end
	print("no matching checkpoints")
	local checkPointCFrame = game.Workspace.SpawnLocation.CFrame
	local heightOffset = Vector3.new(0, 10, 0)
	humanoidRootPart.CFrame = checkPointCFrame + heightOffset
end


-- update players checkpoint value when they touch a checkpoint
local function startCheckpointListeners()
	local checkpoints = game.Workspace.Checkpoints:GetChildren()
	for _, checkpoint in ipairs(checkpoints) do
		checkpoint.Touched:Connect(function(partTouched)
			local partParent = partTouched.Parent
			local humanoid = partParent:FindFirstChild("Humanoid")
			local humanoidRootPart = partParent:FindFirstChild("HumanoidRootPart")
			local player = Players:GetPlayerFromCharacter(partParent)
			if player and humanoidRootPart and humanoid and humanoid.Health > 0 and checkpoint:FindFirstChild("checkpointNumber").Value > player.leaderstats.checkpoint.Value then
				player.leaderstats.checkpoint.Value = checkpoint:FindFirstChild("checkpointNumber").Value
			end
		end)
	end
end

startCheckpointListeners()

-- send user to last checkpoint when they join
Players.PlayerAdded:Connect(function(player)
	teleportToLastCheckpoint(player)
end)


local function startGame()
	local baseplate = game.Workspace.Baseplate
	baseplate:Destroy()
	
	local teleportPart = game.Workspace.TeleportPart
	teleportPart.CanCollide = false
	teleportPart.Transparency = 0.75
	teleportPart.Touched:Connect(function(partTouched)
		local partParent = partTouched.Parent
		local humanoid = partParent:FindFirstChild(("Humanoid"))
		local humanoidRootPart = partParent:FindFirstChild("HumanoidRootPart")
		local player = Players:GetPlayerFromCharacter(partParent)
		if player and humanoidRootPart and humanoid and humanoid.Health > 0 then
			teleportToLastCheckpoint(player)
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
		local moving = laser:FindFirstChild("moving").Value or false
		if moving then
			local endPosition = laser:FindFirstChild("endPosition").Value
			local moveTime = laser:FindFirstChild("movementTime").Value or 3
			local moveLaserTweenInfo = TweenInfo.new(moveTime, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true, 0)
			local moveLaserTween = TweenService:Create(laser, moveLaserTweenInfo, {Position = endPosition})
			moveLaserTween:Play()
		end	
	end
end
startLasers()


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


local teleportToLastCheckpointEvent = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")
teleportToLastCheckpointEvent.OnServerEvent:Connect(function(player)
	teleportToLastCheckpoint(player)
end)



-- dissapearing platforms
local function startDisappearingPlatforms()
	local platforms = game.Workspace.Platforms:GetChildren()
	for _, platform in pairs(platforms) do
		local dissapearing = platform:FindFirstChild("disappearing")
		if dissapearing.Value then
			-- stops it from running multiple times at once
			local debounce = false
			platform.Touched:Connect(function(partTouched)
				if debounce then return end
				debounce = true
				local partParent = partTouched.Parent
				local humanoid = partParent:FindFirstChild("Humanoid")
				local disapearingTime = platform:FindFirstChild("disappearingTime").Value or 2
				if humanoid and humanoid.Health > 0 then
					local tweenInfo = TweenInfo.new(disapearingTime, Enum.EasingStyle.Linear)
					local disappeared = {Transparency = 1}
					local disappearTween = TweenService:Create(platform, tweenInfo, disappeared)
					local function disappear()
						print("disappearing")
						disappearTween:Play()
						disappearTween.Completed:Wait()
						platform.CanCollide = false
						print("disappeared")
					end
					local disappearingDelay = platform:FindFirstChild("disappearingDelay").Value or 3
					local function reappear()
						platform.CanCollide = true
						platform.Transparency = 0
						print("reappeared")
						debounce = false
					end
					disappear()
					task.delay(disappearingDelay, reappear)
				end
			end)
		end

	end
end
startDisappearingPlatforms()