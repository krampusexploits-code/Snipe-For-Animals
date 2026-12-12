return function(State, Remotes, Shared, LP, Manager, Priority)
    local AfkBoost = Remotes:WaitForChild("AfkBoost")
    local lastTrain = 0
    local atStation = false

    local function goStation()
        if atStation then return end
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
            hrp.CFrame = best:GetPivot() + Vector3.new(0, 4, 0)
            atStation = true
            task.wait(0.5)
        end
    end

    task.spawn(function()
        while State._alive and task.wait(1) do
            if not State.AutoTrain then
                atStation = false
                continue
            end
            if os.clock() - lastTrain < (State.TrainDelay or 3) then continue end
            -- only train if preferred or edge is low
            local doTrain = true
            if Priority and Priority.preferTrain then
                doTrain = Priority.preferTrain()
            end
            if not doTrain then
                atStation = false
                continue
            end
            Manager.try("Train", function()
                goStation()
                AfkBoost:FireServer()
                lastTrain = os.clock()
            end)
        end
    end)
end
