local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
-- functions for managing plots

local PlotManagementFunctions = {}

-- store plot info
PlotManagementFunctions.activePlots = {}

-- keep track of where last farm was spawned
local lastFarmPosition

-- make a new plot
function PlotManagementFunctions.newPlot()
    -- find a available plot id by ruling out all in use ones
    -- dummy table of all possible plots
    local availablePlots = {}
    for i = 1, Players.MaxPlayers do
        -- make new plot
        availablePlots["plot" .. i] = {plotID = i}
    end
    for _, plot in PlotManagementFunctions.activePlots do
        if availablePlots["plot" .. plot.plotID] ~= nil then
            local notAvailablePlotID = plot.plotID
            availablePlots["plot" .. notAvailablePlotID] = nil
        end
    end
    -- get amount of available plots
    local availablePlotsLength = 0
    for key, value in pairs(availablePlots) do
        availablePlotsLength += 1
    end
    if availablePlotsLength > 0 then
        -- create new plot instance
        -- get first available plot
        local _plotName, plotInfo = next(availablePlots)
        local plotID = plotInfo["plotID"]
        local plotsFolder = game.Workspace:WaitForChild("Plots")
        local newPlot = Instance.new("Folder")
        newPlot.Name = "Plot" .. plotID
        newPlot:SetAttribute("plotID", plotID)
        newPlot.Parent = plotsFolder
        -- add the plot to active plots
        PlotManagementFunctions.activePlots[plotID] = {plotID = plotID, plotFolder = newPlot}
        -- add farm model
        local farmModel = ServerStorage.PlotStorage.farm
        local newFarm = farmModel:Clone()
        newFarm.Parent = newPlot
        -- spawn new farm 50 somethings away from the last one
        local newFarmPosition
        if not lastFarmPosition then
            -- make first farm spawn in the middle of the world
            newFarmPosition = CFrame.new(0, 2, 0)
        else
            -- set next to last one plus offset
            newFarmPosition = lastFarmPosition + Vector3.new(0, 0, 75)
        end
        lastFarmPosition = newFarmPosition

        newFarm:PivotTo(newFarmPosition)

        -- add the farm position to the plot info
        plotInfo = PlotManagementFunctions.activePlots[plotID]
        plotInfo["farmPosition"] = newFarmPosition

        -- make stages folder
        local stagesFolder = Instance.new("Folder")
        stagesFolder.Name = "Stages"
        stagesFolder.Parent = newPlot

        -- put plantpot in farm
        local plantpot = game.ServerStorage.PlantStorage.plantpot
        local newPlantpot = plantpot:Clone()
        newPlantpot.Parent = newPlot
        newPlantpot.Name = "plantpot"
        local plantpotPositionOffset = Vector3.new(0, 0.5, 10)
        newPlantpot:PivotTo(newFarmPosition + plantpotPositionOffset)

        -- put juicer in farm
        -- clone juicer
        local juicerModel = game.ServerStorage.PlotStorage.juicer
        local newJuicer = juicerModel:Clone()
        newJuicer.Name = "juicer"
        -- position juicer in plot
        newJuicer.Parent = newPlot
        local juicerHeight = newJuicer:GetExtentsSize().Y
        local farmDirt = newFarm.Dirt
        local farmDirtPosition = farmDirt.CFrame
        local farmDirtHeight = farmDirt.Size.Y
        local juicerPositionOffset = Vector3.new(10, (juicerHeight / 2) + (farmDirtHeight / 2), 0)
        newJuicer:PivotTo(farmDirtPosition + juicerPositionOffset)

        return newPlot
    end
    return
end


-- get plot folder from player
function PlotManagementFunctions.plotFolderFromPlayer(player): nil
    local activePlots = PlotManagementFunctions.activePlots
	local plotFolder
	for plotID, plotInfo in activePlots do
		local plotOwner = plotInfo.player
		if plotOwner == player then
			plotFolder = plotInfo.plotFolder
			break
		end
	end
    return plotFolder
end


-- get player from plot folder
function  PlotManagementFunctions.PlayerFromPlot(Plot)
    local PlayerId = Plot:GetAttribute("PlayerId")
    if not PlayerId then
        warn("This plot: " .. Plot.Name .. " has no 'PlayerId' attribute")
        return
    end
    local Player = Players:GetPlayerByUserId(PlayerId)
    if not Player then
        warn("This plot: " .. Plot.Name " has a 'PlayerId' attribute that isnt linked to a player")
        return
    end
    return Player
end


-- make a new plot and give it to the player
function PlotManagementFunctions.givePlot(player)
    local plotFolder = PlotManagementFunctions.newPlot()
    -- give the plot folder the attribute of the player
    plotFolder:SetAttribute("player", player)
    plotFolder:SetAttribute("PlayerId", player.UserId)
    local plotID = plotFolder:GetAttribute("plotID")
    local plotInfo = PlotManagementFunctions.activePlots[plotID]
    plotInfo["player"] = player
    return plotFolder
end


-- make lasers deadly on touch and start moving lasers going back and forward
local function startLasers(plotFolder, stageNumber)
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


local function startPlatforms(plotFolder, stageNumber)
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
local function startCheckpointListener(plotFolder, stageNumber)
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


-- store position of last spawned stage
local lastStagePosition

function PlotManagementFunctions.loadStage(plot, stageNumber)
    local stageFolderName = "Stage" .. stageNumber
    -- find stage in server storage
    local stage = ServerStorage.PlotStorage.Stages:FindFirstChild(stageFolderName)
    -- clone folder into plot in workspace
    local cloneStage = stage:Clone()
    cloneStage.Parent = plot:FindFirstChild("Stages")
    local cloneStageModel = cloneStage.StageModel
    local stagePostion
    -- technically pivot should be changed if the stage contains a laser or anything else that adds height but since it is only 0.5 studs for lasers it is not important right now
    if stageNumber == 1 then
        -- get position of stages farm
        local plotID = plot:GetAttribute("plotID")
        local plotInfo = PlotManagementFunctions.activePlots[plotID]
        local plotFarmPosition = plotInfo.farmPosition
        -- offset is different for first stage
        local stageOffset = Vector3.new(-70, 0, 0)
        stagePostion = plotFarmPosition + stageOffset
        cloneStageModel:PivotTo(stagePostion)
    else
        local stageOffset = Vector3.new(-80, 0, 0)
        stagePostion = lastStagePosition + stageOffset
        cloneStageModel:PivotTo(stagePostion)
    end
    -- store last stage position so next stage knows where to offset from
    lastStagePosition = stagePostion
    -- start stage things
    startLasers(plot, stageNumber)
    startPlatforms(plot, stageNumber)
    startCheckpointListener(plot, stageNumber)
end


-- get the amount of stages in a plot that are spawned in
local function activeStageCount(plot)
    local stagesFolder = plot:FindFirstChild("Stages")
    if not stagesFolder then return end
    local stages = stagesFolder:GetChildren()
    if not stages then return end
    return #stages
end


-- get the last checkpoint in the plot
local function findLastCheckpoint(plot)
    local lastStageNumber = activeStageCount(plot)
    if not lastStageNumber then return 0 end
    local lastStageName = "Stage" .. lastStageNumber
    local stageFolder = plot:FindFirstChild("Stages")
    if not stageFolder then return end
    local lastStage = stageFolder:FindFirstChild(lastStageName)
    if not lastStage then return end
    local stageModel = lastStage:FindFirstChild("StageModel")
    if not stageModel then return end
    local checkpoint = stageModel:FindFirstChild("checkpoint")
    return checkpoint
end


-- remove all of the seeds from a plot recursivly
function PlotManagementFunctions.removeAllSeeds(plot)
    local seed = plot:FindFirstChild("plusSeed")
    if not seed then return end
    seed:Destroy()
    PlotManagementFunctions.removeAllSeeds(plot)
end



-- place a seed on the last checkpoint of the stage
function PlotManagementFunctions.spawnSeed(plot)
    -- calculate position of seed
    local lastCheckpoint = findLastCheckpoint(plot)
    if not lastCheckpoint then
        warn("No checkpoints")
        return
    end
    local lastCheckpointCFrame = lastCheckpoint.CFrame
    local heightOffset = Vector3.new(0, 3, 0)
    local seedCFrame = lastCheckpointCFrame + heightOffset
    -- make seed
    local seed = ServerStorage.PlotStorage.plusSeed
    local newSeed = seed:Clone()
    newSeed.Parent = plot
    newSeed.CFrame = seedCFrame
    newSeed.Name = "plusSeed"
end


return PlotManagementFunctions