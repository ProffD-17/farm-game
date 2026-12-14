local StageFunctions = require(script.Parent.StageFunctions)
-- TODO: this file needs a better name ---------------------------------------------------------
local Functions = {}

local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local PlotManagementFunctions = require(Modules.plotManagementFunctions)
local DatastoreFunctions = require(Modules.datastoreFunctions)

local Players = game:GetService("Players")

-- check if a value is in a table
function Functions.isInTable(table, value)
	for _, item in ipairs(table) do
		if item == value then
			return true
		end
	end
	return false
end


-- get plot folder from player
function Functions.plotFolderFromPlayer(player)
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
function  Functions.PlayerFromPlot(Plot)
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


-- get the last checkpoint in the plot
function Functions.findLastCheckpoint(plot)
    local lastStageNumber = StageFunctions.activeStageCount(plot)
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


-- teleport player to the start of their plot(middle of farm)
function Functions.teleportToStart(player)
    local plotFolder = Functions.plotFolderFromPlayer(player)
    -- put player on plots start
    local plotFarm = plotFolder:FindFirstChild("farm")
    local farmDirt = plotFarm:FindFirstChild("Dirt")
    local spawnOffset = Vector3.new(0, 10, 0)
    local plotStartPosition = farmDirt.CFrame + spawnOffset
    local character = player.Character or player.CharacterAdded:Wait()
    character:PivotTo(plotStartPosition)
end


-- teleport player to thier last saved checkpoint
function Functions.teleportToLastCheckpoint(player)
	-- wait for player to load
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	-- get players checkpoint number
	local leaderstats = player:WaitForChild("leaderstats")
	local checkpointNumberCounter = leaderstats:WaitForChild("Checkpoint")
	local checkpointNumber = checkpointNumberCounter and checkpointNumberCounter.Value or 0
	-- teleport to start if player has no checkpoint
	if checkpointNumber == 0 then
		Functions.teleportToStart(player)
		return
	end
	-- find checkpoint in stage with matching checkpoint number and teleport player to it
	local stageName = "Stage" .. checkpointNumber
	-- get plot folder
	local plotFolder = Functions.plotFolderFromPlayer(player)
	-- find stage
	local stageFolder = plotFolder:FindFirstChild("Stages")
	local stage = stageFolder:FindFirstChild(stageName)
	-- dont let player teleport to stage that is not spawned in
	if not stage then
		warn("Tried to teleport to stage that is not spawned")
		Functions.teleportToStart(player)
		return
	end
	-- find checkpoint
	local stageModel = stage.StageModel
	local checkpoint = stageModel.checkpoint
	-- teleport player to checkpoint
	local checkPointCFrame = checkpoint.CFrame
	local heightOffset = Vector3.new(0, 10, 0)
	humanoidRootPart.CFrame = checkPointCFrame + heightOffset
end


-- reset players progress in the obby by reseting thier checkpoint and moving them back to the start
function Functions.resetProgress(player)
	print("reseting progress")
	-- teleport to start first so players checkpoint isnt reset before they are teleported
	Functions.teleportToStart(player)
	print("teleport should be finished")
	-- delay because player is touching after/while being teleported and it is setting it after it is reset
	task.wait(1)
	-- reset checkpoint to start
	DatastoreFunctions.updateCheckpoint(player, 0)
	print("players checkpoint: ", player.leaderstats.Checkpoint.Value)
end


return Functions