local Players = game:GetService("Players")
local Functions = {}

function Functions.teleportToLastCheckpoint(player)
	-- get players checkpoint number
	local character = player.Character or player.CharacterAdded:Wait()
	if not character then
		print("no character")
	end
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	local leaderstats = player:WaitForChild("leaderstats")
	-- set to spawn if no checkpoint number is found
	local checkpointNumberCounter = leaderstats:WaitForChild("checkpoint")
	local checkpointNumber = checkpointNumberCounter and checkpointNumberCounter.Value or 0
	-- find checkpoint with matching checkpoint number and teleport player to it
	local checkpointsFolder = game.Workspace:WaitForChild("Checkpoints")
	print("Player checkpoint:", checkpointNumber)
	print("Number of checkpoints:", #checkpointsFolder:GetChildren())
	for _, checkpoint in pairs(checkpointsFolder:GetChildren()) do
		print("checking:", checkpoint.Name)
		print("checkpoint number:", checkpoint.checkpointNumber.Value)
		-- make sure all childern are loaded
		checkpointsFolder:WaitForChild(checkpoint.Name)
		if checkpoint:WaitForChild("checkpointNumber").Value == checkpointNumber then
			local checkPointCFrame = checkpoint.CFrame
			local heightOffset = Vector3.new(0, 10, 0)
			humanoidRootPart.CFrame = checkPointCFrame + heightOffset
			print("checkpoint match: ", checkpoint:FindFirstChild("checkpointNumber").Value)
			return
		end
		print("no match for: ", checkpoint:WaitForChild("checkpointNumber").Value)
	end
	print("no matching checkpoints")
	local checkPointCFrame = game.Workspace.SpawnLocation.CFrame
	local heightOffset = Vector3.new(0, 10, 0)
	humanoidRootPart.CFrame = checkPointCFrame + heightOffset
end

-- reset players progress in the obby by reseting thier checkpoint and moving them back to the start
function Functions.resetProgress(player)
	-- reset checkpoint
	
	-- teleport to start
	
end

return Functions