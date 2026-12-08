local Players = game:GetService("Players")
local Functions = {}

local DatastoreFunctions = require(game.ServerScriptService.Server.Modules.datastoreFunctions)
local PlotManagementFunctions = require(game.ServerScriptService.Server.Modules.plotManagementFunctions)

-- teleport player to thier last saved checkpoint
function Functions.teleportToLastCheckpoint(player)
	-- get plot number
	local activePlots = PlotManagementFunctions.activePlots
	
	-- wait for player to load
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	-- get players checkpoint number
	local leaderstats = player:WaitForChild("leaderstats")
	-- set to spawn if no checkpoint number is found
	local checkpointNumberCounter = leaderstats:WaitForChild("checkpoint")
	local checkpointNumber = checkpointNumberCounter and checkpointNumberCounter.Value or 0
	-- find checkpoint with matching checkpoint number and teleport player to it
	local checkpointsFolder = game.Workspace:WaitForChild("Checkpoints")
	for _, checkpoint in pairs(checkpointsFolder:GetChildren()) do
		-- make sure all childern are loaded
		checkpointsFolder:WaitForChild(checkpoint.Name)
		if checkpoint:WaitForChild("checkpointNumber").Value == checkpointNumber then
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


-- NOT UPDATED
-- reset players position to the set start
local workspace = game:WaitForChild("Workspace")
local start = workspace:WaitForChild("SpawnLocation")
local startCFrame = start.CFrame
function Functions.teleportToStart(player)
	print("teleport started")
	local character = player.Character
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local heightOffset = Vector3.new(0, 10, 0)
	humanoidRootPart.CFrame = startCFrame + heightOffset
	print("teleport finished")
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
	print("players checkpoint: ", player.leaderstats.checkpoint.Value)
end

return Functions