-- get game services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

-- get external functions from a module script
local Functions = require(game.ServerScriptService.Server.Modules.Functions)
local PlotManagementFunctions = require(game.ServerScriptService.Server.Modules.plotManagementFunctions)


--[[
-- let me tp to end for testing
local tpToEndPart = game.Workspace:FindFirstChild("tpToEnd")
local running = false
tpToEndPart.Touched:Connect(function(hit)
	if running then return end
	running = true
	-- CHANGE IF LAST CHECKPOINT CHANGES
	local lastCheckpoint = 4

	local humanoid = hit.Parent:FindFirstChild("Humanoid")
	if humanoid and humanoid.Health > 0 then
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		DatastoreFunctions.updateCheckpoint(player, lastCheckpoint)
		Functions.teleportToLastCheckpoint(player)
	end
	running = false
end)
]]


-- update players checkpoint value when they touch a checkpoint
local function startCheckpointListenerForStage(plotFolder, stageNumber)
	-- find checkpoint in specified stage
	local stagesFolder = plotFolder:FindFirstChild("Stages")
	local stages = stagesFolder:GetChildren()
	for _, stage in pairs(stages) do
		local stageName = "Stage" .. stageNumber
		if stage.Name == stageName then
			local stageModel = stage.StageModel
			local checkpoint = stageModel:FindFirstChild("checkpoint")
			-- add event listener to checkpoint
			checkpoint.Touched:Connect(function(partTouched)
				-- check it is an alive player that touched
				local partParent = partTouched.Parent
				local humanoid = partParent:FindFirstChild("Humanoid")
				local humanoidRootPart = partParent:FindFirstChild("HumanoidRootPart")
				local player = Players:GetPlayerFromCharacter(partParent)
				if player and humanoidRootPart and humanoid and humanoid.Health > 0 and checkpoint:FindFirstChild("checkpointNumber").Value > player.leaderstats.checkpoint.Value then
					-- update players checkpoint counter
					player.leaderstats.checkpoint.Value = stageNumber
				end
			end)
			return
		end
	end
end



-- start the touch listener on the teleport part(part at the bottom that teleports you back to the start when you fall)
local function activateTeleportPart()
	local teleportPart = game.Workspace.TeleportPart
		teleportPart.CanCollide = false
		teleportPart.Transparency = 0.75
		teleportPart.Touched:Connect(function(partTouched)
			local partParent = partTouched.Parent
			local humanoid = partParent:FindFirstChild(("Humanoid"))
			local humanoidRootPart = partParent:FindFirstChild("HumanoidRootPart")
			local player = Players:GetPlayerFromCharacter(partParent)
			if player and humanoidRootPart and humanoid and humanoid.Health > 0 then
				Functions.teleportToLastCheckpoint(player)
			end
		end)
end




local function startLasers(plotFolder, stageNumber)
	-- find lasers in specified stage
	local stagesFolder = plotFolder:FindFirstChild("Stages")
	local stages = stagesFolder:GetChildren()
	for _, stage in pairs(stages) do
		local stageName = "Stage" .. stageNumber
		if stage.Name == stageName then
			local stageModel = stage.StageModel
			local lasersFolder = stageModel:FindFirstChild("Lasers")
			local lasers = lasersFolder:GetChildren()
			for _, laser in pairs(lasers) do
				-- make lasers deadly on touch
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
	end
end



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



local teleportToLastCheckpointEvent = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")
teleportToLastCheckpointEvent.OnServerEvent:Connect(function(player)
	Functions.teleportToLastCheckpoint(player)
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
				debounce = false
			end)
		end
	end
end

local function loadStage(plotFolder, stage)
	startCheckpointListenerForStage(plotFolder, stage)
end


local function startGame(plot)
	PlotManagementFunctions.loadStage(plot, 1)
	-- delete baseplate
	local baseplate = game.Workspace.Baseplate
	baseplate:Destroy()
	--[[
	activateTeleportPart()
	startDisappearingPlatforms()
	startMovingPlatforms()
	startLasers()
	]]
end



Players.PlayerAdded:Connect(function(player)
	-- give player a plot when they join
	local plotFolder = PlotManagementFunctions.givePlot(player)
	startGame(plotFolder)
	PlotManagementFunctions.loadStage(plotFolder, 2)
	PlotManagementFunctions.loadStage(plotFolder, 3)

	-- send user to last checkpoint when they join
	-- Functions.teleportToLastCheckpoint(player)
	
end)