local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
-- functions for managing plots

local PlotManagementFunctions = {}

-- keep track of where last farm was spawned
local lastFarmPosition

-- make a new plot
function PlotManagementFunctions.newPlot()
    -- find a available plot id by ruling out all in use ones
    -- dummy table of all possible plots
    local availablePlots = {}
    for i = 1, Players.MaxPlayers do
        -- make new plot
        availablePlots["plot" .. i] = {plotID = i}
    end
    for _, plot in Info.activePlots do
        if availablePlots["plot" .. plot.plotID] ~= nil then
            local notAvailablePlotID = plot.plotID
            availablePlots["plot" .. notAvailablePlotID] = nil
        end
    end
    -- get amount of available plots
    local availablePlotsLength = 0
    for key, value in pairs(availablePlots) do
        availablePlotsLength += 1
    end
    if availablePlotsLength > 0 then
        -- create new plot instance
        -- get first available plot
        local _plotName, plotInfo = next(availablePlots)
        local plotID = plotInfo["plotID"]
        local plotsFolder = game.Workspace:WaitForChild("Plots")
        local newPlot = Instance.new("Folder")
        newPlot.Name = "Plot" .. plotID
        newPlot:SetAttribute("plotID", plotID)
        newPlot.Parent = plotsFolder
        -- add the plot to active plots
        Info.activePlots[plotID] = {plotID = plotID, plotFolder = newPlot}
        -- add farm model
        local farmModel = ServerStorage.PlotStorage.farm
        local newFarm = farmModel:Clone()
        newFarm.Parent = newPlot
        -- spawn new farm 50 somethings away from the last one
        local newFarmPosition
        if not lastFarmPosition then
            -- make first farm spawn in the middle of the world
            newFarmPosition = CFrame.new(0, 2, 0)
        else
            -- set next to last one plus offset
            newFarmPosition = lastFarmPosition + Vector3.new(0, 0, 75)
        end
        lastFarmPosition = newFarmPosition

        newFarm:PivotTo(newFarmPosition)

        -- add the farm position to the plot info
        plotInfo = Info.activePlots[plotID]
        plotInfo["farmPosition"] = newFarmPosition

        -- make stages folder
        local stagesFolder = Instance.new("Folder")
        stagesFolder.Name = "Stages"
        stagesFolder.Parent = newPlot

        -- put plantpot in farm
        local plantpot = game.ServerStorage.PlantStorage.plantpot
        local newPlantpot = plantpot:Clone()
        newPlantpot.Parent = newPlot
        newPlantpot.Name = "plantpot"
        local plantpotPositionOffset = Vector3.new(0, 0.5, 10)
        newPlantpot:PivotTo(newFarmPosition + plantpotPositionOffset)

        -- put juicer in farm
        -- clone juicer
        local juicerModel = game.ServerStorage.PlotStorage.juicer
        local newJuicer = juicerModel:Clone()
        newJuicer.Name = "juicer"
        -- position juicer in plot
        newJuicer.Parent = newPlot
        local juicerHeight = newJuicer:GetExtentsSize().Y
        local farmDirt = newFarm.Dirt
        local farmDirtPosition = farmDirt.CFrame
        local farmDirtHeight = farmDirt.Size.Y
        local juicerPositionOffset = Vector3.new(10, (juicerHeight / 2) + (farmDirtHeight / 2), 0)
        newJuicer:PivotTo(farmDirtPosition + juicerPositionOffset)

        return newPlot
    end
    return
end


-- make a new plot and give it to the player
function PlotManagementFunctions.givePlot(player)
    local plotFolder = PlotManagementFunctions.newPlot()
    -- give the plot folder the attribute of the player
    plotFolder:SetAttribute("player", player)
    plotFolder:SetAttribute("PlayerId", player.UserId)
    local plotID = plotFolder:GetAttribute("plotID")
    local plotInfo = Info.activePlots[plotID]
    plotInfo["player"] = player
    return plotFolder
end


return PlotManagementFunctions