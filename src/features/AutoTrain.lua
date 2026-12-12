return function(State, Remotes, Shared, LP, Manager, Priority)
    local AfkBoost = Remotes:WaitForChild("AfkBoost")

    local function standAtStation()
        local stations = workspace:FindFirstChild("AfkStations")
        local char = LP.Character
        if not stations or not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local hrp = char.HumanoidRootPart
        local best, bestDist = nil, math.huge
        for _, st in ipairs(stations:GetChildren()) do
            local d = (st:GetPivot().Position - hrp.Position).Magnitude
            if d < bestDist then bestDist = d; best = st end
        end
        if best then
            hrp.CFrame = best:GetPivot() + Vector3.new(0, 5, 0)
            task.wait(0.4)
        end
    end

    task.spawn(function()
        while State._alive and task.wait(State.TrainDelay or 2) do
            if not State.AutoTrain then continue end
            if not Priority.shouldTrain() then continue end
            Manager.try("Train", function()
                standAtStation()
                AfkBoost:FireServer()
            end)
        end
    end)
end
