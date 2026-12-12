-- Auto range train: stand at AFK station and boost for ScopePoints
return function(State, Remotes, Shared, LP, Manager)
    local AfkBoost = Remotes:WaitForChild("AfkBoost")
    local AfkStation = require(Shared:WaitForChild("AfkStation"))

    local function standAtStation()
        local stations = workspace:FindFirstChild("AfkStations")
        if not stations then return end
        local st = stations:GetChildren()[1]
        local char = LP.Character
        if st and char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = st:GetPivot() + Vector3.new(0, 5, 0)
            task.wait(0.3)
        end
    end

    task.spawn(function()
        while State._alive and task.wait(State.TrainDelay or 2) do
            if not State.AutoTrain then continue end
            -- auto priority: train if edge is low
            local should = true
            if State.Priority == "Auto" then
                local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
                local edge = ScopeReach.edge and ScopeReach.edge(ScopeReach.zoomOf(LP)) or 0
                should = edge < 400
            elseif State.Priority == "Hunt" then
                should = false
            end
            if not should then continue end
            Manager.try("Train", function()
                standAtStation()
                AfkBoost:FireServer()
            end)
        end
    end)
end
