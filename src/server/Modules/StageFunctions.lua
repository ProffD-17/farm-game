-- functions for the starting and spawning of stages

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local ServerScriptService = game:GetService("ServerScriptService")
local SeedFunctions = require(script.Parent.SeedFunctions)
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)

local StageFunctions = {}

-- make lasers deadly on touch and start moving lasers going back and forward
function StageFunctions.startLasers(plotFolder, stageNumber)
	-- find lasers in specified stage
	local stagesFolder = plotFolder:FindFirstChild("Stages")
	local stages = stagesFolder:GetChildren()
	for _, stage in pairs(stages) do
		local stageName = "Stage" .. stageNumber
		if stage.Name == stageName then
			local stageModel = stage.StageModel
			local lasersFolder = stageModel:FindFirstChild("Lasers")
            -- only run if stage has lasers
            if not lasersFolder then return end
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
					local moveDirection = laser:FindFirstChild("moveDirection").Value
                    local moveDistance = laser:FindFirstChild("moveDistance").Value
					local moveTime = laser:FindFirstChild("movementTime").Value
					local moveLaserTweenInfo = TweenInfo.new(moveTime, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true, 0)
                    local laserPosition = laser.Position
                    local endPosition
                    if moveDirection == "Z" then
                        endPosition = Vector3.new(0, 0, moveDistance) + laserPosition
                    elseif moveDirection == "X" then
                        endPosition = Vector3.new(moveDistance, 0, 0) + laserPosition
                    else
                        -- assume Y
                        endPosition = Vector3.new(0, moveDistance, 0) + laserPosition
                    end
					local moveLaserTween = TweenService:Create(laser, moveLaserTweenInfo, {Position = endPosition})
					moveLaserTween:Play()
				end
			end
		end
	end
end


-- dissapearing platforms
local function startDisappearingPlatforms(platforms)
    for _, platform in pairs(platforms) do
        local dissapearing = platform:FindFirstChild("disappearing")
        if dissapearing.Value then
            -- stops it from running multiple times at once
            local debounce = false
            -- disappear on touch
            platform.Touched:Connect(function(partTouched)
                if debounce then return end
                debounce = true
                local partParent = partTouched.Parent
                local humanoid = partParent:FindFirstChild("Humanoid")
                local disapearingTime = platform:FindFirstChild("disappearingTime").Value
                if humanoid and humanoid.Health > 0 then
                    -- make the platform fade away then disappear
                    local tweenInfo = TweenInfo.new(disapearingTime, Enum.EasingStyle.Linear)
                    local disappeared = {Transparency = 1}
                    local disappearTween = TweenService:Create(platform, tweenInfo, disappeared)
                    local function disappear()
                        disappearTween:Play()
                        disappearTween.Completed:Wait()
                        platform.CanCollide = false
                    end
                    -- make the platform reappear
                    local function reappear()
                        platform.CanCollide = true
                        platform.Transparency = 0
                        debounce = false
                    end
                    disappear()
                    -- reappear after a delay
                    local disappearingDelay = platform:FindFirstChild("disappearingDelay").Value
                    task.delay(disappearingDelay, reappear)
                end
                debounce = false
            end)
        end
    end
end


local function movePlatform(platform, endPosition, movementTime)
	local tweenInfo = TweenInfo.new(movementTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local tweenMove = TweenService:Create(platform, tweenInfo, {Position = endPosition})
	tweenMove:Play()
end


local function startMovingPlatforms(platforms)
    for _, platform in pairs(platforms) do
        local moving = platform:FindFirstChild("moving")
		if moving.Value then
			local startPosition = platform.Position
			local moveSize = Vector3.new(0, 10, 0)
			local endPosition = startPosition + moveSize
			local movementTime = platform:FindFirstChild("movementTime").Value
			task.spawn(function()
				movePlatform(platform, endPosition, movementTime)
			end)
		end
    end
end


function StageFunctions.startPlatforms(plotFolder, stageNumber)
    -- find platforms in specified stage
	local stagesFolder = plotFolder:FindFirstChild("Stages")
	local stages = stagesFolder:GetChildren()
	for _, stage in pairs(stages) do
		local stageName = "Stage" .. stageNumber
		if stage.Name == stageName then
			local stageModel = stage.StageModel
			local platformsFolder = stageModel:FindFirstChild("Platforms")
            local platforms = platformsFolder:GetChildren()
            startDisappearingPlatforms(platforms)
            startMovingPlatforms(platforms)
		end
	end
end


-- update players checkpoint value when they touch a checkpoint
function StageFunctions.startCheckpointListener(plotFolder, stageNumber)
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
				if player and humanoidRootPart and humanoid and humanoid.Health > 0 and stageNumber > player.leaderstats.Checkpoint.Value then
					-- update players checkpoint counter
					player.leaderstats.Checkpoint.Value = stageNumber
				end
			end)
            break
		end
	end
end


function StageFunctions.loadStage(plot, stageNumber)
    -- check stage is valid
    if stageNumber > Info.StagesAvailable() then return end

    -- find stage in server storage
    local stageFolderName = "Stage" .. stageNumber
    local stage = ServerStorage.PlotStorage.Stages:FindFirstChild(stageFolderName)

    -- clone folder into plot in workspace
    local cloneStage = stage:Clone()
    cloneStage.Parent = plot:FindFirstChild("Stages")
    local cloneStageModel = cloneStage.StageModel

    -- move stage to after last one or after farm if it is the first one
    local stagePostion
    -- technically pivot should be changed if the stage contains a laser or anything else that adds height but since it is only 0.5 studs for lasers it is not important right now
    if stageNumber == 1 then
        -- get position of stages farm
        local plotID = plot:GetAttribute("plotID")
        local plotInfo = Info.activePlots[plotID]
        local plotFarmPosition = plotInfo.farmPosition
        -- offset is different for first stage
        local stageOffset = Vector3.new(-70, 0, 0)
        stagePostion = plotFarmPosition + stageOffset
        cloneStageModel:PivotTo(stagePostion)
    else
        local stageOffset = Vector3.new(-80, 0, 0)
        local lastStagePosition = plot.LastStagePosition.Value
        stagePostion = lastStagePosition + stageOffset
        cloneStageModel:PivotTo(stagePostion)
    end
    -- store last stage position so next stage knows where to offset from
    if not plot:FindFirstChild("LastStagePosition") then
        -- make last stage position value in plot
        local LastStagePosition = Instance.new("CFrameValue", plot)
        LastStagePosition.Name = "LastStagePosition"
    end
    plot.LastStagePosition.Value = stagePostion

    -- start stage parts
    StageFunctions.startLasers(plot, stageNumber)
    StageFunctions.startPlatforms(plot, stageNumber)
    StageFunctions.startCheckpointListener(plot, stageNumber)

    -- start seed
    SeedFunctions.removeAllSeeds(plot)
    SeedFunctions.spawnSeed(plot)
    SeedFunctions.startSeed(plot)
end







return StageFunctions