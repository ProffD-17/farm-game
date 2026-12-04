local Players = game:GetService("Players")
local Functions = {}

local CheckpointDatastoreFunctions = require(game.ServerScriptService.Server.Modules.checkpointDatastoreFunctions)

function Functions.teleportToLastCheckpoint(player)
	-- get players checkpoint number
	local character = player.Character or player.CharacterAdded:Wait()
	if not character then return end
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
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

-- reset players progress in the obby by reseting thier checkpoint and moving them back to the start
function Functions.resetProgress(player)
	-- reset checkpoint to start
	CheckpointDatastoreFunctions.updateCheckpoint(player, 0)
	print("players checkpoint: ", player.leaderstats.checkpoint.Value)
	-- teleport to start
	Functions.teleportToLastCheckpoint(player)
end

return Functions