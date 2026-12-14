-- get game services
local Players = game:GetService("Players")

-- get external functions from a module script
local Functions = require(game.ServerScriptService.Server.Modules.Functions)
local PlotManagementFunctions = require(game.ServerScriptService.Server.Modules.plotManagementFunctions)
local FarmingFunctions = require(game.ServerScriptService.Server.Modules.farmingFunctions)
local JuicerFunctions = require(game.ServerScriptService.Server.Modules.JuicerFunctions)
local StageUnlockFunctions = require(game:GetService("ServerScriptService").Server.Modules.StageUnlockFunctions)
local StageUnlockFunctions = require(game.ServerScriptService.Server.Modules.StageUnlockFunctions)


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
	-- LOAD PLOT
	-- give player a plot when they join
	local plotFolder = PlotManagementFunctions.givePlot(player)
	-- load all stages for now
	PlotManagementFunctions.loadStage(plotFolder, 1)
	PlotManagementFunctions.loadStage(plotFolder, 2)
	PlotManagementFunctions.loadStage(plotFolder, 3)
	PlotManagementFunctions.loadStage(plotFolder, 4)
	-- send user to last checkpoint when they join
	Functions.teleportToLastCheckpoint(player)

	-- START FARMING LOGIC
	-- spawn seed
	PlotManagementFunctions.spawnSeed(plotFolder)
	FarmingFunctions.startSeed(plotFolder)
	-- start planting/harvesting logic
	FarmingFunctions.startPlantPrompt(plotFolder)

	-- start juicer
	JuicerFunctions.startJuicer(plotFolder)

	-- testing parts
	FarmingFunctions.startGiveSeedPart(plotFolder)
	FarmingFunctions.startGivePlantsPart(plotFolder)

	-- stage unlock
	StageUnlockFunctions.StartStageUnlockListener(plotFolder)
end)