local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
-- functions for managing plots

local PlotManagementFunctions = {}

-- store plot info
PlotManagementFunctions.activePlots = {{plotID = 2}}

-- last farm model spawn set to the first one to start
local lastFarmPosition = CFrame.new(0, 2, 0)

-- make a new plot
function PlotManagementFunctions.newPlot()
    -- find a available plot id by ruling out all in use ones
    -- dummy table of all possible plots
    local availablePlots = {}
    for i = 1, Players.MaxPlayers do
        -- make new plot
        availablePlots["plot" .. i] = {plotID = i}
    end
    for _, plot in PlotManagementFunctions.activePlots do
        print(availablePlots["plot" .. plot.plotID])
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
        local plotName, plotInfo = next(availablePlots)
        local plotID = plotInfo["plotID"]
        local plotsFolder = game.Workspace:WaitForChild("Plots")
        local newPlot = Instance.new("Folder")
        newPlot.Name = "Plot" .. plotID
        newPlot:SetAttribute("plotID", plotID)
        newPlot.Parent = plotsFolder
        -- add all the things a plot needs like the start farm, plantpot and obby
        -- add farm model
        local farmModel = ServerStorage.PlotStorage.farm
        local newFarm = farmModel:Clone()
        newFarm.Parent = newPlot
        -- spawn new farm 50 somethings away from the last one
        local newFarmPosition = lastFarmPosition + Vector3.new(0, 0, 75)
        newFarm:PivotTo(newFarmPosition)
    end
end


return PlotManagementFunctions