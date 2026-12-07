--[[

-- give player a plot when they join

-- services
local Players = game:GetService("Players")

-- get module script
local plotManagementFunctions = require(game.ServerScriptService.Server.Modules.plotManagementFunctions)

-- give new player plot
Players.PlayerAdded:Connect(function(player)
    plotManagementFunctions.givePlot(player)
end)

]]

-- testing
local plotManagementFunctions = require(game.ServerScriptService.Server.Modules.plotManagementFunctions)

plotManagementFunctions.newPlot()