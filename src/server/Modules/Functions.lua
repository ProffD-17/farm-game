local Players = game:GetService("Players")
-- TODO: this file needs a better name ---------------------------------------------------------
local Functions = {}

local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local DatastoreFunctions = require(Modules.datastoreFunctions)
local Info = require(Modules.Info)

-- check if a value is in a table
function Functions.isInTable(table, value)
	for _, item in ipairs(table) do
		if item == value then
			return true
		end
	end
	return false
end





-- teleport player to the start of their plot(middle of farm)
function Functions.teleportToStart(player)
    local plotFolder = Info.plotFolderFromPlayer(player)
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
	local plotFolder = Info.plotFolderFromPlayer(player)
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
	-- teleport to start first so players checkpoint isnt reset before they are teleported
	Functions.teleportToStart(player)
	-- delay because player is touching after/while being teleported and it is setting it after it is reset
	task.wait(1)
	-- reset checkpoint to start
	DatastoreFunctions.updateCheckpoint(player, 0)
end


-- check if Hit belongs to an alive player and if so return the player
function Functions.CheckForAlivePlayer(Hit)
	local Character = Hit.Parent
	local Player = Players:GetPlayerFromCharacter(Character)
	if not Player then return end
	local Humanoid = Character:FindFirstChild("Humanoid")
	if not Humanoid then return end
	if not (Humanoid.Health > 0) then return end
	return Player
end


-- change a models baseparts transparency
function Functions.SetModelTransparency(Model, Transparency)
	local ModelParts = Model:GetDescendants()
	for _, ModelPart in ModelParts do
		if ModelPart:IsA("BasePart") then
			ModelPart.Transparency = Transparency
		end
	end
end


-- set the CanColide status of a model
function Functions.SetCanCollideForModel(Model, CanCollide)
	local ModelParts = Model:GetDescendants()
	for _, ModelPart in ModelParts do
		if ModelPart:IsA("BasePart") then
			ModelPart.CanCollide = CanCollide
		end
	end
end


-- take all the things in a table(e.g. {Seeds = 1, Rebirths = 2}) from a player
function Functions.TakeFromPlayer(Player, CostTable)
	for Item, Amount in CostTable do
		if Item == "Plants" or Item == "Juice" or Item == "Seeds" then
			-- in leaderstats
			Player.leaderstats:FindFirstChild(Item).Value -= Amount
		else
			-- in stats
			Player.Stats:FindFirstChild(Item).Value -= Amount
		end
	end
end


-- reset all of a players progress
function Functions.ResetAllProgress(Player)
	local leaderstats = Player.leaderstats
	for _, Counter in leaderstats:GetChildren() do
		Counter.Value = 0
	end
	local Stats = Player.Stats
	for _, Counter in Stats:GetChildren() do
		Counter.Value = 0
	end
end


return Functions