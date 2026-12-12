-- Auto EquipBest when toggle is on (uses the game remote)
return function(State, Remotes, Shared, LP)
    local EggAction = Remotes:WaitForChild("EggAction")
    local Client = LP:WaitForChild("PlayerScripts"):WaitForChild("Client")
    local Inventory
    pcall(function()
        Inventory = require(Client:WaitForChild("Inventory"))
    end)

    task.spawn(function()
        while State._alive and task.wait(State.PlaceDelay or 3) do
            if not State.AutoPlace then continue end
            -- only fire if we have pets and something might be better
            local hasPets = Inventory and Inventory.state and Inventory.state.Pets and #Inventory.state.Pets > 0
            if hasPets then
                pcall(function()
                    EggAction:FireServer("EquipBest")
                end)
            end
        end
    end)
end
