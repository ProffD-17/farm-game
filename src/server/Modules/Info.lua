local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")


-- functions that return info instead of doing something
local Info = {}



-- PLOT MANAGEMENT

-- store plot info
Info.activePlots = {}


-- get the amount of stages in a plot that are spawned in
function Info.activeStageCount(plot)
    local stagesFolder = plot:FindFirstChild("Stages")
    if not stagesFolder then return end
    local stages = stagesFolder:GetChildren()
    if not stages then return end
    return #stages
end


-- get plot folder from player
function Info.plotFolderFromPlayer(player)
    local activePlots = Info.activePlots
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
function Info.PlayerFromPlot(Plot)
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


-- GET PLAYER VALUES
-- return the counter that keeps track of players plants
function Info.getPlayersPlantCounter(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local plantCounter = leaderstats:FindFirstChild("Plants")
    return plantCounter
end


-- get players most recent unlocked stage from stats or default of 1
function Info.GetPlayersUnlockedStage(Plot)
    -- TODO change this to use new function
    -- get player
    local UserId = Plot:GetAttribute("PlayerId")
    local Player = Players:GetPlayerByUserId(UserId)
    local Stats = Player:FindFirstChild("Stats")
    if not Stats then
        warn("No stats folder for " .. Player.Name)
        return
    end
    local UnlockedStageCounter = Stats:FindFirstChild("UnlockedStage")
    -- cant be 0
    if UnlockedStageCounter then
        if UnlockedStageCounter.Value == 0 then
            UnlockedStageCounter.Value = 1
        end
    end
    return UnlockedStageCounter and UnlockedStageCounter.Value or 1
end


-- get the counter value that keeps track of the players unlocked stage
function Info.GetPlayersUnlockedStageCounter(Plot)
    -- TODO change this to use new function
    -- get player
    local UserId = Plot:GetAttribute("PlayerId")
    local Player = Players:GetPlayerByUserId(UserId)
    local Stats = Player:FindFirstChild("Stats")
    if not Stats then
        warn("No stats folder for " .. Player.Name)
        return
    end
    local UnlockedStageCounter = Stats:FindFirstChild("UnlockedStage")
    return UnlockedStageCounter
end


-- get the counter that keeps track of juice in the rocket
function Info.GetJuiceInRocketCounter(Player)
    local Stats = Player.Stats
    local JuiceInRocketCounter = Stats.JuiceInRocket
    return JuiceInRocketCounter
end


-- get the counter that keeps track of a players juice
function Info.GetJuiceCounter(Player)
    local leaderstats = Player.leaderstats
    local JuiceCounter = leaderstats.Juice
    return JuiceCounter
end


-- return players counter that keeps track of rebirths
function Info.GetRebirthCounter(Player)
    local Stats = Player.Stats
    local RebirthCounter = Stats:FindFirstChild("Rebirths")
    if not RebirthCounter then
        warn("No stats folder for " .. Player.Name)
        return
    end
    return RebirthCounter
end


-- get players amount of rebirths
function Info.GetRebirths(Player)
    local RebirthCounter = Info.GetRebirthCounter(Player)
    return RebirthCounter.value
end


-- the rebirth to plant progression
-- making this static so progression isnt altered palyer to player or when the server restarts
Info.RebirthsToPlant = {
    "Sunflower",
    "Strawberry",
    "Carrot",
    "Cabbage"
}

-- get what plant player is on based or rebirths
function Info.GetPlayersPlant(Player)
    local Rebirths = Info.GetRebirths(Player)
    local NumberOfPlants = #Info.RebirthsToPlant
    local PlantIndex = Rebirths % NumberOfPlants
    if PlantIndex == 0 then PlantIndex = NumberOfPlants end -- lowkey forgot tables are 1 indexed
    return Info.RebirthsToPlant[PlantIndex]
end


-- get players plant multiplier
function Info.GetPlantMultiplier(Player)
    local Stats = Player.Stats
    local PlantMultiplierCounter = Stats.PlantMultiplier
    return PlantMultiplierCounter.Value or 1
end


-- get players plant multiplier counter
function Info.GetPlantMultiplierCounter(Player)
    local Stats = Player.Stats
    local PlantMultiplierCounter = Stats.PlantMultiplier
    return PlantMultiplierCounter
end






-- SERVER STORAGE
-- return how many stages there are in server storage
function Info.StagesAvailable()
    local StageFolder = ServerStorage.PlotStorage.Stages
    local Stages = StageFolder:GetChildren()
    local StageCount = #Stages
    return StageCount
end








-- GETING PARTS OF PLOT
-- get plots farm model
function Info.GetFarmModel(Plot)
    return Plot.farm
end


-- get the last checkpoint in the plot
function Info.findLastCheckpoint(plot)
    local lastStageNumber = Info.activeStageCount(plot)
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


-- get juicer from a plot
function Info.juicerFromPlot(plot)
    return plot.farm:FindFirstChild("juicer")
end


-- find the seed in a plot
function Info.SeedFromPlot(Plot)
    local Seed = Plot:FindFirstChild("plusSeed")
    return Seed
end


-- check if the plots got all the stages unlocked
function Info.StageUnlockMaxed(Plot)
    local StagesFolder = game.ServerStorage.PlotStorage.Stages
    local Stages = StagesFolder:GetChildren()
    local StageCount = #Stages
    local PlayersUnlockedStage = Info.GetPlayersUnlockedStage(Plot)
    if PlayersUnlockedStage >= StageCount then
        return true
    end
    return false
end


-- get a plots plantSeedPrompt
function Info.getPlantSeedPrompt(plot)
    local plantpot = plot.farm.plantpot
    local plantPrompt = plantpot.plantPotFront.plantSeedPrompt
    return plantPrompt
end


-- get a plots harvestPrompt
function Info.getHarvestPrompt(plot)
    local plantpot = plot.farm.plantpot
    local harvestPrompt = plantpot.plantPotFront.harvestPrompt
    return harvestPrompt
end
 

-- ROCKET PARTS
-- rocket model
function Info.GetRocket(Plot)
    local RocketModel = Plot.farm.RocketModel
    return RocketModel
end


-- fuel rocket prompt
function Info.GetFuelRocketPrompt(Plot)
    local Rocket = Info.GetRocket(Plot)
    local RocketBody = Rocket.RocketBody
    local FuelRocketPrompt = RocketBody.FuelRocketPrompt
    return FuelRocketPrompt
end


-- rocket fuel screen
function Info.GetRocketFuelScreen(Plot)
    local farm = Plot.farm
    local RocketFuelScreen = farm.FuelScreenModel
    -- return the fuel screen not the model
    return RocketFuelScreen.FuelScreen
end


-- launch rocket prompt
function Info.GetLaunchRocketPrompt(Plot)
    local Rocket = Info.GetRocket(Plot)
    local RocketBody = Rocket.RocketBody
    local LaunchRocketPrompt = RocketBody.LaunchRocketPrompt
    return LaunchRocketPrompt
end


-- respawn rocket prompt
function Info.GetRespawnRocketPromtp(Plot)
    local FuelScreen = Info.GetRocketFuelScreen(Plot)
    local RespawnRocketPrompt = FuelScreen.RespawnRocketPrompt
    return RespawnRocketPrompt
end


-- get hidden rocket
function Info.GetHiddenRocket(Plot)
    local Farm = Info.GetFarmModel(Plot)
    local HiddenRocket = Farm:FindFirstChild("HiddenRocket")
    return HiddenRocket
end


-- get fuel prompt in hidden rocket
function Info.GetHiddenRocketFuelPrompt(Plot)
    local HiddenRocket = Info.GetHiddenRocket(Plot)
    return HiddenRocket.RocketBody.FuelRocketPrompt
end


-- get fuel prompt in hidden rocket
function Info.GetHiddenRocketLaunchPrompt(Plot)
    local HiddenRocket = Info.GetHiddenRocket(Plot)
    return HiddenRocket.RocketBody.LaunchRocketPrompt
end


-- UPGRADES
-- get upgrade hut model
function Info.GetUpgradeHut(Plot)
    local Farm = Plot.farm
    local UpgradeHut = Farm.UpgradeHut
    return UpgradeHut
end


-- get the folder that contains the parts that contain prompts for upgrades
function Info.GetUpgradePartsFolder(Plot)
    local UpgradeHut = Info.GetUpgradeHut(Plot)
    local UpgradePartsFolder = UpgradeHut.UpgradeParts
    return UpgradePartsFolder
end




-- get the part that gives seeds when touched
function Info.GetGiveJuicePart(Plot)
    local Farm = Plot.farm
    return Farm:FindFirstChild("giveJuicePart")
end


-- get rebirth screen label
function Info.GetRebirthScreenLabel(Plot)
    local RebirthScreen = Plot.farm.RebirthInfoScreenModel.RebirthInfoScreen
    return RebirthScreen.SurfaceGui.TextLabel
end


-- ROCKET JUICE 

Info.ROCKET_FULL_JUICE = 5

-- return the percentage full that a players rocket is
function Info.CalculateRocketJuiceFullPercentage(Plot)
    -- get juice in rocket
    local Player = Info.PlayerFromPlot(Plot)
    local JuiceInRocket = Info.GetJuiceInRocketCounter(Player)
    JuiceInRocket = JuiceInRocket.Value
    -- calculate percentage
    local FullPercentage = JuiceInRocket / Info.ROCKET_FULL_JUICE * 100
    return FullPercentage
end


-- return whether the rocket is full of juice or not
function Info.RocketFull(Plot)
    -- get juice in rocket
    local Player = Info.PlayerFromPlot(Plot)
    local JuiceInRocketCounter = Info.GetJuiceInRocketCounter(Player)
    if not JuiceInRocketCounter then return false end
    local JuiceInRocket = JuiceInRocketCounter.Value
    -- compare it with full juice and return result
    return JuiceInRocket >= Info.ROCKET_FULL_JUICE
end

-- JUICE INFO

Info.JUICER_FULL_PLANTS = 10


-- calculate how full the juicer is and return a float of how full (0.5 would be half full)
function Info.calculateJuiceHeightMultiplier(plot)
    local juicer = Info.juicerFromPlot(plot)
    local plantsInJuicer = juicer:GetAttribute("plantsInJuicer")
    if not plantsInJuicer then return 0 end
    local juicerHeightMultiplier = plantsInJuicer / Info.JUICER_FULL_PLANTS
    if juicerHeightMultiplier > 1 then
        juicerHeightMultiplier = 1
    elseif juicerHeightMultiplier < 0 then
        juicerHeightMultiplier = 0
    end
    return juicerHeightMultiplier
end


-- REBIRTHS
-- calculate plant multipleir based on rebirths
function Info.CalcPlantMultiplier(Rebirths)
    return 1.2 ^ Rebirths
end


-- MULTIPLEIR BOOST
-- get the multiplier boost buy prompt
function Info.GetBuyMultiplierBoostPrompt(Plot)
    local UpgradePartsFolder = Info.GetUpgradePartsFolder(Plot)
    local MultiplierBoostPart = UpgradePartsFolder.MultiplierBoostPart
    local BuyMultiplierBoostPrompt = MultiplierBoostPart.MultiplierBoostPrompt
    return BuyMultiplierBoostPrompt
end


-- the cost of the multiplier boost upgrade as a table(items should be put as they are in leaderstats/stats)
Info.MultiplierBoostCost = {Rebirths = 3}


-- how long the boost lasts for in seconds
Info.MULTIPLIER_BOOST_DURATION = 60


-- the power of the multiplier
Info.MULTIPLIER_BOOST_STRENGTH = 2


-- return if the player has the multiplier boost active
function Info.MultiplierBoostActive(Player)
    local Stats = Player.Stats
    local MultiplierBoostActiveValue = Stats.MultiplierBoostActive
    return MultiplierBoostActiveValue.Value
end


-- get the value that tracks if the player has the multiplier boost active
function Info.GetMultiplierBoostActiveBool(Player)
    local Stats = Player.Stats
    local MultiplierBoostActiveBool = Stats.MultiplierBoostActive
    return MultiplierBoostActiveBool
end


-- return 1 if the multiplier boost is not active and the multiplier if it is acitve
function Info.MultiplierBoostMultiplier(Player)
    if not Info.MultiplierBoostActive(Player) then
        -- no multiplier
        return 1
    end
    return Info.MULTIPLIER_BOOST_STRENGTH
end


-- return the multiplier boost time left value
function Info.GetMultiplierBoostTimeLeftValue(Player)
    local Stats = Player.Stats
    return Stats.MultiplierBoostTimeLeft
end




-- check if a player can afford all the things in a table e.g. {Seeds = 1, Rebirths = 4}
function Info.CanAfford(Player, CostTable)
    for Item, Amount in CostTable do
        local PlayersAmountOfItem
        if Item == "Plants" or Item == "Juice" or Item == "Seeds" then
            -- in leaderstats
            PlayersAmountOfItem = Player.leaderstats:FindFirstChild(Item).Value
        else
            -- in stats
            PlayersAmountOfItem = Player.Stats:FindFirstChild(Item).Value
        end
        if PlayersAmountOfItem < Amount then return false end
    end
    return true
end


return Info
