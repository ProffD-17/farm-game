-- get game services
local Players = game:GetService("Players")

-- get external functions from a module script
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local PlotManagementFunctions = require(Modules.plotManagementFunctions)
local Functions = require(Modules.Functions)
local FarmingFunctions = require(Modules.farmingFunctions)
local JuicerFunctions = require(Modules.JuicerFunctions)
local StageUnlockFunctions = require(Modules.StageUnlockFunctions)
local SeedFunctions = require(Modules.SeedFunctions)
local DatastoreFunctions = require(Modules.datastoreFunctions)
local RocketFunctions = require(Modules.Rocket)
local RebirthFunctions = require(Modules.Rebirth)

local Info = require(Modules.Info)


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


local function StartPlot(Player)
	-- LOAD PLOT
	-- give player a plot when they join
	local Plot = PlotManagementFunctions.givePlot(Player)
	-- load all the stages the player has unlocked
	StageUnlockFunctions.LoadUnlockedStages(Plot)
	-- send user to last checkpoint when they join
	Functions.teleportToLastCheckpoint(Player)

	-- START FARMING LOGIC
	-- spawn seed
	SeedFunctions.spawnSeed(Plot)
	SeedFunctions.startSeed(Plot)
	-- start planting/harvesting logic
	FarmingFunctions.startPlantPrompt(Plot)
	FarmingFunctions.startHarvestPrompt(Plot)
	FarmingFunctions.ActivatePlantPrompt(Plot)

	-- start juicer
	JuicerFunctions.startJuicer(Plot)

	-- testing parts
	FarmingFunctions.startGiveSeedPart(Plot)
	FarmingFunctions.startGivePlantsPart(Plot)

	-- stage unlock
	StageUnlockFunctions.StartStageUnlockListener(Plot)

	-- Fuel rocket logic
	RocketFunctions.StartRocketLogic(Plot)

	-- rebirth screen
	RebirthFunctions.UpdateRebirthScreen(Plot)

	-- testing
	local Juicer = Info.juicerFromPlot(Plot)
	Functions.SetModelTransparency(Juicer, 1)
end


Players.PlayerAdded:Connect(function(Player)
	-- give players leaderstats on join
	DatastoreFunctions.giveLeaderstats(Player)
	-- give player a plot
	StartPlot(Player)
end)