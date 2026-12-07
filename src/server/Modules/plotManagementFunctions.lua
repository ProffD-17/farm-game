local Players = game:GetService("Players")
-- functions for managing plots

local PlotManagementFunctions = {}

-- store plot info
PlotManagementFunctions.activePlots = {{plotID = 2}}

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
        print(_)
        print(plot)
        print(plot.plotID)
        print(availablePlots["plot" .. plot.plotID])
        if availablePlots["plot" .. plot.plotID] ~= nil then
            print(plot.plotID)
            local notAvailablePlotID = plot.plotID
            availablePlots["plot" .. notAvailablePlotID] = nil
        end
    end
    -- create new plot instance
    print(availablePlots)
    local availablePlotsLength = 0
    for key, value in pairs(availablePlots) do
        availablePlotsLength += 1
    end
    print(availablePlotsLength)
    if availablePlotsLength > 0 then
        local plotName, plotInfo = next(availablePlots)
        local plotID = plotInfo["plotID"]
        local plotsFolder = game.Workspace:WaitForChild("Plots")
        local newPlot = Instance.new("Folder")
        newPlot.Name = "Plot" .. plotID
        newPlot:SetAttribute("plotID", plotID)
        newPlot.Parent = plotsFolder
        print(newPlot)
        -- add all the things a plot needs like the start farm, plantpot and obby
    end
end


return PlotManagementFunctions