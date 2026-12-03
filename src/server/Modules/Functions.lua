local Functions = {}

function Functions.teleportToLastCheckpoint(player)
	-- get players checkpoint number
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	local leaderstats = player:WaitForChild("leaderstats")
	-- set to spawn if no checkpoint number is found
	local checkpoint = leaderstats:WaitForChild("checkpoint")
	local checkpointNumber = checkpoint and checkpoint.Value or 0
	-- find checkpoint with matching checkpoint number and teleport player to it
	local checkpointsFolder = game.Workspace:WaitForChild("Checkpoints")
    print("players checkpoint: " .. checkpointNumber)
	for _, checkpoint in ipairs(checkpointsFolder:GetChildren()) do
		-- make sure all childern are loaded
		checkpointsFolder:WaitForChild(checkpoint.Name)
		if checkpoint:WaitForChild("checkpointNumber").Value == checkpointNumber then
			local checkPointCFrame = checkpoint.CFrame
			local heightOffset = Vector3.new(0, 10, 0)
			humanoidRootPart.CFrame = checkPointCFrame + heightOffset
			return
		end
		print("checkpoint number" .. checkpoint:FindFirstChild("checkpointNumber").Value)
		print("no match")
	end
	print("no matching checkpoints")
	local checkPointCFrame = game.Workspace.SpawnLocation.CFrame
	local heightOffset = Vector3.new(0, 10, 0)
	humanoidRootPart.CFrame = checkPointCFrame + heightOffset
end

return Functions