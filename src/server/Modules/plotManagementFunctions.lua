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
        if availablePlots[plot.plotID] ~= nil then
            local notAvailablePlotID = plot.plotID
            availablePlots[notAvailablePlotID] = nil
        end
    end
    print(availablePlots)
end


return PlotManagementFunctions