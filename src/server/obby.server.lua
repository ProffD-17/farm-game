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






-- start the touch listener on the teleport part(part at the bottom that teleports you back to the start when you fall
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


local teleportToLastCheckpointEvent = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")
teleportToLastCheckpointEvent.OnServerEvent:Connect(function(player)
	Functions.teleportToLastCheckpoint(player)
end)


local function startGame()
	-- delete baseplate
	local baseplate = game.Workspace.Baseplate
	baseplate:Destroy()
	-- maybe move this to StageModel so it spawns in as needed if I have time
	activateTeleportPart()
end
startGame()



Players.PlayerAdded:Connect(function(player)
	print("Player joined: ", player)
	-- give player a plot when they join
	local plotFolder = PlotManagementFunctions.givePlot(player)
	PlotManagementFunctions.loadStage(plotFolder, 1)
	PlotManagementFunctions.loadStage(plotFolder, 2)
	PlotManagementFunctions.loadStage(plotFolder, 3)
	PlotManagementFunctions.loadStage(plotFolder, 4)

	-- send user to last checkpoint when they join
	-- Functions.teleportToLastCheckpoint(player)
	
end)